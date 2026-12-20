using System.Text;
using Microsoft.Data.SqlClient;

namespace Database;

/// <summary>
///     Chạy: đặt biến môi trường DB_CONNECTION và DB_TEN_MONG_DOI rồi `dotnet run --project Database [tham số]`.
///     - mặc định: migration (KHÔNG tạo database; thêm `--tao-db` để tạo DB chưa có – Q46);
///     - `--sinh-du-lieu-gia [--xoa-truoc] [--hat-giong n]`: sinh dữ liệu giả (F1, Database/Tools/sinh-du-lieu-gia);
///     - `--kiem-tra-du-lieu-gia`: chạy 99_kiem_tra.sql (chỉ đọc, rollback) và in kết quả.
///     Trước khi kết nối, tên DB trong connection string phải khớp DB_TEN_MONG_DOI; sau khi kết nối, DB_NAME() phải khớp
///     lần nữa. Không in connection string.
/// </summary>
public static class Program
{
    public static int Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;

        var thamSo = ThamSoDongLenh.PhanTich(args);
        if (thamSo.Loi != null) return Loi(2, thamSo.Loi);

        var connectionString = thamSo.ConnectionString ?? Environment.GetEnvironmentVariable("DB_CONNECTION");
        if (string.IsNullOrWhiteSpace(connectionString))
            return Loi(2, "Thiếu connection string. Đặt biến môi trường DB_CONNECTION.");

        var tenMongDoi = Environment.GetEnvironmentVariable(KiemTraTenDb.BienMoiTruongTenMongDoi);
        var truoc = KiemTraTenDb.TruocKhiKetNoi(connectionString, tenMongDoi);
        if (!truoc.HopLe) return Loi(3, truoc.ThongBao + " Không kết nối.");

        DbUp.Engine.DatabaseUpgradeResult result;
        try
        {
            // Chỉ tạo DB khi có --tao-db; tên DB đã được kiểm tra ở bước trên.
            if (thamSo.TaoDb) Migrator.TaoDbNeuChuaCo(connectionString);

            var sau = KiemTraTenDb.SauKhiKetNoi(DocTenDb(connectionString), tenMongDoi!);
            if (!sau.HopLe) return Loi(3, sau.ThongBao + " Không chạy.");

            switch (thamSo.CheDo)
            {
                case CheDoChay.KiemTraDuLieuGia:
                    DuLieuGia.KiemTra(connectionString, Console.Out);
                    return 0;
                case CheDoChay.SinhDuLieuGia:
                    Console.WriteLine($"Sinh dữ liệu giả: hạt giống {thamSo.HatGiong}, xóa trước: {thamSo.XoaTruoc}.");
                    result = DuLieuGia.Sinh(connectionString, thamSo.HatGiong, thamSo.XoaTruoc);
                    break;
                default:
                    result = Migrator.Run(connectionString);
                    break;
            }
        }
        catch (SqlException ex)
        {
            // Không in ex.Message (có thể chứa tên server); chỉ in mã lỗi.
            return Loi(4, $"Lỗi kết nối/thực thi SQL (mã {ex.Number}).");
        }

        if (!result.Successful)
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.Error.WriteLine(result.ErrorScript is null
                ? $"Lỗi: {result.Error?.GetType().Name}"
                : $"Lỗi ở script {result.ErrorScript.Name}: {result.Error?.GetType().Name}");
            if (result.Error is SqlException sqlEx)
                Console.Error.WriteLine($"SQL lỗi {sqlEx.Number} (dòng {sqlEx.LineNumber}): {sqlEx.Message}");
            Console.ResetColor();
            return 1;
        }

        Console.ForegroundColor = ConsoleColor.Green;
        Console.WriteLine(thamSo.CheDo == CheDoChay.SinhDuLieuGia
            ? $"Sinh dữ liệu giả thành công ({result.Scripts.Count()} file)."
            : $"Migration thành công ({result.Scripts.Count()} script mới).");
        Console.ResetColor();
        return 0;
    }

    private static string? DocTenDb(string connectionString)
    {
        using var connection = new SqlConnection(connectionString);
        connection.Open();
        using var command = new SqlCommand("SELECT DB_NAME()", connection);
        return command.ExecuteScalar() as string;
    }

    private static int Loi(int maLoi, string thongBao)
    {
        Console.ForegroundColor = ConsoleColor.Red;
        Console.Error.WriteLine(thongBao);
        Console.ResetColor();
        return maLoi;
    }
}
