using Repository.Core;

namespace Repository.IntegrationTests;

[Collection(DatabaseCollection.Name)]
public class SystemRepositoryTests
{
    private readonly DatabaseFixture _fixture;

    public SystemRepositoryTests(DatabaseFixture fixture)
    {
        _fixture = fixture;
    }

    [DbFact]
    public async Task HealthCheckAsync_returns_ok()
    {
        var result = await new SystemRepository(_fixture.DbConnection).HealthCheckAsync();

        Assert.NotNull(result);
        Assert.Equal(1, result.ok);
    }
}
