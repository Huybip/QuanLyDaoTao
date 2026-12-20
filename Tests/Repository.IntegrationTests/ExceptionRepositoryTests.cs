using Model.Table;
using Repository.Base;
using Repository.Core;

namespace Repository.IntegrationTests;

[Collection(DatabaseCollection.Name)]
public class ExceptionRepositoryTests
{
    private readonly DatabaseFixture _fixture;

    public ExceptionRepositoryTests(DatabaseFixture fixture)
    {
        _fixture = fixture;
    }

    [DbFact]
    public async Task InsertAsync_via_CRUDRepository_returns_identity_from_sp_return_value()
    {
        var repository = new CRUDRepository<sys_exception>(_fixture.DbConnection);

        var firstId = await repository.InsertAsync(NewException("first"));
        var secondId = await repository.InsertAsync(NewException("second"));

        Assert.True(firstId > 0);
        Assert.True(secondId > firstId);
    }

    [DbFact]
    public async Task InsertAsync_accepts_default_datetime_and_row_can_be_read_back()
    {
        var repository = new ExceptionRepository(_fixture.DbConnection);
        var message = $"integration-test {Guid.NewGuid()}";

        // created_time để mặc định (DateTime.MinValue): ngoài miền DATETIME nên được truyền NULL và SP tự gán GETDATE().
        var id = await repository.InsertAsync(new sys_exception { exception_message = message, url = "/test" });
        var all = await repository.SelectAllAsync();

        var row = Assert.Single(all, x => x.id == id);
        Assert.Equal(message, row.exception_message);
        Assert.True(row.created_time > new DateTime(2000, 1, 1));
    }

    private static sys_exception NewException(string message)
    {
        return new sys_exception
        {
            exception_message = $"integration-test {message}",
            user_name = "tester",
            url = "/integration-test",
            created_time = DateTime.Now
        };
    }
}
