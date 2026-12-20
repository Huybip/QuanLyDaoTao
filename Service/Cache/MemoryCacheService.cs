using System.Text.Json;
using Contract.Service.Cache;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Primitives;
using Model.Base;

namespace Service.Cache;

/// <summary>
///     ICacheService chạy trên IMemoryCache (in-process). Đăng ký Singleton.
///     - Giá trị được lưu dạng JSON (System.Text.Json) để mỗi lần đọc trả về bản sao độc lập
///       và giữ được các property có [Newtonsoft.Json.JsonIgnore] (vd: thông tin audit của modify_infor).
///     - "List" mô phỏng kiểu hash của cache phân tán: 1 cache entry chứa map itemKey → json, giữ thứ tự thêm vào.
///     - ClearAllCacheAsync chỉ xóa các entry do service này tạo (qua CancellationChangeToken).
/// </summary>
public class MemoryCacheService : ICacheService
{
    private readonly IMemoryCache _memoryCache;
    private readonly object _resetLock = new();
    private CancellationTokenSource _resetToken = new();

    public MemoryCacheService(IMemoryCache memoryCache)
    {
        _memoryCache = memoryCache;
    }

    public T? GetData<T>(CacheKey key)
    {
        return _memoryCache.TryGetValue(key.ToString(), out string? json) && json != null
            ? JsonSerializer.Deserialize<T>(json)
            : default;
    }

    public Task<T?> GetDataAsync<T>(CacheKey key)
    {
        return Task.FromResult(GetData<T>(key));
    }

    public Task<bool> SetDataAsync<T>(CacheKey key, T value, DateTimeOffset? expirationTime)
    {
        _memoryCache.Set(key.ToString(), JsonSerializer.Serialize(value), CreateEntryOptions(expirationTime));
        return Task.FromResult(true);
    }

    public Task<bool> RemoveDataAsync(CacheKey key)
    {
        _memoryCache.Remove(key.ToString());
        return Task.FromResult(true);
    }

    public Task<IEnumerable<T>> GetListDataAsync<T>(CacheKey listKey)
    {
        var list = GetList(listKey);
        if (list == null) return Task.FromResult<IEnumerable<T>>(new List<T>());
        lock (list)
        {
            var result = list.Values
                .Select(json => JsonSerializer.Deserialize<T>(json))
                .Where(item => item != null)
                .Select(item => item!)
                .ToList();
            return Task.FromResult<IEnumerable<T>>(result);
        }
    }

    public Task<T?> GetDataFromListAsync<T>(CacheKey listKey, string itemKeyValue)
    {
        var list = GetList(listKey);
        if (list == null || string.IsNullOrEmpty(itemKeyValue)) return Task.FromResult<T?>(default);
        lock (list)
        {
            return Task.FromResult(list.TryGetValue(itemKeyValue, out var json)
                ? JsonSerializer.Deserialize<T>(json)
                : default);
        }
    }

    public Task<bool> SetListDataAsync<T>(CacheKey listKey, IEnumerable<T> values, string itemKeyField = "id",
        DateTimeOffset? expirationTime = null)
    {
        var items = values?.ToList() ?? new List<T>();
        if (items.Count == 0) return Task.FromResult(false);

        var list = new CachedList();
        foreach (var value in items)
        {
            var itemKey = GetItemKey(value, itemKeyField);
            if (itemKey != null) list.Set(itemKey, JsonSerializer.Serialize(value));
        }

        _memoryCache.Set(listKey.ToString(), list, CreateEntryOptions(expirationTime));
        return Task.FromResult(true);
    }

    /// <summary>
    ///     Cập nhật/thêm 1 item vào list đã có trong cache. Nếu list chưa được cache thì không làm gì,
    ///     tránh tạo ra list "thiếu" khiến SelectAll trả về dữ liệu không đầy đủ.
    /// </summary>
    public Task<bool> UpdateItemToListDataAsync<T>(CacheKey listKey, T value, string itemKeyField = "id",
        DateTimeOffset? expirationTime = null)
    {
        var list = GetList(listKey);
        var itemKey = GetItemKey(value, itemKeyField);
        if (list == null || itemKey == null) return Task.FromResult(false);
        lock (list)
        {
            list.Set(itemKey, JsonSerializer.Serialize(value));
        }

        return Task.FromResult(true);
    }

    public Task<bool> RemoveListDataAsync(CacheKey listKey)
    {
        _memoryCache.Remove(listKey.ToString());
        return Task.FromResult(true);
    }

    public Task<bool> RemoveListDataAsync(CacheKey listKey, string itemKeyValue)
    {
        var list = GetList(listKey);
        if (list == null || string.IsNullOrEmpty(itemKeyValue)) return Task.FromResult(false);
        lock (list)
        {
            return Task.FromResult(list.Remove(itemKeyValue));
        }
    }

    public Task<bool> ClearAllCacheAsync()
    {
        lock (_resetLock)
        {
            var old = _resetToken;
            _resetToken = new CancellationTokenSource();
            old.Cancel();
            old.Dispose();
        }

        return Task.FromResult(true);
    }

    private CachedList? GetList(CacheKey listKey)
    {
        return _memoryCache.TryGetValue(listKey.ToString(), out CachedList? list) ? list : null;
    }

    private MemoryCacheEntryOptions CreateEntryOptions(DateTimeOffset? expirationTime)
    {
        var options = new MemoryCacheEntryOptions();
        if (expirationTime.HasValue) options.AbsoluteExpiration = expirationTime.Value;
        lock (_resetLock)
        {
            options.AddExpirationToken(new CancellationChangeToken(_resetToken.Token));
        }

        return options;
    }

    private static string? GetItemKey<T>(T value, string itemKeyField)
    {
        return value?.GetType().GetProperty(itemKeyField)?.GetValue(value)?.ToString();
    }

    /// <summary>Map itemKey → json, giữ thứ tự thêm vào. Truy cập phải lock trên chính instance.</summary>
    private sealed class CachedList
    {
        private readonly List<string> _order = new();
        private readonly Dictionary<string, string> _items = new();

        public IEnumerable<string> Values => _order.Select(key => _items[key]);

        public bool TryGetValue(string key, out string json)
        {
            return _items.TryGetValue(key, out json!);
        }

        public void Set(string key, string json)
        {
            if (!_items.ContainsKey(key)) _order.Add(key);
            _items[key] = json;
        }

        public bool Remove(string key)
        {
            if (!_items.Remove(key)) return false;
            _order.Remove(key);
            return true;
        }
    }
}
