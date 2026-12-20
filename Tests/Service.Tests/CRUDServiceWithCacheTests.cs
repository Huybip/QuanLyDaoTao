using Contract.Repository;
using Contract.Repository.Base;
using Contract.Service;
using Contract.Service.Cache;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using Model.Base;
using NSubstitute;
using Service.Base;
using Service.Cache;

namespace Service.Tests;

public class CRUDServiceWithCacheTests
{
    private readonly ICRUDRepository<test_item> _repository = Substitute.For<ICRUDRepository<test_item>>();
    private readonly TestItemService _service;

    public CRUDServiceWithCacheTests()
    {
        var services = new ServiceCollection();
        services.AddMemoryCache();
        services.AddSingleton<IHttpContextAccessor, HttpContextAccessor>();
        services.AddSingleton<ICacheService, MemoryCacheService>();
        services.AddSingleton<ICacheKeyService, CacheKeyService>();
        services.AddSingleton(Substitute.For<IRepositoryWrapper>());
        services.AddTransient<IServiceWrapper, ServiceWrapper>();
        _service = new TestItemService(services.BuildServiceProvider(), _repository);

        _repository.SelectAllAsync().Returns(new[] { new test_item { id = 1, name = "a" } });
    }

    [Fact]
    public async Task SelectAllAsync_reads_database_once_then_serves_from_cache()
    {
        await _service.SelectAllAsync();
        var second = (await _service.SelectAllAsync()).ToList();

        await _repository.Received(1).SelectAllAsync();
        Assert.Equal("a", Assert.Single(second).name);
    }

    [Fact]
    public async Task InsertAsync_sets_new_id_and_adds_item_to_cached_list()
    {
        _repository.InsertAsync(Arg.Any<test_item>()).Returns(2);
        await _service.SelectAllAsync();

        var id = await _service.InsertAsync(new test_item { name = "b" });
        var all = (await _service.SelectAllAsync()).ToList();

        Assert.Equal(2, id);
        Assert.Equal(new[] { 1, 2 }, all.Select(x => x.id));
        await _repository.Received(1).SelectAllAsync();
    }

    [Fact]
    public async Task DeleteAsync_removes_item_from_cached_list()
    {
        _repository.DeleteAsync(1, Arg.Any<string>()).Returns(true);
        await _service.SelectAllAsync();

        await _service.DeleteAsync(1);
        _repository.SelectAllAsync().Returns(Array.Empty<test_item>());

        Assert.Empty(await _service.SelectAllAsync());
    }

    // ReSharper disable once InconsistentNaming
    public class test_item : modify_infor
    {
        public int id { get; set; }
        public string name { get; set; } = string.Empty;
    }

    private sealed class TestItemService : CRUDServiceWithCache<test_item>
    {
        public TestItemService(IServiceProvider serviceProvider, ICRUDRepository<test_item> repository)
            : base(serviceProvider)
        {
            _repositoryBase = repository;
        }

        protected override void ConfigKey()
        {
            _cacheKey = new CacheKey("test_item");
            _itemKeyField = "id";
        }
    }
}
