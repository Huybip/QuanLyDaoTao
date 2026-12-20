using Microsoft.Extensions.Caching.Memory;
using Model.Base;
using Service.Cache;

namespace Service.Tests;

public class MemoryCacheServiceTests
{
    private readonly CacheKey _listKey = new("items");
    private readonly MemoryCacheService _cache = new(new MemoryCache(new MemoryCacheOptions()));

    [Fact]
    public async Task SetListDataAsync_then_GetListDataAsync_returns_items_in_insert_order()
    {
        await _cache.SetListDataAsync(_listKey, new[] { new Item(2, "b"), new Item(1, "a") });

        var result = (await _cache.GetListDataAsync<Item>(_listKey)).ToList();

        Assert.Equal(new[] { 2, 1 }, result.Select(x => x.id));
    }

    [Fact]
    public async Task Returned_items_are_copies_not_shared_references()
    {
        await _cache.SetListDataAsync(_listKey, new[] { new Item(1, "a") });

        var first = await _cache.GetDataFromListAsync<Item>(_listKey, "1");
        first!.name = "changed";
        var second = await _cache.GetDataFromListAsync<Item>(_listKey, "1");

        Assert.Equal("a", second!.name);
    }

    [Fact]
    public async Task UpdateItemToListDataAsync_updates_existing_and_adds_new_item()
    {
        await _cache.SetListDataAsync(_listKey, new[] { new Item(1, "a") });

        await _cache.UpdateItemToListDataAsync(_listKey, new Item(1, "a2"));
        await _cache.UpdateItemToListDataAsync(_listKey, new Item(3, "c"));

        var result = (await _cache.GetListDataAsync<Item>(_listKey)).ToList();
        Assert.Equal(new[] { "a2", "c" }, result.Select(x => x.name));
    }

    [Fact]
    public async Task UpdateItemToListDataAsync_does_not_create_partial_list_when_list_not_cached()
    {
        var updated = await _cache.UpdateItemToListDataAsync(_listKey, new Item(1, "a"));

        Assert.False(updated);
        Assert.Empty(await _cache.GetListDataAsync<Item>(_listKey));
    }

    [Fact]
    public async Task RemoveListDataAsync_removes_single_item()
    {
        await _cache.SetListDataAsync(_listKey, new[] { new Item(1, "a"), new Item(2, "b") });

        await _cache.RemoveListDataAsync(_listKey, "1");

        Assert.Equal(new[] { 2 }, (await _cache.GetListDataAsync<Item>(_listKey)).Select(x => x.id));
    }

    [Fact]
    public async Task ClearAllCacheAsync_removes_values_and_lists()
    {
        var valueKey = new CacheKey("value");
        await _cache.SetDataAsync(valueKey, 42, null);
        await _cache.SetListDataAsync(_listKey, new[] { new Item(1, "a") });

        await _cache.ClearAllCacheAsync();

        Assert.Equal(0, await _cache.GetDataAsync<int>(valueKey));
        Assert.Empty(await _cache.GetListDataAsync<Item>(_listKey));
    }

    [Fact]
    public async Task SetDataAsync_respects_absolute_expiration()
    {
        var key = new CacheKey("expired");
        await _cache.SetDataAsync(key, "x", DateTimeOffset.UtcNow.AddMilliseconds(-1));

        Assert.Null(await _cache.GetDataAsync<string>(key));
    }

    public class Item
    {
        public Item()
        {
        }

        public Item(int id, string name)
        {
            this.id = id;
            this.name = name;
        }

        public int id { get; set; }
        public string name { get; set; } = string.Empty;
    }
}
