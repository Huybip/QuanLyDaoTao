using System.Reflection;
using DbUp;
using DbUp.Engine;
using DbUp.Engine.Output;
using DbUp.SqlServer;

namespace Database;

public static class Migrator
{
    /// <summary>
    ///     Collation của DB module (trùng collation cột của bảng tái sử dụng).
    /// </summary>
    public const string DatabaseCollation = "SQL_Latin1_General_CP1_CI_AS";

    /// <summary>
    ///     Chạy các script mới trong Scripts/ (theo thứ tự tên file). Mặc định KHÔNG tạo database (Q46); chỉ khi
    ///     <paramref name="taoDb" /> = true mới tạo DB chưa có, với collation <see cref="DatabaseCollation" />.
    /// </summary>
    public static DatabaseUpgradeResult Run(string connectionString, bool logToConsole = true, bool taoDb = false)
    {
        if (taoDb) TaoDbNeuChuaCo(connectionString);

        var builder = DeployChanges.To
            .SqlDatabase(connectionString)
            .WithScriptsEmbeddedInAssembly(Assembly.GetExecutingAssembly(),
                name => name.Contains(".Scripts.", StringComparison.Ordinal))
            .WithTransactionPerScript();
        builder = logToConsole ? builder.LogToConsole() : builder.LogToNowhere();

        return builder.Build().PerformUpgrade();
    }

    /// <summary>
    ///     Tạo DB nếu chưa có (thao tác cấp server, kết nối tới master). Dùng logger rỗng vì EnsureDatabase của DbUp ghi
    ///     log connection string tới master.
    /// </summary>
    public static void TaoDbNeuChuaCo(string connectionString)
    {
        EnsureDatabase.For.SqlDatabase(connectionString, new NoOpUpgradeLog(), -1, AzureDatabaseEdition.None,
            DatabaseCollation);
    }
}
