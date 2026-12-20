using Contract.Repository.Base;
using Database;
using Microsoft.Extensions.Configuration;
using Model.Static;
using Repository.Base;

namespace Repository.IntegrationTests;

/// <summary>
///     Migrate database test và cấu hình AppSettings.DbConnections một lần cho cả collection. Chỉ tạo DB test khi server
///     là máy local; server khác chỉ chạy khi DB đã tồn tại và tên kết thúc bằng _test (Q47, xem DieuKienDbTest).
/// </summary>
public sealed class DatabaseFixture
{
    public DatabaseFixture()
    {
        var connectionString = DieuKienDbTest.ConnectionString;
        if (DieuKienDbTest.LyDoSkip is not null || string.IsNullOrWhiteSpace(connectionString)) return;

        var result = Migrator.Run(connectionString, false, DieuKienDbTest.DuocTaoDb);
        if (!result.Successful) throw new InvalidOperationException("Migration DB test lỗi.", result.Error);

        AppSettings.Ini(new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["ConnectionStrings:DefaultConnection"] = connectionString
            })
            .Build());
        DbConnection = new DbConnectionQuery();
    }

    public IDbConnectionQuery DbConnection { get; } = null!;
}

[CollectionDefinition(Name)]
public sealed class DatabaseCollection : ICollectionFixture<DatabaseFixture>
{
    public const string Name = "Database";
}
