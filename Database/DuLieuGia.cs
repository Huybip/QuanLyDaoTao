using System.Text;
using System.Text.RegularExpressions;
using DbUp;
using DbUp.Engine;
using DbUp.Helpers;
using DbUp.ScriptProviders;
using Microsoft.Data.SqlClient;

namespace Database;

/// <summary>
///     Công cụ dữ liệu giả (F1): chạy các file T-SQL trong Tools/sinh-du-lieu-gia/ (copy vào thư mục output, KHÔNG
///     embed, KHÔNG phải migration). Không ghi journal (NullJournal); toàn bộ lần chạy trong MỘT transaction, lỗi ở bất
///     kỳ file nào thì rollback hết.
/// </summary>
public static class DuLieuGia
{
    public const string TenFileKiemTra = "99_kiem_tra.sql";

    public static string ThuMucScript => Path.Combine(AppContext.BaseDirectory, "Tools", "sinh-du-lieu-gia");

    /// <summary>Sinh dữ liệu giả: chạy mọi file *.sql theo thứ tự tên, trừ file kiểm tra.</summary>
    public static DatabaseUpgradeResult Sinh(string connectionString, int hatGiong, bool xoaTruoc)
    {
        if (!Directory.Exists(ThuMucScript))
            throw new DirectoryNotFoundException("Không tìm thấy thư mục script dữ liệu giả trong thư mục chạy.");

        return DeployChanges.To
            .SqlDatabase(connectionString)
            .WithScriptsFromFileSystem(ThuMucScript, new FileSystemScriptOptions
            {
                Filter = path => !string.Equals(Path.GetFileName(path), TenFileKiemTra, StringComparison.OrdinalIgnoreCase),
                Encoding = Encoding.UTF8
            })
            .JournalTo(new NullJournal())
            .WithTransaction()
            .WithExecutionTimeout(TimeSpan.FromMinutes(30))
            .WithVariable("hat_giong", hatGiong.ToString())
            .WithVariable("xoa_truoc", xoaTruoc ? "1" : "0")
            .LogToConsole()
            .Build()
            .PerformUpgrade();
    }

    /// <summary>
    ///     Chạy file kiểm tra (chỉ đọc) trong một transaction rồi ROLLBACK, in mọi result set dạng văn bản (cột cách nhau
    ///     bằng tab) để so sánh giữa các lần chạy.
    /// </summary>
    public static void KiemTra(string connectionString, TextWriter output)
    {
        var path = Path.Combine(ThuMucScript, TenFileKiemTra);
        var sql = File.ReadAllText(path, Encoding.UTF8);

        using var connection = new SqlConnection(connectionString);
        connection.Open();
        using var transaction = connection.BeginTransaction();
        try
        {
            foreach (var batch in TachBatch(sql))
            {
                using var command = new SqlCommand(batch, connection, transaction) { CommandTimeout = 600 };
                using var reader = command.ExecuteReader();
                do
                {
                    if (reader.FieldCount == 0) continue;
                    output.WriteLine(string.Join('\t', Enumerable.Range(0, reader.FieldCount).Select(reader.GetName)));
                    while (reader.Read())
                        output.WriteLine(string.Join('\t', Enumerable.Range(0, reader.FieldCount)
                            .Select(i => reader.IsDBNull(i) ? "NULL" : Convert.ToString(reader.GetValue(i),
                                System.Globalization.CultureInfo.InvariantCulture))));
                    output.WriteLine();
                } while (reader.NextResult());
            }
        }
        finally
        {
            transaction.Rollback();
        }
    }

    /// <summary>Tách batch theo dòng chỉ chứa GO (như sqlcmd/DbUp).</summary>
    public static IEnumerable<string> TachBatch(string sql)
    {
        return Regex.Split(sql, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase)
            .Where(b => !string.IsNullOrWhiteSpace(b));
    }
}
