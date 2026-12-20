using Service.ThanhToan;

namespace Service.Tests;

public class GiaLapTests
{
    private const string BiMat = "bi-mat-thu-nghiem-dai-hon-32-ky-tu!!";

    [Fact]
    public void Chu_ky_dung_thi_hop_le_sai_mot_truong_thi_bi_tu_choi()
    {
        var ky = GiaLap.Ky(BiMat, "ESS1", 500000, "OK", "GL1");
        Assert.True(GiaLap.Dung(BiMat, "ESS1", 500000, "OK", "GL1", ky));
        Assert.False(GiaLap.Dung(BiMat, "ESS1", 400000, "OK", "GL1", ky));
        Assert.False(GiaLap.Dung(BiMat, "ESS1", 500000, "LOI", "GL1", ky));
        Assert.False(GiaLap.Dung("bi-mat-khac-dai-hon-32-ky-tu-nhe!!!!", "ESS1", 500000, "OK", "GL1", ky));
    }
}
