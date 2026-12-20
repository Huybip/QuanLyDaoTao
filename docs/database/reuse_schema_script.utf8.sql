/****** Object:  Table [dbo].[dmChuyenNganh]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmChuyenNganh](
	[ID_chuyen_nganh] [int] IDENTITY(1,1) NOT NULL,
	[Ma_chuyen_nganh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chuyen_nganh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nganh] [int] NULL,
	[Chuyen_nganh_En] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ky_thuat] [int] NULL,
	[ID_khoa_new] [int] NULL,
	[Khoi_su_pham] [bit] NULL,
	[ID_chuong_trinh] [int] NULL,
	[Ky_hieu_cn] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Sort_TT] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_chuyen_nganh_goc] [int] NULL,
	[ID_khoi_nganh] [int] NULL,
	[Ngon_ngu_dao_tao_cn] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isSauDaiHoc] [bit] NULL,
	[ID_LoaiBangTN] [int] NULL,
	[is_deleted] [bit] NOT NULL,
	[created_time] [datetime] NOT NULL,
	[created_user_id] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NOT NULL,
	[last_modified_user_id] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MaChuyenNganhCu] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ma_chuyen_nganh_ts] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[STT] [int] NULL,
	[IdTruong] [int] NULL,
 CONSTRAINT [PK_dmChuyenNganh] PRIMARY KEY CLUSTERED 
(
	[ID_chuyen_nganh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmHe]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmHe](
	[ID_he] [int] IDENTITY(1,1) NOT NULL,
	[Ma_he] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_he] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Quy_che] [int] NOT NULL,
	[Ten_he_en] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_bac_hoc] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Loai_dao_tao] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Loai_dao_tao_en] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngon_ngu_dao_tao] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Thoi_gian_dao_tao] [real] NULL,
	[isDoi_tuong_SDH] [bit] NULL,
	[Doi_tuong_dao_tao] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[He_ngoai_truong] [int] NULL,
	[NghienCuuSinh] [bit] NULL,
	[is_deleted] [bit] NOT NULL,
	[created_time] [datetime] NOT NULL,
	[created_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NOT NULL,
	[last_modified_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsTuyenSinh] [bit] NULL,
	[Ten_bac_hoc_en] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_xep_kh_den_lop] [bit] NULL,
	[Ma_he_cu] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FileGiayBaoNhapHoc] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_xep_kh_toan_khoa] [bit] NULL,
	[LoaiHeSDH] [int] NULL,
	[IdTruong] [int] NULL,
 CONSTRAINT [PK_svHe] PRIMARY KEY CLUSTERED 
(
	[ID_he] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmKhoa]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmKhoa](
	[ID_khoa] [int] IDENTITY(1,1) NOT NULL,
	[Ma_khoa] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_khoa] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_khoa_en] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_khoa_cu] [int] NULL,
	[Ma_dong_tui_thi] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb_nhap_ky_luat1] [int] NULL,
	[ID_cb_nhap_ky_luat] [int] NULL,
	[is_deleted] [bit] NOT NULL,
	[created_time] [datetime] NOT NULL,
	[created_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NOT NULL,
	[last_modified_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isActive] [bit] NULL,
	[STT] [int] NULL,
	[IdTruong] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[ID_khoa] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmLoaiChungChiSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmLoaiChungChiSinhVien](
	[ID_chung_chi] [int] IDENTITY(1,1) NOT NULL,
	[Ky_hieu] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Loai_chung_chi] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Thoi_han_chung_chi] [int] NULL,
	[Loai_chung_chi_En] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_mien_sinh_vien_nuoc_ngoai] [bit] NULL,
 CONSTRAINT [PK_MARK_LoaiChungChi_TC] PRIMARY KEY CLUSTERED 
(
	[ID_chung_chi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmMonHoc]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmMonHoc](
	[ID_mon] [int] IDENTITY(1,1) NOT NULL,
	[Ky_hieu] [nvarchar](225) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Ten_viet_tat] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_mon] [nvarchar](260) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_tieng_anh] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_bm] [int] NULL,
	[ID_he_dt] [int] NULL,
	[ID_nhom_hp] [int] NULL,
	[HP_thuc_hanh] [int] NULL,
	[Chat_luong_cao] [bit] NULL,
	[ID_khoa_nhap_diem_cu] [int] NULL,
	[Mo_ta] [nvarchar](3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[KhoaQLHP] [int] NULL,
	[Viet_tat] [nchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TN_Hoa] [int] NULL,
	[Day_TV] [bit] NULL,
	[IELTS] [bit] NULL,
	[EAP] [bit] NULL,
	[Mon_TA] [bit] NULL,
	[isMonChung] [bit] NULL,
	[So_hoc_trinh_mh] [int] NULL,
	[Ly_thuyet_mh] [int] NULL,
	[Thuc_hanh_mh] [int] NULL,
	[Bai_tap_mh] [int] NULL,
	[Mon_thuc_hanh_mh] [bit] NULL,
	[He_so_diem] [real] NULL,
	[He_so_mon] [real] NULL,
	[ID_khoa_nhap_diem] [int] NULL,
	[Tinh_chat_mon] [int] NULL,
	[So_hoc_trinh] [int] NULL,
	[ID_hinh_thuc_thi] [int] NULL,
	[ID_hinh_thuc_thi_khac] [int] NULL,
	[Ly_thuyet] [int] NULL,
	[Thuc_hanh] [int] NULL,
	[Mon_chung_chi] [bit] NULL,
	[Mon_hoc_bo_sung] [bit] NULL,
	[MaCongThuc] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[KhoaPC] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Bai_tap] [int] NOT NULL,
	[Bai_tap_lon] [int] NOT NULL,
	[Thao_luan] [int] NOT NULL,
	[Tich_hop] [int] NOT NULL,
	[Kiem_tra] [int] NOT NULL,
	[Thuc_tap] [int] NOT NULL,
	[Thi_nghiem] [int] NOT NULL,
	[Tu_hoc] [int] NOT NULL,
	[ID_khoa] [int] NULL,
	[ID_loai_mon] [int] NULL,
	[ID_cong_thuc_mon] [int] NULL,
	[Huong_dan_hoc_tap] [int] NULL,
	[So_phut_thi] [int] NOT NULL,
	[ID_hinh_thuc_hoc] [int] NOT NULL,
	[ID_hinh_thuc_hoc_khac] [int] NOT NULL,
	[ThongTu_QuyChe] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isActive] [bit] NOT NULL,
	[Ghi_chu] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Mon_nhap_diem_chu] [bit] NULL,
	[TinhChatHocPhiRieng] [bit] NOT NULL,
	[So_hoc_trinh_ly_thuyet] [real] NULL,
	[So_hoc_trinh_thuc_hanh] [real] NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_hinh_thuc_thi_pham_vi] [nvarchar](300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[SoTietMoiTinChi] [real] NULL,
	[ngon_ngu_id] [int] NULL,
	[IdTruong] [int] NULL,
 CONSTRAINT [PK_dmMonHoc] PRIMARY KEY CLUSTERED 
(
	[ID_mon] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmNganh]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmNganh](
	[ID_nganh] [int] IDENTITY(1,1) NOT NULL,
	[Ma_nganh] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_nganh] [nvarchar](300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_nganh_En] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_khoa] [int] NULL,
	[So_nam_dao_tao] [real] NULL,
	[Ma_kh] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ma_nganh_cu] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[STT] [int] NULL,
	[is_deleted] [bit] NOT NULL,
	[created_time] [datetime] NOT NULL,
	[created_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NOT NULL,
	[last_modified_user_id] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdTruong] [int] NULL,
 CONSTRAINT [PK_dmNganh] PRIMARY KEY CLUSTERED 
(
	[ID_nganh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmTrangThaiHoc]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmTrangThaiHoc](
	[ID_tt] [int] IDENTITY(1,1) NOT NULL,
	[Trang_thai] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_svTrangThaiHoc] PRIMARY KEY CLUSTERED 
(
	[ID_tt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmXepLoaiHocTap]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmXepLoaiHocTap](
	[ID_xep_loai] [int] IDENTITY(1,1) NOT NULL,
	[Xep_loai] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Tu_diem] [real] NOT NULL,
	[Den_diem] [real] NOT NULL,
	[Xep_loai_en] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThongTu_QuyChe] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_MARK_XepLoaiHocTap_TC] PRIMARY KEY CLUSTERED 
(
	[ID_xep_loai] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[dmXeploaiRenLuyen]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dmXeploaiRenLuyen](
	[ID_xep_loai] [int] IDENTITY(1,1) NOT NULL,
	[Xep_loai] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tu_diem] [int] NULL,
	[Den_diem] [int] NULL,
	[He_so] [real] NULL,
	[Xep_loai_en] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NamHoc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_svXeploaiRenLuyen] PRIMARY KEY CLUSTERED 
(
	[ID_xep_loai] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MARK_ChuanDauRa_ChungChi]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MARK_ChuanDauRa_ChungChi](
	[ID_dt] [int] NOT NULL,
	[ID_chung_chi] [int] NOT NULL,
 CONSTRAINT [PK_MARK_ChuanDauRa_ChungChi] PRIMARY KEY CLUSTERED 
(
	[ID_dt] ASC,
	[ID_chung_chi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MARK_ChungChiSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MARK_ChungChiSinhVien](
	[ID_sv] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_dt] [int] NOT NULL,
	[ID_chung_chi] [int] NOT NULL,
	[Lan_xet] [int] NOT NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_xep_loai] [int] NULL,
	[TBCHT10] [real] NULL,
	[Sohieu_ChungChi] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_bao_danh] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_vao_so] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoi_dong_thi] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tu_ngay] [date] NULL,
	[Den_ngay] [date] NULL,
	[So_quyet_dinh] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayQD] [date] NULL,
	[Ma_cb] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nghe] [real] NULL,
	[Noi] [real] NULL,
	[Doc] [real] NULL,
	[Viet] [real] NULL,
	[Diem_TracNghiem] [real] NULL,
	[Diem_ThucHanh] [real] NULL,
	[TBCHT] [real] NULL,
	[Dat] [bit] NOT NULL,
	[CreateDate] [datetime] NULL,
	[UpdateDate] [datetime] NULL,
	[GhiChuCC] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ghi_chu] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Diem_LyThuyet] [real] NULL,
	[Ma_cb_cap_chung_chi] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isDa_cap_chung_chi] [bit] NULL,
	[Ngay_cap_chung_chi] [datetime] NULL,
	[ID_dot_xet] [int] NULL,
	[Locked] [bit] NULL,
	[Ma_cb_Update] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[stt] [int] NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_MARK_ChungChiSinhVien] PRIMARY KEY CLUSTERED 
(
	[ID_sv] ASC,
	[ID_dt] ASC,
	[ID_chung_chi] ASC,
	[Lan_xet] ASC,
	[Nam_hoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[ID_SV] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_mon] [int] NOT NULL,
	[ID_dt] [int] NOT NULL,
	[TBCMH_Lan1] [real] NULL,
	[TBCMH_CaoNhat] [real] NULL,
	[So_tin_chi] [real] NULL,
	[DiemChu_Lan1] [nvarchar](2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemSo_Lan1] [real] NOT NULL,
	[DiemChu_CaoNhat] [nvarchar](2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemSo_CaoNhat] [real] NOT NULL,
	[Mon_Tot_Nghiep] [bit] NOT NULL,
	[Mon_KhongTinh_TBCMH] [bit] NOT NULL,
	[Nhom_mon_tu_chon] [int] NOT NULL,
	[So_mon_tu_chon_DaHoc] [int] NOT NULL,
	[So_mon_dang_ky] [int] NOT NULL,
	[Tu_chon] [bit] NOT NULL,
	[Ghi_chu_Lan1] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ghi_chu_cao_nhat] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SoLan_ThiHocLai] [int] NOT NULL,
	[ID_mon_tuong_duong] [int] NOT NULL,
	[Nhom_tu_chon_chung] [int] NULL,
	[Kien_thuc] [int] NULL,
	[Mon_dk_tn] [bit] NULL,
	[Mon_chuan_dau_ra] [bit] NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MARK_TongHopKy]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MARK_TongHopKy](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[ID_sv] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Hoc_ky] [int] NOT NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Ky_phu] [bit] NOT NULL,
	[So_tc_hoc_tap] [real] NULL,
	[So_tc_tich_luy] [real] NULL,
	[So_tc_thi_lai] [real] NULL,
	[So_tc_hoc_lai] [real] NULL,
	[TBCHT] [real] NULL,
	[TBCHT10] [real] NULL,
	[ID_xep_loai_ht] [int] NULL,
	[TBCRL] [real] NULL,
	[ID_xep_loai_rl] [int] NULL,
	[Dat_tien_do] [bit] NULL,
	[Khong_dat_mon_chung_chi] [bit] NULL,
	[ID_xep_loai] [int] NULL,
	[TBCHT_KY1] [real] NULL,
	[TBCHT_KY_Max] [real] NULL,
	[So_diem_thi_duoi_5] [int] NULL,
	[So_mon_tbc_duoi_5] [int] NULL,
	[So_diem_tp_duoi_5] [int] NULL,
	[TBCHT_Lan1] [real] NULL,
	[TBCHT10_Lan1] [real] NULL,
	[So_tc_hoc_tap_Lan1] [real] NULL,
	[So_tc_tich_luy_Lan1] [real] NULL,
	[TBCTL_Lan1] [real] NULL,
	[TBCTL10_Lan1] [real] NULL,
	[TBCTL] [real] NULL,
	[TBCTL10] [real] NULL,
	[ID_xep_loai_ht_Lan1] [int] NULL,
	[TBCTL_PhucKhao] [real] NULL,
	[Tong_diem_ht10] [real] NULL,
	[so_mon_hoan_thi] [int] NULL,
 CONSTRAINT [PK_MARK_TongHopKy] PRIMARY KEY CLUSTERED 
(
	[ID_sv] ASC,
	[Hoc_ky] ASC,
	[Nam_hoc] ASC,
	[Ky_phu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MARK_TongHopToanKhoa]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MARK_TongHopToanKhoa](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[ID_sv] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_dt] [int] NOT NULL,
	[So_tc_hoc_tap] [int] NULL,
	[So_tc_tich_luy] [int] NULL,
	[So_tc_thi_lai] [int] NULL,
	[So_tc_hoc_lai] [int] NULL,
	[TBCHT] [real] NULL,
	[TBCHT10] [real] NULL,
	[ID_xep_loai_ht] [int] NULL,
	[TBCRL] [real] NULL,
	[ID_xep_loai_rl] [int] NULL,
	[Dat_tien_do] [bit] NULL,
	[Khong_dat_mon_chung_chi] [bit] NULL,
	[So_tc_hoc_tap_Lan1] [real] NULL,
	[So_tc_tich_luy_Lan1] [real] NULL,
	[TBCHT10_Lan1] [real] NULL,
	[TBCHT_Lan1] [real] NULL,
	[TBCTL10_Lan1] [real] NULL,
	[TBCTL_Lan1] [real] NULL,
	[TBCTL10] [real] NULL,
	[TBCTL] [real] NULL,
	[ID_xep_loai_ht_Lan1] [int] NULL,
	[So_diem_tp_duoi_5] [int] NULL,
	[So_mon_tbc_duoi_5] [int] NULL,
	[So_diem_thi_duoi_5] [int] NULL,
	[Diem_thi_lan1] [int] NULL,
	[So_mon_thi_lai] [int] NULL,
	[So_mon_hoc_lai] [int] NULL,
	[so_mon_hoan_thi] [int] NULL,
 CONSTRAINT [PK_MARK_TongHopToanKhoa] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_ChuongTrinhDaoTao]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_ChuongTrinhDaoTao](
	[ID_dt] [int] IDENTITY(1,1) NOT NULL,
	[ID_he] [int] NULL,
	[ID_khoa] [int] NULL,
	[Khoa_hoc] [int] NULL,
	[ID_chuyen_nganh] [int] NULL,
	[So_hoc_trinh] [real] NULL,
	[So_ky_hoc] [int] NULL,
	[So] [int] NULL,
	[MaKhung] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_khoa_cu4] [int] NULL,
	[ID_khoa_new] [int] NULL,
	[isLock] [bit] NOT NULL,
	[ModifyDate] [datetime] NULL,
	[ModifyUserName] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ky_hieu_ctdt] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nien_khoa_ctdt] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[id_nganh] [int] NULL,
	[id_dinh_huong] [int] NULL,
 CONSTRAINT [PK_PLAN_ChuongTrinhDaoTao] PRIMARY KEY CLUSTERED 
(
	[ID_dt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet](
	[ID_dt_mon] [int] IDENTITY(1,1) NOT NULL,
	[ID_dt] [int] NOT NULL,
	[ID_mon] [int] NOT NULL,
	[Ky_thu] [int] NULL,
	[So_hoc_trinh] [real] NULL,
	[Ly_thuyet] [int] NULL,
	[Thuc_hanh] [int] NULL,
	[Bai_tap] [int] NULL,
	[Bai_tap_lon] [int] NULL,
	[Thuc_tap] [int] NULL,
	[Tu_chon] [bit] NULL,
	[STT_mon] [int] NULL,
	[He_so] [real] NULL,
	[Kien_thuc] [int] NULL,
	[Khong_tinh_TBCHT] [bit] NULL,
	[Nhom_tu_chon] [int] NULL,
	[Tu_hoc] [int] NULL,
	[So_hoc_trinh_tien_quyet] [int] NULL,
	[Ma_khoa_phu_trach] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Mon_tot_nghiep] [bit] NULL,
	[Mon_Main] [int] NULL,
	[Nhom_mon_sub] [int] NULL,
	[Mon_chuan_dau_ra] [bit] NULL,
	[Thao_luan] [int] NULL,
	[Thi_nghiem] [int] NULL,
	[HocPhan_DaiCuong] [bit] NULL,
	[HP_tuong_duong] [int] NULL,
	[Dac_biet] [bit] NULL,
	[Mon_tot_nghiep_thuc_hanh] [bit] NULL,
	[Ma_ct] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Elearning] [bit] NULL,
	[Mon_nganh] [bit] NULL,
	[Mon_toan_truong] [bit] NULL,
	[Mon_thuc_hanh] [bit] NULL,
	[Mon_Private] [bit] NULL,
	[Ty_le_ly_thuyet] [int] NULL,
	[Ty_le_thuc_hanh] [int] NULL,
	[Nhom_tu_chon_nganh] [int] NULL,
	[Nhom_tu_chon_chung] [int] NULL,
	[ID_hinh_thuc_thi_khac] [int] NULL,
	[ID_hinh_thuc_thi] [int] NULL,
	[So_hoc_trinh_thuc_hanh] [real] NULL,
	[So_hoc_trinh_ly_thuyet] [real] NULL,
	[Mon_khoa_luan] [bit] NULL,
	[Mon_ly_thuyet_thuc_hanh] [bit] NULL,
	[ID_cong_thuc] [int] NULL,
	[ID_cong_thuc_cu] [int] NULL,
	[ID_phongs] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Mon_dk_tn] [bit] NULL,
	[Locked_mon_hoc] [bit] NULL,
	[ModifyDate] [datetime] NULL,
	[ModifyUserName] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[HPThay] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MaHPTT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_mon1] [int] NULL,
	[Tich_hop] [int] NOT NULL,
	[Kiem_tra] [int] NOT NULL,
	[Phan_tram_kiem_tra] [int] NULL,
	[Mon_chuyen_doi] [bit] NULL,
	[ID_loai_mon] [int] NULL,
	[Huong_dan_hoc_tap] [int] NULL,
	[ID_hinh_thuc_hoc] [int] NOT NULL,
	[ID_hinh_thuc_hoc_khac] [int] NOT NULL,
	[So_phut_thi] [int] NOT NULL,
	[So_hoc_trinh_thuc_tap] [real] NULL,
	[ThongTu_QuyChe_MonCTDT] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isMonDaiDien] [bit] NULL,
	[id_mon_dai_dien] [int] NULL,
	[ChuongTrinh1] [int] NULL,
	[ChuongTrinh2] [int] NULL,
	[ChuongTrinh3] [int] NULL,
	[ChuongTrinh4] [int] NULL,
	[ChuongTrinh5] [int] NULL,
	[ChuongTrinh6] [int] NULL,
	[MaCTDTKhung] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MaCTDTChiTiet] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_mon_dk_xet_tt] [bit] NULL,
	[ngon_ngu_id] [int] NULL,
	[is_mien_hoc] [bit] NULL,
	[stu_doituongdaotao_ids] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ID_dt] [int] NOT NULL,
	[Nhom_tu_chon] [int] NOT NULL,
	[So_mon_tu_chon] [int] NOT NULL,
	[So_mon_dang_ky] [int] NOT NULL,
	[So_tin_chi_tu_chon] [real] NOT NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[BatBuoc] [bit] NULL,
	[DoiTuongSinhVien] [int] NULL,
	[IdMaNhom] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_nhom] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_PLAN_ChuongTrinhDaoTaoNhomTuChon] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc](
	[ID_rb] [int] IDENTITY(1,1) NOT NULL,
	[ID_dt] [int] NULL,
	[ID_mon] [int] NOT NULL,
	[ID_mon_rb] [int] NOT NULL,
	[Loai_rang_buoc] [int] NOT NULL,
	[isActive] [bit] NOT NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_PLAN_ChuongTrinhDaoTaoRangBuoc] PRIMARY KEY CLUSTERED 
(
	[ID_rb] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_HocKyDangKy_TC]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_HocKyDangKy_TC](
	[Ky_dang_ky] [int] IDENTITY(1,1) NOT NULL,
	[Dot] [int] NOT NULL,
	[Hoc_ky] [int] NOT NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Tu_ngay] [datetime] NULL,
	[Den_ngay] [datetime] NULL,
	[Chon_dang_ky] [bit] NULL,
	[Ky_phu] [bit] NULL,
	[Ngay_het_han_duyet] [datetime] NULL,
	[Ngay_het_han_nd] [datetime] NULL,
	[Mo_ta_chi_tiet] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tu_tuan] [int] NULL,
	[Den_tuan] [int] NULL,
	[Hoc_tu_nguyen] [bit] NULL,
	[lock] [bit] NULL,
	[lock_ds_lop] [bit] NULL,
	[Khoa_xep_TKB] [bit] NULL,
	[Ky_chinh] [bit] NULL,
	[Tu_nam] [int] NULL,
	[Den_nam] [int] NULL,
	[LoaiTuyChinh] [int] NULL,
	[ID_phan_loai] [int] NOT NULL,
	[id_he] [int] NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[dmloaigiohoc_id] [int] NULL,
 CONSTRAINT [PK_PLAN_HocKyDangKy] PRIMARY KEY CLUSTERED 
(
	[Ky_dang_ky] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_LopTinChi_TC]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_LopTinChi_TC](
	[ID_lop_tc] [int] IDENTITY(1,1) NOT NULL,
	[ID_lop_lt] [int] NOT NULL,
	[ID_mon_tc] [int] NOT NULL,
	[STT_lop] [int] NULL,
	[So_sv_min] [int] NULL,
	[So_sv_max] [int] NULL,
	[Ca_hoc] [int] NULL,
	[So_tiet_tuan] [int] NULL,
	[ID_phong] [int] NULL,
	[ID_cb] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb2] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb3] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb4] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb5] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Huy_lop] [bit] NULL,
	[Ly_do] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nhom_dang_ky] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_thi] [datetime] NULL,
	[BT] [bit] NULL,
	[So_sv1] [int] NULL,
	[So_sv2] [int] NULL,
	[So_sv3] [int] NULL,
	[So_sv4] [int] NULL,
	[So_sv5] [int] NULL,
	[Cho_trong] [int] NULL,
	[Ten_lop_hp] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nhom_chuyen_nganh] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nhom_nganh] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tu_nam] [int] NULL,
	[Den_nam] [int] NULL,
	[Tu_tuan] [int] NULL,
	[Den_tuan] [int] NULL,
	[Tu_ngay] [datetime] NULL,
	[Den_ngay] [datetime] NULL,
	[ID_dts] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_lops] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Si_so] [int] NULL,
	[is_MienHoc] [bit] NULL,
	[He_so_ngoai_gio] [real] NULL,
	[Ghi_chu] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tu_nguyen] [bit] NULL,
	[isThuc_hanh] [bit] NULL,
	[isHien_thi_tren_cong] [bit] NULL,
	[ID_lop_con] [int] NULL,
	[Ma_nhom] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[BarCode2] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ca_thi] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoan_thanh] [bit] NULL,
	[ID_cb_DieuPhoiMon] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cong_thuc_tinh_diem] [int] NULL,
	[Duyet_cong_thuc_tinh_diem] [int] NULL,
	[ID_cb_duyet_cong_thuc_tinh_diem] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ly_do_khong_duyet_cong_thuc] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_thi_ket_thuc_mon] [date] NULL,
	[Ngay_het_han_nhap_diem_tp] [date] NULL,
	[Ngay_het_han_nhap_diem] [date] NULL,
	[Mon_thi_BT_nhom] [bit] NULL,
	[BarCode] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_hinh_thuc_thi] [int] NULL,
	[IdCanBoNhapDiemThi] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[HeSoDuongXa] [float] NOT NULL,
	[ID_kh_mon] [int] NOT NULL,
	[Lock_lop_tc] [bit] NOT NULL,
	[Loai_lop] [int] NOT NULL,
	[isLop_chat_luong_cao] [bit] NOT NULL,
	[isHien_thi_tren_cong_sv] [bit] NOT NULL,
	[GiangVienPTHPId] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[trang_thai_tai_chinh] [int] NOT NULL,
	[lop_tin_chi_trang_thai_id] [int] NULL,
	[stu_nhomlop_ids] [int] NOT NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoc_ky_vao_diem] [int] NULL,
	[Nam_hoc_vao_diem] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdLopCu] [int] NULL,
	[khoa_hoc_temp] [int] NULL,
	[ID_cb_cu] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb_new] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cb2_new] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[id_loai_lop] [int] NULL,
	[giai_doan] [int] NULL,
	[gioi_tinh] [int] NULL,
 CONSTRAINT [PK_PLAN_LopTinChi] PRIMARY KEY CLUSTERED 
(
	[ID_lop_tc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_MonTinChi_TC]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_MonTinChi_TC](
	[ID_mon_tc] [int] IDENTITY(1,1) NOT NULL,
	[Ky_dang_ky] [int] NOT NULL,
	[Ky_hieu_lop_tc] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_mon] [int] NULL,
	[So_tin_chi] [int] NULL,
	[He_so] [real] NULL,
	[So_tien] [int] NULL,
	[Ly_thuyet] [int] NULL,
	[Thuc_hanh] [int] NULL,
	[Bai_tap] [int] NULL,
	[Bai_tap_lon] [int] NULL,
	[Locked] [bit] NULL,
	[Elearning] [bit] NULL,
	[Ngay_dang_ky] [date] NULL,
	[Ghi_chu] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_co_so_dao_tao] [int] NULL,
	[So_tin_chi_lt] [int] NULL,
	[So_tin_chi_th] [int] NULL,
	[Thuc_tap] [int] NOT NULL,
	[Tu_chon] [int] NOT NULL,
	[Tu_hoc] [int] NOT NULL,
	[Thao_luan] [int] NOT NULL,
	[Thi_nghiem] [int] NOT NULL,
	[Tich_hop] [int] NOT NULL,
	[Kiem_tra] [int] NOT NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_PLAN_MonTinChi_TC] PRIMARY KEY CLUSTERED 
(
	[ID_mon_tc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PLAN_QuyDinhSoTinChi_TC]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC](
	[ID_quy_dinh_dang_ky] [int] IDENTITY(1,1) NOT NULL,
	[ID_he] [int] NOT NULL,
	[ID_khoa] [int] NOT NULL,
	[Khoa_hoc] [int] NOT NULL,
	[Ky_dang_ky] [int] NOT NULL,
	[ID_khoa_cu7] [int] NOT NULL,
	[So_hoc_trinh_min_bt] [int] NULL,
	[So_hoc_trinh_max_bt] [int] NULL,
	[So_hoc_trinh_option_bt] [int] NULL,
	[Check_so_hoc_trinh_min_bt] [bit] NULL,
	[Check_so_hoc_trinh_max_bt] [bit] NULL,
	[So_hoc_trinh_min_yeu] [int] NULL,
	[So_hoc_trinh_max_yeu] [int] NULL,
	[So_hoc_trinh_option_yeu] [int] NULL,
	[Check_so_hoc_trinh_min_yeu] [bit] NULL,
	[Check_so_hoc_trinh_max_yeu] [bit] NULL,
	[Tu_ngay1] [datetime] NULL,
	[Den_ngay1] [datetime] NULL,
	[Tu_ngay2] [datetime] NULL,
	[Den_ngay2] [datetime] NULL,
	[ID_chuyen_nganh] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Check_tai_chinh] [bit] NOT NULL,
	[So_tien_no_toi_da] [int] NOT NULL,
	[Mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Cho_phep_can_bo_dang_ky] [bit] NOT NULL,
	[Can_bo_dang_ky_tu_ngay] [datetime] NULL,
	[Can_bo_dang_ky_den_ngay] [datetime] NULL,
	[Tuy_chon_dang_ky1] [bit] NOT NULL,
	[Tuy_chon_dang_ky2] [bit] NOT NULL,
	[Phan_tram_hoc_trinh_min_ctdt] [decimal](5, 2) NOT NULL,
	[Phan_tram_hoc_trinh_max_ctdt] [decimal](5, 2) NOT NULL,
	[Check_so_hoc_trinh_min_ctdt] [bit] NOT NULL,
	[Check_so_hoc_trinh_max_ctdt] [bit] NOT NULL,
	[user_dang_ky_ids] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_loai_dang_ky] [int] NULL,
	[trang_thai] [tinyint] NULL,
	[ky_dang_kys] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_check_theo_pham_vi_nhom_lop] [bit] NULL,
	[is_check_theo_pham_vi_lop_hanh_chinh] [bit] NULL,
	[is_check_theo_pham_vi_khoi_nganh] [bit] NULL,
	[opened_at] [datetime] NULL,
	[closed_at] [datetime] NULL,
	[cache_ttl_days_override] [int] NULL,
	[tinh_hoc_phi_theo_so_du] [bit] NULL,
	[yeu_cau_chot_du_lieu] [bit] NOT NULL,
	[is_cho_phep_vuot_tien_do] [bit] NOT NULL,
	[is_check_theo_pham_vi_chuyen_nganh_nhom_lop] [bit] NOT NULL,
	[tuy_chon_dang_ky3] [bit] NOT NULL,
	[phan_tram_hoc_trinh_min_ke_hoach] [decimal](18, 2) NOT NULL,
	[phan_tram_hoc_trinh_max_ke_hoach] [decimal](18, 2) NOT NULL,
	[check_so_hoc_trinh_min_ke_hoach] [bit] NOT NULL,
	[check_so_hoc_trinh_max_ke_hoach] [bit] NOT NULL,
	[so_phut_huy_neu_khong_luu] [int] NOT NULL,
	[is_chi_dang_ky_dung_tien_do] [bit] NOT NULL,
	[is_chi_hien_thi_lop_duoc_gan] [bit] NOT NULL,
 CONSTRAINT [PK_PLAN_QuyDinhSoTinChi_TC_ID_quy_dinh_dang_ky] PRIMARY KEY CLUSTERED 
(
	[ID_quy_dinh_dang_ky] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_DanhSach]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_DanhSach](
	[ID_dssv] [int] IDENTITY(1,1) NOT NULL,
	[ID_lop] [int] NOT NULL,
	[ID_sv] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Mat_khau] [nvarchar](300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Active] [bit] NULL,
	[Da_tot_nghiep] [bit] NULL,
	[Ngoai_ngan_sach] [bit] NULL,
	[Cu_tuyen] [bit] NULL,
	[Dia_chi] [bit] NULL,
	[Khoi_nganh] [int] NULL,
	[Nuoc_ngoai] [bit] NULL,
	[STT_sv] [int] NULL,
	[Lop_chat_luong_cao] [bit] NULL,
	[ID_xep_hang_hoc_luc] [int] NULL,
	[Trang_thai] [int] NULL,
	[Check_trang_thai_dang_ky_hoc] [int] NULL,
	[No_hoc_phi] [bit] NULL,
	[Doi_tuong2] [bit] NULL,
	[Khoi_nganh_KTXH] [bit] NULL,
	[ID_chuyen_nganh_hep] [int] NOT NULL,
	[ID_sv_old] [int] NOT NULL,
	[ID_dt_sv] [int] NULL,
	[ID_loai_lop] [int] NULL,
	[Mat_khau_phu_huynh] [nvarchar](300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsInitialPassword] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[IsDongBoTaiKhoan] [int] NULL,
	[LastChangePassword] [datetime2](7) NULL,
	[ConfirmCode] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LoiDongBo] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_STU_DanhSach] PRIMARY KEY CLUSTERED 
(
	[ID_dssv] ASC,
	[ID_lop] ASC,
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_DanhSachLopTinChi]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_DanhSachLopTinChi](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[ID_lop_tc] [int] NOT NULL,
	[ID_sv] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Hoc_lai] [int] NOT NULL,
	[Duyet] [int] NOT NULL,
	[Huy_dang_ky] [bit] NOT NULL,
	[Ly_do] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Rut_bot_hoc_phan] [bit] NULL,
	[Chuyen_nganh2] [bit] NULL,
	[Ngoai_ngan_sach] [bit] NULL,
	[Cu_tuyen] [bit] NULL,
	[Dia_chi] [bit] NULL,
	[Id_lop] [int] NULL,
	[Hoc_phi_theo_hoc_phan_thu_them] [int] NULL,
	[Tinh_chat] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Cai_thien] [int] NULL,
	[CLC] [bit] NULL,
	[Ngay_dang_ky] [datetime] NULL,
	[Ky_phu] [bit] NULL,
	[Lop_chat_luong_cao] [bit] NULL,
	[Ghi_chu_insert] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[is_MienHoc] [bit] NULL,
	[So_tin_chi_LT] [real] NULL,
	[So_tin_chi_TH] [real] NULL,
	[Tinh_chat_mon] [int] NULL,
	[Tinh_chat_dang_ky] [int] NULL,
	[Thong_tin_lich_hoc] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chot_duyet] [bit] NULL,
	[Ngoai_CTDT] [bit] NULL,
	[Hoc_vuot] [bit] NULL,
	[Ngay_duyet] [date] NULL,
	[ID_chuc_danh] [int] NOT NULL,
	[SoTietNghi] [int] NULL,
	[GhiChuDiemQuaTrinh] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nguon_dang_ky] [int] NOT NULL,
	[trang_thai_tai_chinh] [int] NOT NULL,
	[Locked_DuocThu] [bit] NULL,
	[Ngay_duyet_thu] [date] NULL,
	[Mien_giam_hp] [bit] NULL,
	[is_deleted] [bit] NULL,
	[created_time] [datetime] NULL,
	[created_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NULL,
	[last_modified_user_id] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Don_gia] [int] NULL,
	[Hoc_phi_theo_hoc_phan] [int] NULL,
	[Chot_hp] [bit] NULL,
	[So_tien_MG_neu_co] [real] NULL,
	[so_tien_da_nop] [int] NOT NULL,
	[so_tien_con_lai] [int] NOT NULL,
	[so_tien_phai_nop] [int] NOT NULL,
	[IdLoptcNhomThi] [int] NULL,
	[CongThucTinhDiemId] [int] NULL,
	[id_lop_tc_cus] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[id_hinh_thuc_dang_ky] [int] NULL,
	[id_loai_dang_ky] [int] NULL,
	[is_bo_sung_hoc_phan] [bit] NULL,
	[don_gia_sua_tay] [int] NOT NULL,
	[so_tien_xoa_no] [int] NOT NULL,
	[so_tien_tro_cap] [int] NOT NULL,
	[is_don_gia_sua_tay] [bit] NOT NULL,
 CONSTRAINT [PK_STU_DanhSachLopTinChi_1] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_HoSoSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_HoSoSinhVien](
	[ID_sv] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Ma_sv] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_sinh] [date] NULL,
	[ID_gioi_tinh] [int] NULL,
	[ID_dan_toc] [int] NULL,
	[ID_quoc_tich] [int] NULL,
	[Ton_giao] [int] NULL,
	[ID_thanh_phan_xuat_than] [int] NULL,
	[Ngay_vao_doan] [datetime] NULL,
	[Ngay_vao_dang] [datetime] NULL,
	[Que_quan] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_tinh_ns] [int] NULL,
	[Dia_chi_tt] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xa_phuong_tt] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_huyen_tt] [nvarchar](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_tinh_tt] [nvarchar](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_doi_tuong_TC] [int] NULL,
	[ID_doi_tuong_TS] [int] NULL,
	[Dien_thoai_NR] [nvarchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nhom_doi_tuong] [int] NULL,
	[Dia_chi_bao_tin] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_khu_vuc_TS] [int] NULL,
	[Doi_tuong_du_thi] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Diem1] [real] NULL,
	[Diem2] [real] NULL,
	[Diem3] [real] NULL,
	[Diem4] [real] NULL,
	[Tong_diem] [real] NULL,
	[SBD] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nganh_tuyen_sinh] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Khoi_thi] [nvarchar](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hoc_tap] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hanh_kiem] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_tot_nghiep] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_tot_nghiep] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Diem_thuong] [real] NULL,
	[Ly_do_thuong_diem] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Khen_thuong_ky_luat] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Qua_trinh_HT_LD] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten_cha] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_quoc_tich_cha] [int] NULL,
	[ID_dan_toc_cha] [int] NULL,
	[Ton_giao_cha] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_khau_TT_cha] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoat_dong_XH_CT_cha] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten_me] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_quoc_tich_me] [int] NULL,
	[ID_dan_toc_me] [int] NULL,
	[Ton_giao_me] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_khau_TT_me] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoat_dong_XH_CT_me] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten_vo_chong] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_quoc_tich_vo_chong] [int] NULL,
	[ID_dan_toc_vo_chong] [int] NULL,
	[Ton_giao_vo_chong] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_khau_TT_vo_chong] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoat_dong_XH_CT_vo_chong] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten_nghe_nghiep_anh_em] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dang_ky_hoc] [bit] NULL,
	[Hoten_Order] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chuyen_nganh_dang_ky] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Lop] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngoai_ngu] [nvarchar](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[UserID] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_nhap_hoc] [datetime] NULL,
	[UserName_tiep_nhan] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[UserID_tiep_nhan] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CMND] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_cap] [datetime] NULL,
	[Noi_cap] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dienthoai_canhan] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Email] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NoiO_hiennay] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Namsinh_cha] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Namsinh_me] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IDCard] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_nhap_hoc] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_tai_khoan] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_xep_hang_hoc_luc] [int] NULL,
	[Da_nhap_truong] [bit] NULL,
	[SV_ngoai_tinh] [bit] NULL,
	[Ma_ho_so] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NGANHTS] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CNGANHTT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TTNganh] [int] NULL,
	[TruongTHPT] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[BanTS] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DonViDKDT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[PhieuDKDL] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LOP10] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LOP11] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LOP12] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[He_nhap_hoc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_hieu_bang_TNPT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CNGANHTT_CD] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_he] [int] NULL,
	[ID_noi_kham_benh] [int] NULL,
	[Ten_ngan_hang] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ma_so_bao_hiem] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_he_TS] [int] NULL,
	[ID_noi_cap_CMND] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Noi_lam_viec] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chuc_vu_can_bo] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_tot_nghiep_dai_hoc] [int] NULL,
	[Loai_tot_nghiep_dai_hoc] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[He_dao_tao_dai_hoc] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Truong_dai_hoc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chuyen_nganh_dai_hoc] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Quyet_dinh_trung_tuyen] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Quyet_dinh_tiep_nhan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Thong_tin_khac] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dat_chung_chi_TA] [bit] NULL,
	[Doan_vien] [bit] NULL,
	[Dang_vien] [bit] NULL,
	[Trang_thai_hoc_vien] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_qd_thoi_hoc] [int] NULL,
	[So_dien_thoai_bo] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_dien_thoai_me] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_doi_tuong_mien_giam] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ma_lop] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_doi_tuong_mien_giam1] [int] NULL,
	[Noi_tru] [bit] NULL,
	[Chi_nhanh] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Email_Bo] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hoc_tu_tuc] [bit] NULL,
	[So_vao_truong_SDH] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Co_quan_cong_tac] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dia_chi_co_quan] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_co_so_dao_tao] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hinh_thuc_dao_tao] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ghi_chu_CanPhaiHocBoSung] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ghi_chu_DoiTuongUuTien] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ghi_chu_DoiTuongMienThiNgoaiNgu] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_co_so] [int] NULL,
	[ID_nganh_ts] [int] NULL,
	[Dot_nhap_hoc] [int] NULL,
	[Xac_nhan_lay_HDDT] [bit] NULL,
	[Ma_so_thue] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Mat_khau_nhap_hoc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Thon_tt] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_tinh_lh] [int] NULL,
	[ID_huyen_lh] [int] NULL,
	[ID_xa_lh] [int] NULL,
	[Thon_lh] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DieuChinhThongTinKhac] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nganh_chuyen] [int] NULL,
	[Duyet_chuyen_nganh] [int] NULL,
	[ID_cb_duyet] [int] NULL,
	[ID_nganh_trung_tuyen] [int] NULL,
	[ID_chuyen_nganh_TS] [int] NULL,
	[Thon_xom] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nghe_nghiep_cha] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nghe_nghiep_me] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_cap_CMND] [datetime] NULL,
	[Image_Url] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_to] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ModifyDate] [datetime] NULL,
	[So_nha] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Noi_kham_bao_hiem] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_huyen_ns] [int] NULL,
	[ID_xa_tt] [int] NULL,
	[ID_xa_ns] [int] NULL,
	[ImageAnhThe] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhCMND] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SDTBo] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SDTMe] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LinkFaceBock] [nvarchar](1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Lop_xet_tuyen] [nvarchar](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Diem_TC] [real] NULL,
	[isNhap_hoc_online] [bit] NULL,
	[MaVachThiTHPT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[He_dao_tao_cu] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_truong_tot_nghiep_cu] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nguon_du_lieu] [int] NULL,
	[Xac_nhan_nhap_hoc] [bit] NULL,
	[CreatedDate] [datetime] NOT NULL,
	[Anh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_sv_old] [int] NULL,
	[isNgoai_tru] [bit] NULL,
	[Ky_tuc_xa_noi_tru] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dia_chi_ngoai_tru] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhCMNDMatSau] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SDTVoChong] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Namsinh_VoChong] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CoMa_BHYT_Hethan] [bit] NULL,
	[CoMa_BHYT_Muangoai] [bit] NULL,
	[CoMa_BHYT_MuangoaiID] [int] NULL,
	[Khong_BHXH] [bit] NULL,
	[Noi_dang_ky_kham_benh] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dienthoai_canhan2] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_tinh_NoiO_hiennay] [int] NULL,
	[ID_huyen_NoiO_hiennay] [int] NULL,
	[ID_xa_NoiO_hiennay] [int] NULL,
	[IdTinhLop10] [int] NULL,
	[IdHuyenLop10] [int] NULL,
	[IdTinhLop11] [int] NULL,
	[IdHuyenLop11] [int] NULL,
	[IdTinhLop12] [int] NULL,
	[IdHuyenLop12] [int] NULL,
	[TruongLop10] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TruongLop11] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TruongLop12] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_the_thu_vien] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_hop_dong] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NguoiBaoTin] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SoDienThoaiNguoiBaoTin] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MoCoiCha] [bit] NULL,
	[MoCoiMe] [bit] NULL,
	[HocLucLop12] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[HanhKiemLop12] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[EmailTruong] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_nhom_dt] [int] NULL,
	[LoaiLuu] [int] NULL,
	[Ma_sv_doi_tac] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isOTaiGiaDinh] [bit] NULL,
	[TenChuHo] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SDTChuHo] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TuNgayChuHo] [date] NULL,
	[Nganh_tot_nghiep_thuoc_nganh] [int] NULL,
	[So_Dk_NVQS] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_Dk_NVQS] [datetime] NULL,
	[IdHoanCanhGiaDinh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_ten_giam_ho] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nghe_nghiep_giam_ho] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_sinh_giam_ho] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_dien_thoai_giam_ho] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Khuyet_tat] [int] NULL,
	[HoanCanhKhac] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Id_doi_tuong_tuyen_sinh] [int] NULL,
	[ID_he_khac] [int] NOT NULL,
	[ID_nganh_khac] [int] NOT NULL,
	[Id_doi_tuong_uu_tien] [int] NULL,
	[ID_ChuyenNganhXoa] [int] NULL,
	[Noi_CongTacCha] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Noi_CongTacMe] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nghe_nghiep_Vochong] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Noi_CongTac_Vochong] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Noi_NS_Ton_Giao] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhThe_Base64] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhCMND_Base64] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhCMNDMatSau_Base64] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayCapNhat] [datetime] NULL,
	[Ngay_QD_trung_tuyen] [datetime] NULL,
	[IdTruongDaiHocNganh1] [int] NULL,
	[TenNganh1] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NamNhapHocNganh1] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ho_chieu] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThuocDoiTuongGiaDinh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThuocDienGiaDinh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayRaTruong] [datetime] NULL,
	[SoThangHoc] [real] NULL,
	[SoTienDongHocPhi] [real] NULL,
	[NgayHieuLuc] [datetime] NULL,
	[LyDoXacNhanKhongViPhamKyLuat] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayHieuLucNVQS] [datetime] NULL,
	[TinhTrangHocTap] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ConThieuXacNhanNVQS_CTN] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LyDoXacNhan] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsDeleted] [bit] NULL,
	[HoDemKhac] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TenKhac] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Truong_dao_tao_bac_hoc_cao_dang] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Truong_dao_tao_bac_hoc_dai_hoc_van_bang_1] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhGKS] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_tai_khoan_1] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chi_nhanh_1] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_ngan_hang_1] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[So_tai_khoan_2] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Chi_nhanh_2] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ten_ngan_hang_2] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ImageAnhBang] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MoiQuanHe] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hoc_tap_CD] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hoc_tap_DH] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hanh_kiem_CD] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_hanh_kiem_DH] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_tot_nghiep_CD] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xep_loai_tot_nghiep_DH] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_tot_nghiep_CD] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Nam_tot_nghiep_DH] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[STTNhapHoc] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_dinh_huong] [int] NULL,
	[IdXaPhuongLop10] [int] NULL,
	[IdXaPhuongLop11] [int] NULL,
	[IdXaPhuongLop12] [int] NULL,
	[Id_khoi_nganh] [int] NULL,
	[IdXetTuyenHocBa] [int] NULL,
	[Email2] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CCTA] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemCCTA] [real] NULL,
	[MaCCTA] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayCapCCTA] [datetime] NULL,
	[MaPTXT] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FileCCTA] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FileCCHSG] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdGiaiThuongHSG] [int] NULL,
	[IdLoaiGiaiHSG] [int] NULL,
	[IdMonDoatGiai] [int] NULL,
	[NgayCapHSG] [datetime] NULL,
	[DiaChiNhapHoc] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[BanNhapHoc] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CoCCTA] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CoGiaiHSG] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThoiGianTiepNhap] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemPT3] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemPT2] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemXetTuyen] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TieuTriPhuNganh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FileGiayToCCQT] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_nhap_hoc_TT] [datetime] NULL,
	[Id_cbNhapHocTT] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsNhapHocTT] [int] NULL,
	[Ghi_chu] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[LopCTDT] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ChuongTrinh] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TrongHangNguDang] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThamGiaCTHocTaiHVTC] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ChuongTrinhHocDangKy] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[HinhThucHocDangKy] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NoiCongTac_Cha] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NoiCongTac_me] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Trang_thai_hoc] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsKhongDangKyHoc] [int] NULL,
	[NgayHetHanDangKy] [datetime] NULL,
	[Ma_don_vi_quan_he_ngan_sach] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ma_so_thue_co_quan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DiemChuan] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayNhanXetToanKhoa] [datetime] NULL,
	[IdCbNhanXet] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsXemCTT] [int] NULL,
	[Ghi_chu1] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NgayCapNhatQLSV] [datetime] NULL,
	[NoiDungCapNhatQLSV] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdDotTuyenSinh] [int] NULL,
	[Khoa_nhap_hoc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ma_sv_cu] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Id_lop_dang_ky] [int] NULL,
	[PassEmailTruong] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IsXacNhanEmail] [int] NULL,
	[CMNDBo] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[CMNDMe] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdTruongDaoTao] [int] NULL,
	[IdMaTheBHYT] [int] NULL,
	[Han_The_BHYT] [datetime] NULL,
	[FileKhuyetTat] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_svHoSoSinhVien] PRIMARY KEY CLUSTERED 
(
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_KhenThuongSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_KhenThuongSinhVien](
	[ID_khen_thuong] [int] NOT NULL,
	[ID_sv] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_svKhenThuongSinhVien] PRIMARY KEY CLUSTERED 
(
	[ID_khen_thuong] ASC,
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_KyLuatSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_KyLuatSinhVien](
	[ID_ky_luat] [int] NOT NULL,
	[ID_sv] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Xoa_ky_luat] [bit] NOT NULL,
	[Ngay_Xoa] [datetime] NULL,
	[Lydo_Xoa] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_xu_ly] [int] NULL,
 CONSTRAINT [PK_svKyLuatSinhVien] PRIMARY KEY CLUSTERED 
(
	[ID_ky_luat] ASC,
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_Lop]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_Lop](
	[ID_lop] [int] IDENTITY(1,1) NOT NULL,
	[Ma_lop] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Ten_lop] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_he] [int] NULL,
	[ID_khoa] [int] NULL,
	[ID_chuyen_nganh] [int] NULL,
	[Khoa_hoc] [int] NULL,
	[Nien_khoa] [nvarchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_dt] [int] NULL,
	[So_sv] [int] NULL,
	[Ra_truong] [bit] NULL,
	[Ca_hoc] [int] NULL,
	[ID_phong] [int] NULL,
	[Ho_ten_gv] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dien_thoai] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Email] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tinh_chat] [int] NULL,
	[Lop_chuyen_nganh] [int] NULL,
	[Lop_hanh_chinh] [int] NULL,
	[ThongTu_QuyChe] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ThoiGianDaoTao] [real] NULL,
	[ID_tinh] [int] NULL,
	[ID_co_so_dt] [int] NULL,
	[MaKhung] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_khoa_cu5] [int] NULL,
	[ID_cb] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Quyet_dinh] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[isLop_chat_luong_cao] [bit] NULL,
	[ID_cb2] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[lstIdCVHT] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[stu_nhomlop_id] [int] NULL,
	[ChuongTrinh] [int] NULL,
	[ID_khoi_nganh] [int] NULL,
	[Id_nganh] [int] NULL,
	[Id_dot_tuyen_sinh] [int] NULL,
 CONSTRAINT [PK_STU_Lop] PRIMARY KEY CLUSTERED 
(
	[ID_lop] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_TrangThaiHoc]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_TrangThaiHoc](
	[ID_tt] [int] NOT NULL,
	[Trang_thai] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_STU_TrangThaiHoc] PRIMARY KEY CLUSTERED 
(
	[ID_tt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[stu_trangthaihocky]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[stu_trangthaihocky](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[id_sv] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[hoc_ky] [int] NOT NULL,
	[id_he] [int] NOT NULL,
	[khoa_hoc] [int] NOT NULL,
	[id_lop_cu] [int] NOT NULL,
	[id_dt_lop_cu] [int] NOT NULL,
	[id_chuyen_nganh_cu] [int] NOT NULL,
	[id_nganh_cu] [int] NOT NULL,
	[id_lop_moi] [int] NOT NULL,
	[id_dt_lop_moi] [int] NOT NULL,
	[id_qd] [int] NOT NULL,
	[trang_thai] [int] NOT NULL,
	[is_locked] [bit] NOT NULL,
	[is_deleted] [bit] NOT NULL,
	[created_time] [datetime] NOT NULL,
	[created_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[last_modified_times] [datetime] NOT NULL,
	[last_modified_user_id] [nvarchar](36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SYS_NguoiDung]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SYS_NguoiDung](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[UserName] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[PassWord] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FullName] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[UserGroup] [int] NOT NULL,
	[Active] [int] NOT NULL,
	[ID_phong] [int] NOT NULL,
	[ID_khoa] [int] NOT NULL,
	[ID_Bomon] [int] NOT NULL,
	[May_tram] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[UserNameLDAP] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[adsPathLDAP] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Email] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Dien_thoai] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[MAC] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_DV] [int] NOT NULL,
 CONSTRAINT [PK_SYS_NguoiDung] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Index [IX_dmXLHT_Range]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_dmXLHT_Range] ON [dbo].[dmXepLoaiHocTap]
(
	[Tu_diem] ASC,
	[Den_diem] ASC
)
INCLUDE([Xep_loai]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_dmXLRL_Range]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_dmXLRL_Range] ON [dbo].[dmXeploaiRenLuyen]
(
	[Tu_diem] ASC,
	[Den_diem] ASC
)
INCLUDE([Xep_loai]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_MARK_TongHopDiem_MonHoc_TheoSinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_MARK_TongHopDiem_MonHoc_TheoSinhVien] ON [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien]
(
	[ID_SV] ASC,
	[ID_dt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_TongHopKy_SV]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_TongHopKy_SV] ON [dbo].[MARK_TongHopKy]
(
	[ID_sv] ASC,
	[Hoc_ky] ASC,
	[Nam_hoc] ASC
)
INCLUDE([TBCHT_Lan1]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [ID_mon_idx]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [ID_mon_idx] ON [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]
(
	[ID_dt] ASC
)
INCLUDE([ID_mon]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idx_PLAN_ChuongTrinhDaoTaoChiTiet_Id_dt]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_PLAN_ChuongTrinhDaoTaoChiTiet_Id_dt] ON [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]
(
	[ID_dt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IdxID_mon_Kien_thuc]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IdxID_mon_Kien_thuc] ON [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]
(
	[ID_mon] ASC,
	[Kien_thuc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_PLAN_CTDT_Mon]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_PLAN_CTDT_Mon] ON [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]
(
	[ID_mon] ASC,
	[ID_dt] ASC
)
INCLUDE([So_hoc_trinh],[He_so],[Kien_thuc]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idx_PLAN_ChuongTrinhDaoTaoRangBuoc_Id_dt_Id_mon]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_PLAN_ChuongTrinhDaoTaoRangBuoc_Id_dt_Id_mon] ON [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc]
(
	[ID_dt] ASC,
	[ID_mon] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [idx_Hoc_ky_Nam_hoc]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_Hoc_ky_Nam_hoc] ON [dbo].[PLAN_HocKyDangKy_TC]
(
	[Hoc_ky] ASC,
	[Nam_hoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_PLAN_HocKyDangKy_TC_Ky]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_PLAN_HocKyDangKy_TC_Ky] ON [dbo].[PLAN_HocKyDangKy_TC]
(
	[Ky_dang_ky] ASC
)
INCLUDE([Nam_hoc],[Hoc_ky]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idx_PLAN_LopTinChi_TC_mon_tc_nhomlop_ids]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_PLAN_LopTinChi_TC_mon_tc_nhomlop_ids] ON [dbo].[PLAN_LopTinChi_TC]
(
	[ID_mon_tc] ASC,
	[stu_nhomlop_ids] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_PLAN_LopTinChi_TC_Lop]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_PLAN_LopTinChi_TC_Lop] ON [dbo].[PLAN_LopTinChi_TC]
(
	[ID_lop_tc] ASC,
	[ID_mon_tc] ASC,
	[ID_lop_lt] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idx_PLAN_MonTinChi_TC_ky_dang_ky]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_PLAN_MonTinChi_TC_ky_dang_ky] ON [dbo].[PLAN_MonTinChi_TC]
(
	[Ky_dang_ky] ASC,
	[is_deleted] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IdxKy_dang_ky_ID_mon]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IdxKy_dang_ky_ID_mon] ON [dbo].[PLAN_MonTinChi_TC]
(
	[Ky_dang_ky] ASC,
	[ID_mon] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_PLAN_MonTinChi_TC_Mon]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_PLAN_MonTinChi_TC_Mon] ON [dbo].[PLAN_MonTinChi_TC]
(
	[ID_mon_tc] ASC,
	[Ky_dang_ky] ASC,
	[ID_mon] ASC
)
INCLUDE([He_so],[Ky_hieu_lop_tc]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [ID_sv_Idx]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [ID_sv_Idx] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [idx_STU_DanhSach_ID_lop_ID_sv]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_STU_DanhSach_ID_lop_ID_sv] ON [dbo].[STU_DanhSach]
(
	[ID_lop] ASC,
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Stu_DanhSach]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_Stu_DanhSach] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC,
	[ID_lop] ASC,
	[Trang_thai] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSach_Id_sv]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSach_Id_sv] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC
)
INCLUDE([ID_lop]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSach_IDSv]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSach_IDSv] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC,
	[ID_lop] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSach_SV]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSach_SV] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC,
	[ID_lop] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DS]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DS] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC,
	[Trang_thai] ASC
)
INCLUDE([ID_lop]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_StuDanhSach_IdSV]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_StuDanhSach_IdSV] ON [dbo].[STU_DanhSach]
(
	[ID_sv] ASC,
	[ID_lop] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [ID_sv_DuyetIdx]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [ID_sv_DuyetIdx] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_sv] ASC,
	[Duyet] ASC,
	[Huy_dang_ky] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [idx_STU_DanhSachLopTinChi_id_sv_id_lop_tc]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_STU_DanhSachLopTinChi_id_sv_id_lop_tc] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_sv] ASC,
	[ID_lop_tc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IdxDuyet_Huy_dang_ky]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IdxDuyet_Huy_dang_ky] ON [dbo].[STU_DanhSachLopTinChi]
(
	[Duyet] ASC,
	[Huy_dang_ky] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idxHuy_dang_ky_Rut_bot_hoc_phan]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idxHuy_dang_ky_Rut_bot_hoc_phan] ON [dbo].[STU_DanhSachLopTinChi]
(
	[Huy_dang_ky] ASC,
	[Rut_bot_hoc_phan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_dsltc]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_dsltc] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_lop_tc] ASC,
	[ID_sv] ASC
)
INCLUDE([is_deleted],[Hoc_lai],[Cai_thien],[Huy_dang_ky]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSachLopTinChi_IDsv]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSachLopTinChi_IDsv] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_sv] ASC
)
INCLUDE([ID_lop_tc],[is_deleted]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSachLopTinChi_IDsv_Filter]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSachLopTinChi_IDsv_Filter] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_sv] ASC,
	[Huy_dang_ky] ASC,
	[Duyet] ASC,
	[Chot_hp] ASC,
	[Locked_DuocThu] ASC
)
INCLUDE([ID_lop_tc],[Chuyen_nganh2],[Hoc_lai],[Ngoai_CTDT]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSachLopTinChi_LopTc]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSachLopTinChi_LopTc] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_lop_tc] ASC,
	[Huy_dang_ky] ASC,
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_DanhSachLopTinChi_SinhVien]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_DanhSachLopTinChi_SinhVien] ON [dbo].[STU_DanhSachLopTinChi]
(
	[ID_sv] ASC,
	[ID_lop_tc] ASC
)
INCLUDE([is_deleted],[Huy_dang_ky],[Duyet],[Hoc_lai],[Cai_thien]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_STU_HoSoSinhVien_ID_sv]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_HoSoSinhVien_ID_sv] ON [dbo].[STU_HoSoSinhVien]
(
	[ID_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [Ma_svidx]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [Ma_svidx] ON [dbo].[STU_HoSoSinhVien]
(
	[Ma_sv] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_KyLuatSV_KL]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_KyLuatSV_KL] ON [dbo].[STU_KyLuatSinhVien]
(
	[ID_ky_luat] ASC
)
INCLUDE([ID_sv]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [idx_STU_Lop_NhomLop]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [idx_STU_Lop_NhomLop] ON [dbo].[STU_Lop]
(
	[stu_nhomlop_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_STU_Lop_Filter]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_Lop_Filter] ON [dbo].[STU_Lop]
(
	[ID_lop] ASC,
	[ID_he] ASC,
	[Khoa_hoc] ASC,
	[ID_khoi_nganh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_STU_Lop_IDLop]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_Lop_IDLop] ON [dbo].[STU_Lop]
(
	[ID_lop] ASC
)
INCLUDE([Ten_lop]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_STU_Lop_Lop]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STU_Lop_Lop] ON [dbo].[STU_Lop]
(
	[ID_lop] ASC,
	[Lop_hanh_chinh] ASC
)
INCLUDE([ID_dt],[ID_chuyen_nganh],[ID_he],[Khoa_hoc]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_STULop_Filter]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_STULop_Filter] ON [dbo].[STU_Lop]
(
	[ID_khoa] ASC,
	[ID_khoi_nganh] ASC,
	[ID_he] ASC,
	[Khoa_hoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_stu_trangthaihocky_phamvi]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE NONCLUSTERED INDEX [IX_stu_trangthaihocky_phamvi] ON [dbo].[stu_trangthaihocky]
(
	[nam_hoc] ASC,
	[hoc_ky] ASC,
	[id_he] ASC,
	[khoa_hoc] ASC
)
INCLUDE([id_sv],[id_lop_cu],[id_lop_moi],[trang_thai],[is_locked],[id_qd]) 
WHERE ([is_deleted]=(0))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UX_stu_trangthaihocky]    Script Date: 10/6/2026 10:02:51 AM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_stu_trangthaihocky] ON [dbo].[stu_trangthaihocky]
(
	[id_sv] ASC,
	[nam_hoc] ASC,
	[hoc_ky] ASC
)
WHERE ([is_deleted]=(0))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF_vtvChuyenNganh_Ky_thuat]  DEFAULT ((1)) FOR [Ky_thuat]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF_vtvChuyenNganh_Khoi_su_pham]  DEFAULT ((0)) FOR [Khoi_su_pham]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF_vtvChuyenNganh_ID_chuyen_nganh_goc]  DEFAULT ((0)) FOR [ID_chuyen_nganh_goc]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF_dmChuyenNganh_ID_khoi_nganh]  DEFAULT ((0)) FOR [ID_khoi_nganh]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF__dmChuyenN__isSau__6B074CC7]  DEFAULT ((0)) FOR [isSauDaiHoc]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF__dmChuyenN__ID_Lo__12CB255E]  DEFAULT ((0)) FOR [ID_LoaiBangTN]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF__dmChuyenN__is_de__0D3D3491]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF__dmChuyenN__creat__0E3158CA]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  CONSTRAINT [DF__dmChuyenN__last___0F257D03]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[dmChuyenNganh] ADD  DEFAULT ((0)) FOR [IdTruong]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF_svHe_QuyChe25]  DEFAULT ((1)) FOR [Quy_che]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF__STU_He__He_ngoai__563A7BBF]  DEFAULT ((0)) FOR [He_ngoai_truong]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF__dmHe__NghienCuuS__426C1E2C]  DEFAULT ((0)) FOR [NghienCuuSinh]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF_dmHe_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF_dmHe_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF_dmHe_last_modified_times]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF__dmHe__is_xep_kh___0D5F9227]  DEFAULT ((0)) FOR [is_xep_kh_toan_khoa]
GO
ALTER TABLE [dbo].[dmHe] ADD  CONSTRAINT [DF_dmHe_LoaiHeSDH]  DEFAULT ((0)) FOR [LoaiHeSDH]
GO
ALTER TABLE [dbo].[dmHe] ADD  DEFAULT ((1)) FOR [IdTruong]
GO
ALTER TABLE [dbo].[dmKhoa] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[dmKhoa] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmKhoa] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[dmKhoa] ADD  DEFAULT ((1)) FOR [isActive]
GO
ALTER TABLE [dbo].[dmKhoa] ADD  DEFAULT ((0)) FOR [IdTruong]
GO
ALTER TABLE [dbo].[dmLoaiChungChiSinhVien] ADD  CONSTRAINT [DF__dmLoaiChu__Thoi___7CEDC57C]  DEFAULT ((0)) FOR [Thoi_han_chung_chi]
GO
ALTER TABLE [dbo].[dmLoaiChungChiSinhVien] ADD  DEFAULT ((0)) FOR [is_mien_sinh_vien_nuoc_ngoai]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_ID_bm]  DEFAULT ((0)) FOR [ID_bm]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_svMonHoc_ID_he]  DEFAULT ((0)) FOR [ID_he_dt]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_svMonHoc_ID_nhom_hocphan]  DEFAULT ((0)) FOR [ID_nhom_hp]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_HP_thuc_hanh]  DEFAULT ((0)) FOR [HP_thuc_hanh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_Chat_luong_cao]  DEFAULT ((0)) FOR [Chat_luong_cao]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_ID_khoa_nhap_diem]  DEFAULT ((0)) FOR [ID_khoa_nhap_diem_cu]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_KhoaQLHP]  DEFAULT ((0)) FOR [KhoaQLHP]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_Viet_tat]  DEFAULT ('') FOR [Viet_tat]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_TN_Hoa]  DEFAULT ((0)) FOR [TN_Hoa]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_Day_TV]  DEFAULT ((0)) FOR [Day_TV]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_IELTS]  DEFAULT ((0)) FOR [IELTS]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_EAP]  DEFAULT ((0)) FOR [EAP]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_Mon_TA]  DEFAULT ((0)) FOR [Mon_TA]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_isMonChung]  DEFAULT ((0)) FOR [isMonChung]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__So_ho__63714DF0]  DEFAULT ((0)) FOR [So_hoc_trinh_mh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Ly_th__64657229]  DEFAULT ((0)) FOR [Ly_thuyet_mh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Thuc___65599662]  DEFAULT ((0)) FOR [Thuc_hanh_mh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Bai_t__664DBA9B]  DEFAULT ((0)) FOR [Bai_tap_mh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_Mon_thuc_hanh_mh]  DEFAULT ((0)) FOR [Mon_thuc_hanh_mh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_He_so_diem]  DEFAULT ((1)) FOR [He_so_diem]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_MARK_MonHoc_He_so_mon]  DEFAULT ((1)) FOR [He_so_mon]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__ID_kh__3A719A62]  DEFAULT ((0)) FOR [ID_khoa_nhap_diem]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Tinh_c__0010B9FA]  DEFAULT ((0)) FOR [Tinh_chat_mon]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__So_hoc__04D56F17]  DEFAULT ((0)) FOR [So_hoc_trinh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__ID_hin__05C99350]  DEFAULT ((0)) FOR [ID_hinh_thuc_thi]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__ID_hin__5D8697CC]  DEFAULT ((0)) FOR [ID_hinh_thuc_thi_khac]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Ly_th__5CE7794E]  DEFAULT ((0)) FOR [Ly_thuyet]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Thuc___5DDB9D87]  DEFAULT ((0)) FOR [Thuc_hanh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__MARK_MonH__Mon_c__5ECFC1C0]  DEFAULT ((0)) FOR [Mon_chung_chi]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Bai_ta__31D5C3B0]  DEFAULT ((0)) FOR [Bai_tap]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Bai_ta__32C9E7E9]  DEFAULT ((0)) FOR [Bai_tap_lon]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Thao_l__7655D686]  DEFAULT ((0)) FOR [Thao_luan]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Tich_h__7749FABF]  DEFAULT ((0)) FOR [Tich_hop]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Kiem_t__783E1EF8]  DEFAULT ((0)) FOR [Kiem_tra]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Thuc_t__79324331]  DEFAULT ((0)) FOR [Thuc_tap]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Thi_ng__7A26676A]  DEFAULT ((0)) FOR [Thi_nghiem]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Tu_hoc__7B1A8BA3]  DEFAULT ((0)) FOR [Tu_hoc]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__ID_kho__654B4615]  DEFAULT ((0)) FOR [ID_khoa]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF__dmMonHoc__Huong___0F0E0C65]  DEFAULT ((0)) FOR [Huong_dan_hoc_tap]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [So_phut_thi]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [ID_hinh_thuc_hoc]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [ID_hinh_thuc_hoc_khac]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((1)) FOR [isActive]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ('') FOR [Ghi_chu]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [Mon_nhap_diem_chu]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [TinhChatHocPhiRieng]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [So_hoc_trinh_ly_thuyet]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [So_hoc_trinh_thuc_hanh]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_dmMonHoc_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  CONSTRAINT [DF_dmMonHoc_last_modified_times]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ('') FOR [ID_hinh_thuc_thi_pham_vi]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [SoTietMoiTinChi]
GO
ALTER TABLE [dbo].[dmMonHoc] ADD  DEFAULT ((0)) FOR [IdTruong]
GO
ALTER TABLE [dbo].[dmNganh] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[dmNganh] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmNganh] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[dmNganh] ADD  DEFAULT ((0)) FOR [IdTruong]
GO
ALTER TABLE [dbo].[dmXepLoaiHocTap] ADD  CONSTRAINT [DF__MARK_XepL__Thong__661B1276]  DEFAULT ('43') FOR [ThongTu_QuyChe]
GO
ALTER TABLE [dbo].[dmXepLoaiHocTap] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[dmXepLoaiHocTap] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[dmXepLoaiHocTap] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__So_va__66E023A9]  DEFAULT ('') FOR [So_vao_so]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__Hoi_d__67D447E2]  DEFAULT ('') FOR [Hoi_dong_thi]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__Tu_ng__68C86C1B]  DEFAULT (NULL) FOR [Tu_ngay]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__Den_n__69BC9054]  DEFAULT (NULL) FOR [Den_ngay]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF_MARK_ChungChiSinhVien_Dat]  DEFAULT ((0)) FOR [Dat]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__Creat__7B833F42]  DEFAULT (getdate()) FOR [CreateDate]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__GhiCh__4A2E06DC]  DEFAULT ('') FOR [GhiChuCC]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__isDa___5BE43971]  DEFAULT ((0)) FOR [isDa_cap_chung_chi]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  CONSTRAINT [DF__MARK_Chun__Locke__1D3E9230]  DEFAULT ((0)) FOR [Locked]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  DEFAULT ((0)) FOR [stt]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[MARK_ChungChiSinhVien] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_ID_mon]  DEFAULT ((0)) FOR [ID_mon]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_ID_dt]  DEFAULT ((0)) FOR [ID_dt]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_DiemSo_Lan1]  DEFAULT ((0)) FOR [DiemSo_Lan1]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_DiemSo_CaoNhat]  DEFAULT ((0)) FOR [DiemSo_CaoNhat]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_Mon_Tot_Nghiep]  DEFAULT ((0)) FOR [Mon_Tot_Nghiep]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_Mon_KhongTinh_TBCMH]  DEFAULT ((0)) FOR [Mon_KhongTinh_TBCMH]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_Nhom_mon_tu_chon]  DEFAULT ((0)) FOR [Nhom_mon_tu_chon]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_So_mon_chon]  DEFAULT ((0)) FOR [So_mon_tu_chon_DaHoc]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_So_mon_dang_ky]  DEFAULT ((0)) FOR [So_mon_dang_ky]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_Tu_chon]  DEFAULT ((0)) FOR [Tu_chon]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_SoLan_ThiHocLai]  DEFAULT ((0)) FOR [SoLan_ThiHocLai]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF_MARK_TongHopDiem_MonHoc_TheoSinhVien_ID_mon_tuong_duong]  DEFAULT ((0)) FOR [ID_mon_tuong_duong]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF__MARK_Tong__Nhom___65C1DE0F]  DEFAULT ((0)) FOR [Nhom_tu_chon_chung]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  CONSTRAINT [DF__MARK_Tong__Kien___66B60248]  DEFAULT ((0)) FOR [Kien_thuc]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  DEFAULT ((0)) FOR [Mon_dk_tn]
GO
ALTER TABLE [dbo].[MARK_TongHopDiem_MonHoc_TheoSinhVien] ADD  DEFAULT ((0)) FOR [Mon_chuan_dau_ra]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_Ky_phu]  DEFAULT ((0)) FOR [Ky_phu]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_ID_xep_loai]  DEFAULT ((0)) FOR [ID_xep_loai]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_TBCHT_KY1]  DEFAULT ((0)) FOR [TBCHT_KY1]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_TBCHT_KY_Max]  DEFAULT ((0)) FOR [TBCHT_KY_Max]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_So_diem_thi_duoi_5]  DEFAULT ((0)) FOR [So_diem_thi_duoi_5]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_So_mon_tbc_duoi_5]  DEFAULT ((0)) FOR [So_mon_tbc_duoi_5]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  CONSTRAINT [DF_MARK_TongHopKy_So_diem_tp_duoi_5]  DEFAULT ((0)) FOR [So_diem_tp_duoi_5]
GO
ALTER TABLE [dbo].[MARK_TongHopKy] ADD  DEFAULT ((0)) FOR [Tong_diem_ht10]
GO
ALTER TABLE [dbo].[MARK_TongHopToanKhoa] ADD  CONSTRAINT [DF_MARK_TongHopToanKhoa_ID_dt]  DEFAULT ((0)) FOR [ID_dt]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_ID_he]  DEFAULT ((0)) FOR [ID_he]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF__PLAN_Chuo__ID_kh__6D322459]  DEFAULT ((0)) FOR [ID_khoa]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_Khoa_hoc]  DEFAULT ((0)) FOR [Khoa_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_ID_chuyen_nganh]  DEFAULT ((0)) FOR [ID_chuyen_nganh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_So_hoc_trinh]  DEFAULT ((0)) FOR [So_hoc_trinh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_So_ky_hoc]  DEFAULT ((0)) FOR [So_ky_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_So]  DEFAULT ((1)) FOR [So]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_MaKhung]  DEFAULT ('') FOR [MaKhung]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF__PLAN_Chuo__ID_kh__7D806054]  DEFAULT ((0)) FOR [ID_khoa_cu4]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF__PLAN_Chuo__isLoc__231E5B5C]  DEFAULT ((0)) FOR [isLock]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTao_last_modified_times]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTao] ADD  DEFAULT ((0)) FOR [id_dinh_huong]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ky_thu]  DEFAULT ((0)) FOR [Ky_thu]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_So_hoc_trinh]  DEFAULT ((0)) FOR [So_hoc_trinh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ly_thuyet]  DEFAULT ((0)) FOR [Ly_thuyet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Thuc_hanh]  DEFAULT ((0)) FOR [Thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Bai_tap]  DEFAULT ((0)) FOR [Bai_tap]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Bai_tap_lon]  DEFAULT ((0)) FOR [Bai_tap_lon]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Thuc_tap]  DEFAULT ((0)) FOR [Thuc_tap]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Tu_chon]  DEFAULT ((0)) FOR [Tu_chon]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_STT_mon]  DEFAULT ((0)) FOR [STT_mon]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_He_so]  DEFAULT ((1)) FOR [He_so]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Kien_thuc]  DEFAULT ((0)) FOR [Kien_thuc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Khong_tinh_TBCHT]  DEFAULT ((0)) FOR [Khong_tinh_TBCHT]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Nhom_tu_chon]  DEFAULT ((0)) FOR [Nhom_tu_chon]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Tu_hoc]  DEFAULT ((0)) FOR [Tu_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_So_hoc_trinh_tien_quyet]  DEFAULT ((0)) FOR [So_hoc_trinh_tien_quyet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ma_khoa_phu_trach]  DEFAULT ('') FOR [Ma_khoa_phu_trach]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_tot_nghiep]  DEFAULT ((0)) FOR [Mon_tot_nghiep]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_Main]  DEFAULT ((0)) FOR [Mon_Main]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Nhom_mon_sub]  DEFAULT ((0)) FOR [Nhom_mon_sub]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_chuan_dau_ra]  DEFAULT ((0)) FOR [Mon_chuan_dau_ra]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Thao___363EB4C6]  DEFAULT ((0)) FOR [Thao_luan]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Thi_n__354A908D]  DEFAULT ((0)) FOR [Thi_nghiem]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__HocPh__4B906E15]  DEFAULT ((0)) FOR [HocPhan_DaiCuong]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_HP_tuong_duong]  DEFAULT ((0)) FOR [HP_tuong_duong]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Dac_b__4C84924E]  DEFAULT ((0)) FOR [Dac_biet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_tot_nghiep_thuc_hanh]  DEFAULT ((0)) FOR [Mon_tot_nghiep_thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ma_ct]  DEFAULT ('') FOR [Ma_ct]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Elearning]  DEFAULT ((0)) FOR [Elearning]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_nganh]  DEFAULT ((0)) FOR [Mon_nganh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_toan_truong]  DEFAULT ((0)) FOR [Mon_toan_truong]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_thuc_hanh_1]  DEFAULT ((0)) FOR [Mon_thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_Private_1]  DEFAULT ((0)) FOR [Mon_Private]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ty_le_ly_thuyet_1]  DEFAULT ((0)) FOR [Ty_le_ly_thuyet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Ty_le_thuc_hanh_1]  DEFAULT ((0)) FOR [Ty_le_thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Nhom___0FDC4218]  DEFAULT ((0)) FOR [Nhom_tu_chon_nganh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Nhom___25CB8337]  DEFAULT ((0)) FOR [Nhom_tu_chon_chung]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__ID_hi__5F6EE03E]  DEFAULT ((0)) FOR [ID_hinh_thuc_thi_khac]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__ID_hi__60630477]  DEFAULT ((0)) FOR [ID_hinh_thuc_thi]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__So_ho__615728B0]  DEFAULT ((0)) FOR [So_hoc_trinh_thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__So_ho__624B4CE9]  DEFAULT ((0)) FOR [So_hoc_trinh_ly_thuyet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_khoa_luan]  DEFAULT ((0)) FOR [Mon_khoa_luan]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_ly_thuyet_thuc_hanh]  DEFAULT ((0)) FOR [Mon_ly_thuyet_thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ID_cong_thuc]  DEFAULT ((0)) FOR [ID_cong_thuc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ID_cong_thuc_cu]  DEFAULT ((0)) FOR [ID_cong_thuc_cu]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ID_phongs]  DEFAULT ('') FOR [ID_phongs]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_dk_tn]  DEFAULT ((0)) FOR [Mon_dk_tn]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Locked_mon_hoc]  DEFAULT ((0)) FOR [Locked_mon_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ModifyDate]  DEFAULT (getdate()) FOR [ModifyDate]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ModifyUserName]  DEFAULT ('') FOR [ModifyUserName]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_HPThay]  DEFAULT ('') FOR [HPThay]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_MaHPTT]  DEFAULT ('') FOR [MaHPTT]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__ID_mo__30339B4E]  DEFAULT (NULL) FOR [ID_mon1]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Tich___7C0EAFDC]  DEFAULT ((0)) FOR [Tich_hop]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Kiem___7D02D415]  DEFAULT ((0)) FOR [Kiem_tra]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Phan_tram_kiem_tra]  DEFAULT ((0)) FOR [Phan_tram_kiem_tra]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_Mon_chuyen_doi]  DEFAULT ((0)) FOR [Mon_chuyen_doi]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF__PLAN_Chuo__Huong__1002309E]  DEFAULT ((0)) FOR [Huong_dan_hoc_tap]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((0)) FOR [ID_hinh_thuc_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((0)) FOR [ID_hinh_thuc_hoc_khac]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((0)) FOR [So_phut_thi]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((0)) FOR [So_hoc_trinh_thuc_tap]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_last_modified_times]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh1]  DEFAULT ((0)) FOR [ChuongTrinh1]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh2]  DEFAULT ((0)) FOR [ChuongTrinh2]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh3]  DEFAULT ((0)) FOR [ChuongTrinh3]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh4]  DEFAULT ((0)) FOR [ChuongTrinh4]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh5]  DEFAULT ((0)) FOR [ChuongTrinh5]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_ChuongTrinh6]  DEFAULT ((0)) FOR [ChuongTrinh6]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_MaCTDTKhung]  DEFAULT ('') FOR [MaCTDTKhung]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoChiTiet_MaCTDTChiTiet]  DEFAULT ('') FOR [MaCTDTChiTiet]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((1)) FOR [ngon_ngu_id]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] ADD  DEFAULT ((0)) FOR [is_mien_hoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon] ADD  CONSTRAINT [DF__PLAN_Chuo__So_ti__0688AD5F]  DEFAULT ((0)) FOR [So_tin_chi_tu_chon]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon] ADD  CONSTRAINT [DF__PLAN_Chuo__BatBu__00190EF4]  DEFAULT ((1)) FOR [BatBuoc]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon] ADD  CONSTRAINT [DF__PLAN_Chuo__DoiTu__010D332D]  DEFAULT ((0)) FOR [DoiTuongSinhVien]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoNhomTuChon] ADD  CONSTRAINT [DF__PLAN_Chuo__TenNh__02015766]  DEFAULT ('') FOR [Ten_nhom]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc] ADD  DEFAULT ((1)) FOR [isActive]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoRangBuoc_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoRangBuoc_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoRangBuoc] ADD  CONSTRAINT [DF_PLAN_ChuongTrinhDaoTaoRangBuoc_last_modified_times]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Chon___31147D95]  DEFAULT ((0)) FOR [Chon_dang_ky]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF_PLAN_HocKyDangKy_TC_Ky_phu]  DEFAULT ((0)) FOR [Ky_phu]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Mo_ta__3DD816F2]  DEFAULT ('') FOR [Mo_ta_chi_tiet]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Tu_tu__5120C0E7]  DEFAULT ((0)) FOR [Tu_tuan]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Den_t__5214E520]  DEFAULT ((0)) FOR [Den_tuan]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Hoc_t__5AAA2B21]  DEFAULT ((0)) FOR [Hoc_tu_nguyen]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocKy__lock__1F545B29]  DEFAULT ((0)) FOR [lock]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__lock___20487F62]  DEFAULT ((0)) FOR [lock_ds_lop]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Khoa___213CA39B]  DEFAULT ((0)) FOR [Khoa_xep_TKB]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Ky_ch__2230C7D4]  DEFAULT ((0)) FOR [Ky_chinh]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Tu_na__2324EC0D]  DEFAULT ((0)) FOR [Tu_nam]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF__PLAN_HocK__Den_n__24191046]  DEFAULT ((0)) FOR [Den_nam]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  CONSTRAINT [DF_PLAN_HocKyDangKy_TC_LoaiTuyChinh]  DEFAULT ((0)) FOR [LoaiTuyChinh]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  DEFAULT ((0)) FOR [ID_phan_loai]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_HocKyDangKy_TC] ADD  DEFAULT ((1)) FOR [dmloaigiohoc_id]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChiIdLopLt]  DEFAULT ((0)) FOR [ID_lop_lt]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_ID_mon_tc]  DEFAULT ((0)) FOR [ID_mon_tc]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_STT_lop]  DEFAULT ((0)) FOR [STT_lop]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv_min]  DEFAULT ((0)) FOR [So_sv_min]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv_max]  DEFAULT ((0)) FOR [So_sv_max]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_Ca_hoc]  DEFAULT ((-1)) FOR [Ca_hoc]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_So_tiet_tuan]  DEFAULT ((0)) FOR [So_tiet_tuan]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_ID_phong]  DEFAULT ((0)) FOR [ID_phong]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_ID_cb]  DEFAULT (newid()) FOR [ID_cb]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChiHuyLop]  DEFAULT ((0)) FOR [Huy_lop]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_BT]  DEFAULT ((0)) FOR [BT]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv1]  DEFAULT ((0)) FOR [So_sv1]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv2]  DEFAULT ((0)) FOR [So_sv2]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv3]  DEFAULT ((0)) FOR [So_sv3]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv4]  DEFAULT ((0)) FOR [So_sv4]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_So_sv5]  DEFAULT ((0)) FOR [So_sv5]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Ten_lop_hp]  DEFAULT ('') FOR [Ten_lop_hp]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Nhom_chuyen_nganh]  DEFAULT ('') FOR [Nhom_chuyen_nganh]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Nhom_nganh]  DEFAULT ('') FOR [Nhom_nganh]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Tu_na__1D6C12B7]  DEFAULT ((0)) FOR [Tu_nam]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Den_n__1E6036F0]  DEFAULT ((0)) FOR [Den_nam]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Tu_tuan]  DEFAULT ((0)) FOR [Tu_tuan]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Den_tuan]  DEFAULT ((0)) FOR [Den_tuan]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Si_so]  DEFAULT ((0)) FOR [Si_so]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_is_MienHoc]  DEFAULT ((0)) FOR [is_MienHoc]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_He_so_ngoai_gio]  DEFAULT ((1)) FOR [He_so_ngoai_gio]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_Ghi_chu]  DEFAULT ('') FOR [Ghi_chu]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Tu_ng__01F9026C]  DEFAULT ((0)) FOR [Tu_nguyen]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__isThu__02ED26A5]  DEFAULT ((0)) FOR [isThuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__isHie__55E57604]  DEFAULT ((1)) FOR [isHien_thi_tren_cong]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_lo__69EC6EB1]  DEFAULT ((0)) FOR [ID_lop_con]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Ma_nh__6AE092EA]  DEFAULT ('') FOR [Ma_nhom]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Hoan___1B83CA45]  DEFAULT ((0)) FOR [Hoan_thanh]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_CB__1C77EE7E]  DEFAULT (newid()) FOR [ID_cb_DieuPhoiMon]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_ID_cb_duyet_cong_thuc_tinh_diem]  DEFAULT (newid()) FOR [ID_cb_duyet_cong_thuc_tinh_diem]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_IdCanBoNhapDiemThi]  DEFAULT ('') FOR [IdCanBoNhapDiemThi]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__HeSoD__624FA930]  DEFAULT ((0)) FOR [HeSoDuongXa]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_kh__37A60DA4]  DEFAULT ((0)) FOR [ID_kh_mon]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Lock___6CD8EFF2]  DEFAULT ((0)) FOR [Lock_lop_tc]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__Loai___7909BCAD]  DEFAULT ((0)) FOR [Loai_lop]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__isLop__0CB18DFE]  DEFAULT ((0)) FOR [isLop_chat_luong_cao]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__isHie__44E0D888]  DEFAULT ((1)) FOR [isHien_thi_tren_cong_sv]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_trang_thai_tai_chinh]  DEFAULT ((0)) FOR [trang_thai_tai_chinh]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF_PLAN_LopTinChi_TC_stu_nhomlop_ids]  DEFAULT ((0)) FOR [stu_nhomlop_ids]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__is_de__19830FE5]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__creat__1A77341E]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__last___1B6B5857]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__IdLop__291BEFDE]  DEFAULT ((0)) FOR [IdLopCu]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_cb__3AFB744E]  DEFAULT ('') FOR [ID_cb_cu]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_cb__36F5D940]  DEFAULT ('') FOR [ID_cb_new]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__ID_cb__38DE21B2]  DEFAULT ('') FOR [ID_cb2_new]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__id_lo__1E6A2298]  DEFAULT ((0)) FOR [id_loai_lop]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  CONSTRAINT [DF__PLAN_LopT__giai___049898C4]  DEFAULT (NULL) FOR [giai_doan]
GO
ALTER TABLE [dbo].[PLAN_LopTinChi_TC] ADD  DEFAULT ((-1)) FOR [gioi_tinh]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_TC_Ky_dang_ky]  DEFAULT ((0)) FOR [Ky_dang_ky]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_TC_ID_mon]  DEFAULT ((0)) FOR [ID_mon]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_TC_So_tin_chi]  DEFAULT ((0)) FOR [So_tin_chi]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_He_so_1]  DEFAULT ((1)) FOR [He_so]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_Ly_thuyet]  DEFAULT ((0)) FOR [Ly_thuyet]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_Thuc_hanh]  DEFAULT ((0)) FOR [Thuc_hanh]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_Bai_tap]  DEFAULT ((0)) FOR [Bai_tap]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_Bai_tap_lon]  DEFAULT ((0)) FOR [Bai_tap_lon]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_Locked]  DEFAULT ((0)) FOR [Locked]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_TC_Elearning]  DEFAULT ((0)) FOR [Elearning]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF_PLAN_MonTinChi_TC_Ghi_chu]  DEFAULT ('') FOR [Ghi_chu]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF__PLAN_MonT__ID_co__7963BC6B]  DEFAULT ((0)) FOR [ID_co_so_dao_tao]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF__PLAN_MonT__So_ti__2E969EB9]  DEFAULT ((0)) FOR [So_tin_chi_lt]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  CONSTRAINT [DF__PLAN_MonT__So_ti__2F8AC2F2]  DEFAULT ((0)) FOR [So_tin_chi_th]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Thuc_tap]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Tu_chon]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Tu_hoc]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Thao_luan]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Thi_nghiem]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Tich_hop]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [Kiem_tra]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[PLAN_MonTinChi_TC] ADD  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__ID_he__2AA11841]  DEFAULT ((-1)) FOR [ID_he]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__ID_kh__38EF3798]  DEFAULT ((-1)) FOR [ID_khoa]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Khoa___2C8960B3]  DEFAULT ((-1)) FOR [Khoa_hoc]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__ID_kh__39E35BD1]  DEFAULT ((-1)) FOR [ID_khoa_cu7]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF_PLAN_QuyDinhSoTinChiCheckSoTinChiMin]  DEFAULT ((1)) FOR [Check_so_hoc_trinh_min_bt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF_PLAN_QuyDinhSoTinChiCheckSoTinChiMax]  DEFAULT ((1)) FOR [Check_so_hoc_trinh_max_bt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF_PLAN_QuyDinhSoTinChi_Check_so_hoc_trinh_min1]  DEFAULT ((1)) FOR [Check_so_hoc_trinh_min_yeu]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF_PLAN_QuyDinhSoTinChi_Check_so_hoc_trinh_max1]  DEFAULT ((1)) FOR [Check_so_hoc_trinh_max_yeu]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__ID_ch__3AD7800A]  DEFAULT ((-1)) FOR [ID_chuyen_nganh]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Check__33365E42]  DEFAULT ((0)) FOR [Check_tai_chinh]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__So_ti__342A827B]  DEFAULT ((0)) FOR [So_tien_no_toi_da]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Mo_ta__351EA6B4]  DEFAULT ('') FOR [Mo_ta]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Cho_p__3612CAED]  DEFAULT ((0)) FOR [Cho_phep_can_bo_dang_ky]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Tuy_c__02E9C350]  DEFAULT ((0)) FOR [Tuy_chon_dang_ky1]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Tuy_c__03DDE789]  DEFAULT ((0)) FOR [Tuy_chon_dang_ky2]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Phan___04D20BC2]  DEFAULT ((0.00)) FOR [Phan_tram_hoc_trinh_min_ctdt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Phan___05C62FFB]  DEFAULT ((0.00)) FOR [Phan_tram_hoc_trinh_max_ctdt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Check__06BA5434]  DEFAULT ((0)) FOR [Check_so_hoc_trinh_min_ctdt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__Check__07AE786D]  DEFAULT ((0)) FOR [Check_so_hoc_trinh_max_ctdt]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__ID_lo__614A6F11]  DEFAULT ((1)) FOR [ID_loai_dang_ky]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__trang__3053C8A9]  DEFAULT ((0)) FOR [trang_thai]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__is_ch__4CF7846D]  DEFAULT ((0)) FOR [is_check_theo_pham_vi_nhom_lop]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__is_ch__4DEBA8A6]  DEFAULT ((0)) FOR [is_check_theo_pham_vi_lop_hanh_chinh]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__is_ch__4EDFCCDF]  DEFAULT ((0)) FOR [is_check_theo_pham_vi_khoi_nganh]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__tinh___6E832AC8]  DEFAULT ((0)) FOR [tinh_hoc_phi_theo_so_du]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__yeu_c__62EF7E1A]  DEFAULT ((1)) FOR [yeu_cau_chot_du_lieu]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__is_ch__39C2E392]  DEFAULT ((0)) FOR [is_cho_phep_vuot_tien_do]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__is_ch__158014C9]  DEFAULT ((0)) FOR [is_check_theo_pham_vi_chuyen_nganh_nhom_lop]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__tuy_c__7C482270]  DEFAULT ((0)) FOR [tuy_chon_dang_ky3]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__phan___7D3C46A9]  DEFAULT ((0)) FOR [phan_tram_hoc_trinh_min_ke_hoach]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__phan___7E306AE2]  DEFAULT ((0)) FOR [phan_tram_hoc_trinh_max_ke_hoach]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__check__7F248F1B]  DEFAULT ((0)) FOR [check_so_hoc_trinh_min_ke_hoach]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__check__0018B354]  DEFAULT ((0)) FOR [check_so_hoc_trinh_max_ke_hoach]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  CONSTRAINT [DF__PLAN_QuyD__so_ph__4FC555E7]  DEFAULT ((0)) FOR [so_phut_huy_neu_khong_luu]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  DEFAULT ((0)) FOR [is_chi_dang_ky_dung_tien_do]
GO
ALTER TABLE [dbo].[PLAN_QuyDinhSoTinChi_TC] ADD  DEFAULT ((0)) FOR [is_chi_hien_thi_lop_duoc_gan]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Active]  DEFAULT ((0)) FOR [Active]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Da_tot_nghiep]  DEFAULT ((0)) FOR [Da_tot_nghiep]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Ngoai_ngan_sach]  DEFAULT ((0)) FOR [Ngoai_ngan_sach]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Cu_tuyen]  DEFAULT ((0)) FOR [Cu_tuyen]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Dia_chi]  DEFAULT ((0)) FOR [Dia_chi]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Nuoc_ngoai]  DEFAULT ((0)) FOR [Nuoc_ngoai]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Lop_chat_luong_cao]  DEFAULT ((0)) FOR [Lop_chat_luong_cao]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_ID_xep_hang_hoc_luc]  DEFAULT ((0)) FOR [ID_xep_hang_hoc_luc]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_Trang_thai_1]  DEFAULT ((0)) FOR [Trang_thai]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF__STU_DanhS__ID_ch__29D1E99C]  DEFAULT ((0)) FOR [ID_chuyen_nganh_hep]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF__STU_DanhS__ID_sv__74EB1A53]  DEFAULT ((0)) FOR [ID_sv_old]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF__STU_DanhS__ID_dt__707E984D]  DEFAULT ((0)) FOR [ID_dt_sv]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  CONSTRAINT [DF_STU_DanhSach_IsInitialPassword]  DEFAULT ((1)) FOR [IsInitialPassword]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  DEFAULT (NULL) FOR [LastChangePassword]
GO
ALTER TABLE [dbo].[STU_DanhSach] ADD  DEFAULT (NULL) FOR [ConfirmCode]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_PLAN_DanhSachLopTinChi_Hoc_lai]  DEFAULT ((0)) FOR [Hoc_lai]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_PLAN_DanhSachLopTinChi_Duyet]  DEFAULT ((0)) FOR [Duyet]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Huy_dang_ky]  DEFAULT ((0)) FOR [Huy_dang_ky]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_PLAN_DanhSachLopTinChi_Rut_bot_hoc_phan]  DEFAULT ((0)) FOR [Rut_bot_hoc_phan]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_PLAN_DanhSac__Chuye__63BCCB97]  DEFAULT ((0)) FOR [Chuyen_nganh2]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Ngoai_ngan_sach]  DEFAULT ((0)) FOR [Ngoai_ngan_sach]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Cu_tuyen]  DEFAULT ((0)) FOR [Cu_tuyen]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Dia_chi]  DEFAULT ((0)) FOR [Dia_chi]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Id_lop]  DEFAULT ((0)) FOR [Id_lop]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Hoc_p__08C464DE]  DEFAULT ((0)) FOR [Hoc_phi_theo_hoc_phan_thu_them]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Cai_t__6471F5CF]  DEFAULT ((0)) FOR [Cai_thien]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_CLC]  DEFAULT ((0)) FOR [CLC]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Ngay_dang_ky]  DEFAULT (getdate()) FOR [Ngay_dang_ky]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Ky_ph__1432EA2E]  DEFAULT ((0)) FOR [Ky_phu]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Lop_chat_luong_cao]  DEFAULT ((0)) FOR [Lop_chat_luong_cao]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Ghi_chu_insert]  DEFAULT ('') FOR [Ghi_chu_insert]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_is_MienHoc]  DEFAULT ((0)) FOR [is_MienHoc]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__So_ti__4C5C0BCA]  DEFAULT ((0)) FOR [So_tin_chi_LT]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__So_ti__4D503003]  DEFAULT ((0)) FOR [So_tin_chi_TH]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Tinh___6CC8DB5C]  DEFAULT ((0)) FOR [Tinh_chat_mon]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Tinh___6DBCFF95]  DEFAULT ((0)) FOR [Tinh_chat_dang_ky]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Chot_duyet]  DEFAULT ((0)) FOR [Chot_duyet]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Ngoai_CTDT]  DEFAULT ((0)) FOR [Ngoai_CTDT]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Hoc_vuot]  DEFAULT ((0)) FOR [Hoc_vuot]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__ID_ch__7AF2051F]  DEFAULT ((0)) FOR [ID_chuc_danh]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__ID_ng__79605916]  DEFAULT ((1)) FOR [ID_nguon_dang_ky]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_trang_thai_tai_chinh]  DEFAULT ((0)) FOR [trang_thai_tai_chinh]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Locke__381BA87D]  DEFAULT ((0)) FOR [Locked_DuocThu]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Mien___0D8919FB]  DEFAULT ((0)) FOR [Mien_giam_hp]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Don_g__09B88917]  DEFAULT ((0)) FOR [Don_gia]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__Hoc_p__07D040A5]  DEFAULT ((0)) FOR [Hoc_phi_theo_hoc_phan]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_Chot_hp]  DEFAULT ((0)) FOR [Chot_hp]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__So_ti__390FCCB6]  DEFAULT ((0)) FOR [So_tien_MG_neu_co]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__so_ti__2C378854]  DEFAULT ((0)) FOR [so_tien_da_nop]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__so_ti__2D2BAC8D]  DEFAULT ((0)) FOR [so_tien_con_lai]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__so_ti__30081938]  DEFAULT ((0)) FOR [so_tien_phai_nop]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF__STU_DanhS__IdLop__4B910373]  DEFAULT ((0)) FOR [IdLoptcNhomThi]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  DEFAULT ((0)) FOR [is_bo_sung_hoc_phan]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DSLTC_don_gia_sua_tay]  DEFAULT ((0)) FOR [don_gia_sua_tay]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DSLTC_so_tien_xoa_no]  DEFAULT ((0)) FOR [so_tien_xoa_no]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DanhSachLopTinChi_so_tien_tro_cap]  DEFAULT ((0)) FOR [so_tien_tro_cap]
GO
ALTER TABLE [dbo].[STU_DanhSachLopTinChi] ADD  CONSTRAINT [DF_STU_DSLTC_is_don_gia_sua_tay]  DEFAULT ((0)) FOR [is_don_gia_sua_tay]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_ID_sv]  DEFAULT (newid()) FOR [ID_sv]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_Da_nhap_truong]  DEFAULT ((0)) FOR [Da_nhap_truong]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_CreatedDate]  DEFAULT (getdate()) FOR [CreatedDate]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__Dient__32892570]  DEFAULT ('') FOR [Dienthoai_canhan2]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_ID_tinh_NoiO_hiennay]  DEFAULT ((0)) FOR [ID_tinh_NoiO_hiennay]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_ID_huyen_NoiO_hiennay]  DEFAULT ((0)) FOR [ID_huyen_NoiO_hiennay]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF_STU_HoSoSinhVien_ID_xa_NoiO_hiennay]  DEFAULT ((0)) FOR [ID_xa_NoiO_hiennay]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdTin__374DDA8D]  DEFAULT ((0)) FOR [IdTinhLop10]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdHuy__3841FEC6]  DEFAULT ((0)) FOR [IdHuyenLop10]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdTin__393622FF]  DEFAULT ((0)) FOR [IdTinhLop11]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdHuy__3A2A4738]  DEFAULT ((0)) FOR [IdHuyenLop11]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdTin__3B1E6B71]  DEFAULT ((0)) FOR [IdTinhLop12]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdHuy__3C128FAA]  DEFAULT ((0)) FOR [IdHuyenLop12]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__Email__519887CC]  DEFAULT ('') FOR [EmailTruong]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__ID_nh__2D46E414]  DEFAULT ((0)) FOR [ID_nhom_dt]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__LoaiL__74ED7C58]  DEFAULT ((0)) FOR [LoaiLuu]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__ID_he__7BE62958]  DEFAULT ((0)) FOR [ID_he_khac]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__ID_ng__7CDA4D91]  DEFAULT ((0)) FOR [ID_nganh_khac]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IsDel__2B187B92]  DEFAULT ((0)) FOR [IsDeleted]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdXaP__2930FE77]  DEFAULT (NULL) FOR [IdXaPhuongLop10]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdXaP__2A2522B0]  DEFAULT (NULL) FOR [IdXaPhuongLop11]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  CONSTRAINT [DF__STU_HoSoS__IdXaP__2B1946E9]  DEFAULT (NULL) FOR [IdXaPhuongLop12]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  DEFAULT (NULL) FOR [Ma_don_vi_quan_he_ngan_sach]
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ADD  DEFAULT (NULL) FOR [Ma_so_thue_co_quan]
GO
ALTER TABLE [dbo].[STU_KyLuatSinhVien] ADD  CONSTRAINT [DF_svKyLuatSinhVien_Xoa_ky_luat]  DEFAULT ((0)) FOR [Xoa_ky_luat]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__Ma_lop__237FB2F3]  DEFAULT ('') FOR [Ma_lop]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_STU_Lop_ID_khoa_new_1]  DEFAULT ((0)) FOR [ID_khoa]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_svLop_ID_dt]  DEFAULT ((0)) FOR [ID_dt]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_svLop_So_sv]  DEFAULT ((0)) FOR [So_sv]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_svLop_Ra_truong]  DEFAULT ((0)) FOR [Ra_truong]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_svLop_Ca_hoc]  DEFAULT ((-1)) FOR [Ca_hoc]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_svLop_ID_phong]  DEFAULT ((0)) FOR [ID_phong]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_STU_Lop_Tin_chat]  DEFAULT ((0)) FOR [Tinh_chat]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_STU_Lop_Lop_chuyen_nganh]  DEFAULT ((1)) FOR [Lop_chuyen_nganh]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_STU_Lop_Lop_hanh_chinh]  DEFAULT ((1)) FOR [Lop_hanh_chinh]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__ThongTu__21976A81]  DEFAULT ('43') FOR [ThongTu_QuyChe]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__ThoiGia__228B8EBA]  DEFAULT ((0)) FOR [ThoiGianDaoTao]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__ID_tinh__2473D72C]  DEFAULT ((0)) FOR [ID_tinh]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__ID_co_s__2567FB65]  DEFAULT ((0)) FOR [ID_co_so_dt]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF__STU_Lop__ID_khoa__720EADA8]  DEFAULT ((0)) FOR [ID_khoa_cu5]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  CONSTRAINT [DF_STU_Lop_isLop_chat_luong_cao]  DEFAULT ((0)) FOR [isLop_chat_luong_cao]
GO
ALTER TABLE [dbo].[STU_Lop] ADD  DEFAULT ((0)) FOR [ID_khoi_nganh]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_he]  DEFAULT ((0)) FOR [id_he]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_khoa_hoc]  DEFAULT ((0)) FOR [khoa_hoc]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_lop_cu]  DEFAULT ((0)) FOR [id_lop_cu]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_dt_lop_cu]  DEFAULT ((0)) FOR [id_dt_lop_cu]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_cn_cu]  DEFAULT ((0)) FOR [id_chuyen_nganh_cu]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_nganh_cu]  DEFAULT ((0)) FOR [id_nganh_cu]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_lop_moi]  DEFAULT ((0)) FOR [id_lop_moi]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_dt_lop_moi]  DEFAULT ((0)) FOR [id_dt_lop_moi]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_id_qd]  DEFAULT ((0)) FOR [id_qd]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_trang_thai]  DEFAULT ((0)) FOR [trang_thai]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_is_locked]  DEFAULT ((0)) FOR [is_locked]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_is_deleted]  DEFAULT ((0)) FOR [is_deleted]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_created_time]  DEFAULT (getdate()) FOR [created_time]
GO
ALTER TABLE [dbo].[stu_trangthaihocky] ADD  CONSTRAINT [DF_stu_trangthaihocky_lmt]  DEFAULT (getdate()) FOR [last_modified_times]
GO
ALTER TABLE [dbo].[SYS_NguoiDung] ADD  CONSTRAINT [DF_Users_Active]  DEFAULT ((0)) FOR [Active]
GO
ALTER TABLE [dbo].[SYS_NguoiDung] ADD  CONSTRAINT [DF_USERS_May_tram]  DEFAULT ('') FOR [May_tram]
GO
ALTER TABLE [dbo].[SYS_NguoiDung] ADD  CONSTRAINT [DF_SYS_NguoiDung_ID_dv]  DEFAULT ((0)) FOR [ID_DV]
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet]  WITH CHECK ADD  CONSTRAINT [FK_PLAN_ChuongTrinhDaoTaoChiTiet_dmMonHoc] FOREIGN KEY([ID_mon])
REFERENCES [dbo].[dmMonHoc] ([ID_mon])
GO
ALTER TABLE [dbo].[PLAN_ChuongTrinhDaoTaoChiTiet] CHECK CONSTRAINT [FK_PLAN_ChuongTrinhDaoTaoChiTiet_dmMonHoc]
GO
ALTER TABLE [dbo].[STU_Lop]  WITH CHECK ADD  CONSTRAINT [FK_STU_Lop_dmHe] FOREIGN KEY([ID_he])
REFERENCES [dbo].[dmHe] ([ID_he])
GO
ALTER TABLE [dbo].[STU_Lop] CHECK CONSTRAINT [FK_STU_Lop_dmHe]
GO
ALTER TABLE [dbo].[STU_Lop]  WITH CHECK ADD  CONSTRAINT [FK_STU_Lop_dmKhoa] FOREIGN KEY([ID_khoa])
REFERENCES [dbo].[dmKhoa] ([ID_khoa])
GO
ALTER TABLE [dbo].[STU_Lop] CHECK CONSTRAINT [FK_STU_Lop_dmKhoa]
GO
/****** Object:  Trigger [dbo].[trg_STU_HoSoSinhVien_Check_Ma_sv]    Script Date: 10/6/2026 10:02:51 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   TRIGGER [dbo].[trg_STU_HoSoSinhVien_Check_Ma_sv]
   ON [dbo].[STU_HoSoSinhVien]
   AFTER UPDATE, INSERT
AS BEGIN
    SET NOCOUNT ON;
    DECLARE @ErrorMessage NVARCHAR(50)
   IF UPDATE (Ma_sv) 
   BEGIN
 
		IF EXISTS
		(
			SELECT a.ID_sv
			FROM [dbo].[STU_HoSoSinhVien] a 
			JOIN Inserted b ON a.Ma_sv = b.Ma_sv AND a.Ma_sv IS NOT NULL AND a.Ma_sv <> '' AND a.ID_sv <> b.ID_sv
		)
		BEGIN
			SET @ErrorMessage = N'Trigger Message: Mã sinh viên đã tồn tại!'
           
			--RAISERROR(@ErrorMessage, 16, 1);

			----Rollback and end the transaction inside the trigger   
			--ROLLBACK TRANSACTION;
		END
	END
END
GO
ALTER TABLE [dbo].[STU_HoSoSinhVien] ENABLE TRIGGER [trg_STU_HoSoSinhVien_Check_Ma_sv]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1: Tuy chỉnh cơ bản; 2: Tuy chỉnh chi tiết' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'PLAN_HocKyDangKy_TC', @level2type=N'COLUMN',@level2name=N'LoaiTuyChinh'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Thường bằng số tín chỉ' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'PLAN_LopTinChi_TC', @level2type=N'COLUMN',@level2name=N'So_tiet_tuan'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1.Ngành đúng  2.Ngành gần   3.Ngành khác' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'STU_HoSoSinhVien', @level2type=N'COLUMN',@level2name=N'Nganh_tot_nghiep_thuoc_nganh'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'0- lớp tín chỉ, 1 - lớp hành chính' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'STU_Lop', @level2type=N'COLUMN',@level2name=N'Tinh_chat'
GO
