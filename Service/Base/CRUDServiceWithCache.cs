using Common;
using Contract.Repository.Base;
using Contract.Service.Base;
using Model.Base;

namespace Service.Base;

/// <summary>
///     CRUD có cache toàn bộ bảng (phù hợp bảng danh mục nhỏ). Lớp con:
///     - gán _repositoryBase trong constructor;
///     - override ConfigKey() để gán _cacheKey (qua _serviceWrapper.CacheKey) và _itemKeyField (tên cột PK).
///     Lỗi cache không làm hỏng nghiệp vụ: bị ghi log và fallback về DB.
/// </summary>
public abstract class CRUDServiceWithCache<T> : BaseService, ICRUDService<T>
{
    protected CacheKey _cacheKey = null!;
    private ICreateService<T>? _createService;
    private IDeleteService<T>? _deleteService;
    protected string _itemKeyField = "id";
    private IReadService<T>? _readService;
    protected ICRUDRepository<T> _repositoryBase = null!;
    private IUpdateService<T>? _updateService;

    protected CRUDServiceWithCache(IServiceProvider serviceProvider) : base(serviceProvider)
    {
        ConfigKey();
    }

    private IReadService<T> ReadService => _readService ??= new ReadService<T>(_serviceProvider, _repositoryBase);

    public async Task<bool> DeleteAsync(int id)
    {
        _deleteService ??= new DeleteService<T>(_serviceProvider, _repositoryBase);
        var result = await _deleteService.DeleteAsync(id);
        try
        {
            await _serviceWrapper.Cache.RemoveListDataAsync(_cacheKey, id.ToString());
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return result;
    }

    public async Task<bool> DeleteManyAsync(List<int> ids)
    {
        _deleteService ??= new DeleteService<T>(_serviceProvider, _repositoryBase);
        var result = await _deleteService.DeleteManyAsync(ids);
        try
        {
            foreach (var id in ids) await _serviceWrapper.Cache.RemoveListDataAsync(_cacheKey, id.ToString());
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return result;
    }

    public async Task<int> InsertAsync(T obj)
    {
        _createService ??= new CreateService<T>(_serviceProvider, _repositoryBase);
        var id = await _createService.InsertAsync(obj);
        try
        {
            obj.SetPropValue(_itemKeyField, id);
            await _serviceWrapper.Cache.UpdateItemToListDataAsync(_cacheKey, obj, _itemKeyField);
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return id;
    }

    public async Task<IEnumerable<T>> SelectAllAsync()
    {
        try
        {
            var list = (await _serviceWrapper.Cache.GetListDataAsync<T>(_cacheKey)).ToList();
            if (list.Count > 0) return list;
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        var dbList = (await ReadService.SelectAllAsync()).ToList();
        try
        {
            await _serviceWrapper.Cache.SetListDataAsync(_cacheKey, dbList, _itemKeyField);
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return dbList;
    }

    public async Task<T?> SelectByIdAsync(int id)
    {
        try
        {
            var cached = await _serviceWrapper.Cache.GetDataFromListAsync<T>(_cacheKey, id.ToString());
            if (cached != null) return cached;
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        var obj = await ReadService.SelectByIdAsync(id);
        try
        {
            if (obj != null) await _serviceWrapper.Cache.UpdateItemToListDataAsync(_cacheKey, obj, _itemKeyField);
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return obj;
    }

    public async Task<bool> UpdateAsync(T obj)
    {
        _updateService ??= new UpdateService<T>(_serviceProvider, _repositoryBase);
        var result = await _updateService.UpdateAsync(obj);
        try
        {
            if (obj.GetPropValue(_itemKeyField).ConvertToString() != string.Empty)
                await _serviceWrapper.Cache.UpdateItemToListDataAsync(_cacheKey, obj, _itemKeyField);
        }
        catch (Exception ex)
        {
            ex.SaveLog();
        }

        return result;
    }

    protected abstract void ConfigKey();

    public async Task<bool> ClearCacheAsync()
    {
        await _serviceWrapper.Cache.RemoveListDataAsync(_cacheKey);
        return true;
    }

    public async Task<IEnumerable<T>> ClearCacheThenSelectAllAsync()
    {
        await ClearCacheAsync();
        return await SelectAllAsync();
    }

    /// <summary>
    ///     Đồng bộ cache với DB: xóa item không còn, thêm item mới, cập nhật item có last_modified_times khác.
    /// </summary>
    public async Task<bool> EnsureCachedDataUpdatedByLastUpdateTimeAsync()
    {
        try
        {
            var cacheService = _serviceWrapper.Cache;
            var cachedData = (await cacheService.GetListDataAsync<T>(_cacheKey)).ToList();
            var cachedByKey = cachedData.ToDictionary(x => x.GetPropValue(_itemKeyField).ConvertToString());
            var dbValues = (await ReadService.SelectAllAsync()).ToList();
            var dbByKey = dbValues.ToDictionary(x => x.GetPropValue(_itemKeyField).ConvertToString());

            foreach (var deleteKey in cachedByKey.Keys.Where(key => !dbByKey.ContainsKey(key)))
                await cacheService.RemoveListDataAsync(_cacheKey, deleteKey);

            foreach (var (key, dbItem) in dbByKey)
            {
                var isNew = !cachedByKey.TryGetValue(key, out var cachedItem);
                var isChanged = !isNew &&
                                dbItem.GetPropValue("last_modified_times").ConvertToString() !=
                                cachedItem.GetPropValue("last_modified_times").ConvertToString();
                if (isNew || isChanged)
                    await cacheService.UpdateItemToListDataAsync(_cacheKey, dbItem, _itemKeyField);
            }

            return true;
        }
        catch (Exception ex)
        {
            ex.SaveLog();
            return false;
        }
    }
}
