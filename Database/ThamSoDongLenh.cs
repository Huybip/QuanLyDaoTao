namespace Database;

/// <summary>Chế độ chạy của project Database.</summary>
public enum CheDoChay
{
    /// <summary>Chạy migration trong Scripts/ (mặc định).</summary>
    Migration,

    /// <summary>Chạy các file sinh dữ liệu giả trong Tools/sinh-du-lieu-gia/ (F1).</summary>
    SinhDuLieuGia,

    /// <summary>Chạy file kiểm tra dữ liệu giả (chỉ đọc, rollback).</summary>
    KiemTraDuLieuGia
}

/// <summary>
///     Kết quả phân tích tham số dòng lệnh. <see cref="Loi" /> khác null = tham số sai, không chạy gì.
/// </summary>
public sealed record ThamSoDongLenh(
    CheDoChay CheDo,
    bool TaoDb,
    bool XoaTruoc,
    int HatGiong,
    string? ConnectionString,
    string? Loi)
{
    public const int HatGiongMacDinh = 2026;

    public const string TaoDbArg = "--tao-db";
    public const string SinhDuLieuGiaArg = "--sinh-du-lieu-gia";
    public const string XoaTruocArg = "--xoa-truoc";
    public const string HatGiongArg = "--hat-giong";
    public const string KiemTraDuLieuGiaArg = "--kiem-tra-du-lieu-gia";

    /// <summary>
    ///     Phân tích tham số. Quy tắc: <c>--xoa-truoc</c>, <c>--hat-giong</c> chỉ đi với <c>--sinh-du-lieu-gia</c>;
    ///     <c>--tao-db</c> chỉ đi với migration; <c>--hat-giong</c> cần số nguyên không âm; tham số lạ → lỗi.
    ///     Tham số không bắt đầu bằng <c>--</c> là connection string (không khuyến khích, nên dùng env DB_CONNECTION).
    /// </summary>
    public static ThamSoDongLenh PhanTich(IReadOnlyList<string> args)
    {
        bool taoDb = false, sinh = false, xoaTruoc = false, kiemTra = false, coHatGiong = false;
        var hatGiong = HatGiongMacDinh;
        string? connectionString = null;

        for (var i = 0; i < args.Count; i++)
        {
            var arg = args[i]?.Trim() ?? "";
            if (arg.Length == 0) continue;

            if (!arg.StartsWith("--", StringComparison.Ordinal))
            {
                if (connectionString != null) return Sai("Chỉ được truyền một connection string.");
                connectionString = arg;
                continue;
            }

            switch (arg.ToLowerInvariant())
            {
                case TaoDbArg:
                    taoDb = true;
                    break;
                case SinhDuLieuGiaArg:
                    sinh = true;
                    break;
                case XoaTruocArg:
                    xoaTruoc = true;
                    break;
                case KiemTraDuLieuGiaArg:
                    kiemTra = true;
                    break;
                case HatGiongArg:
                    if (i + 1 >= args.Count || !int.TryParse(args[i + 1], out hatGiong) || hatGiong < 0)
                        return Sai($"{HatGiongArg} cần một số nguyên không âm.");
                    coHatGiong = true;
                    i++;
                    break;
                default:
                    return Sai($"Tham số không hợp lệ: {arg}");
            }
        }

        if (sinh && kiemTra) return Sai($"Không dùng đồng thời {SinhDuLieuGiaArg} và {KiemTraDuLieuGiaArg}.");
        if (taoDb && (sinh || kiemTra)) return Sai($"{TaoDbArg} chỉ dùng khi chạy migration.");
        if (xoaTruoc && !sinh) return Sai($"{XoaTruocArg} chỉ dùng cùng {SinhDuLieuGiaArg}.");
        if (coHatGiong && !sinh) return Sai($"{HatGiongArg} chỉ dùng cùng {SinhDuLieuGiaArg}.");

        var cheDo = sinh ? CheDoChay.SinhDuLieuGia : kiemTra ? CheDoChay.KiemTraDuLieuGia : CheDoChay.Migration;
        return new ThamSoDongLenh(cheDo, taoDb, xoaTruoc, hatGiong, connectionString, null);
    }

    private static ThamSoDongLenh Sai(string loi)
    {
        return new ThamSoDongLenh(CheDoChay.Migration, false, false, HatGiongMacDinh, null, loi);
    }
}
