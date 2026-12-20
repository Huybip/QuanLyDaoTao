namespace Model.Base;

public class CacheKey
{
    private readonly string _key;

    public CacheKey(string key)
    {
        _key = key;
    }

    public override string ToString()
    {
        return _key;
    }
}
