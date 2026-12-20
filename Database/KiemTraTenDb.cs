using Microsoft.Data.SqlClient;

namespace Database;

/// <summary>
///     Rào chắn tên DB (Q46): chỉ chạy migration khi tên DB trong connection string và tên DB thực tế sau khi kết nối
///     đều khớp biến môi trường <see cref="BienMoiTruongTenMongDoi" />. Thông báo không bao giờ chứa connection string.
/// </summary>
public static class KiemTraTenDb
{
    public const string BienMoiTruongTenMongDoi = "DB_TEN_MONG_DOI";

    /// <summary>
    ///     Kiểm tra trước khi mở bất kỳ kết nối nào: đọc <c>InitialCatalog</c> từ connection string và so với tên mong đợi
    ///     (không phân biệt hoa thường).
    /// </summary>
    public static KetQuaKiemTraTenDb TruocKhiKetNoi(string? connectionString, string? tenMongDoi)
    {
        if (string.IsNullOrWhiteSpace(tenMongDoi))
            return KetQuaKiemTraTenDb.Loi($"Thiếu biến môi trường {BienMoiTruongTenMongDoi}.");
        if (string.IsNullOrWhiteSpace(connectionString))
            return KetQuaKiemTraTenDb.Loi("Thiếu connection string.");

        string tenTrongChuoi;
        try
        {
            tenTrongChuoi = new SqlConnectionStringBuilder(connectionString).InitialCatalog;
        }
        catch (Exception ex) when (ex is ArgumentException or FormatException or KeyNotFoundException)
        {
            return KetQuaKiemTraTenDb.Loi("Connection string không hợp lệ.");
        }

        if (string.IsNullOrWhiteSpace(tenTrongChuoi))
            return KetQuaKiemTraTenDb.Loi("Connection string không có tên DB (Initial Catalog / Database).");

        return Khop(tenTrongChuoi, tenMongDoi)
            ? KetQuaKiemTraTenDb.Dat()
            : KetQuaKiemTraTenDb.Loi($"Tên DB trong connection string khác {BienMoiTruongTenMongDoi}.");
    }

    /// <summary>
    ///     Kiểm tra sau khi kết nối: kết quả <c>SELECT DB_NAME()</c> phải khớp tên mong đợi.
    /// </summary>
    public static KetQuaKiemTraTenDb SauKhiKetNoi(string? tenDbThucTe, string tenMongDoi)
    {
        return Khop(tenDbThucTe, tenMongDoi)
            ? KetQuaKiemTraTenDb.Dat()
            : KetQuaKiemTraTenDb.Loi($"DB_NAME() sau khi kết nối khác {BienMoiTruongTenMongDoi}.");
    }

    private static bool Khop(string? a, string? b)
    {
        return !string.IsNullOrWhiteSpace(a) && !string.IsNullOrWhiteSpace(b) &&
               string.Equals(a.Trim(), b.Trim(), StringComparison.OrdinalIgnoreCase);
    }
}

public sealed record KetQuaKiemTraTenDb(bool HopLe, string ThongBao)
{
    public static KetQuaKiemTraTenDb Dat()
    {
        return new KetQuaKiemTraTenDb(true, "");
    }

    public static KetQuaKiemTraTenDb Loi(string thongBao)
    {
        return new KetQuaKiemTraTenDb(false, thongBao);
    }
}
