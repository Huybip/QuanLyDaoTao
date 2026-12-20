/****** Object:  Table [dbo].[STU_KhenThuong]    Script Date: 10/6/2026 10:28:46 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_KhenThuong](
	[ID_khen_thuong] [int] IDENTITY(1,1) NOT NULL,
	[So_QD] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_QD] [datetime] NULL,
	[Hoc_ky] [int] NOT NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_loai_kt] [int] NOT NULL,
	[Hinh_thuc] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ID_cap] [int] NOT NULL,
	[File_dinh_kem] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[SoTien] [real] NULL,
	[IdLop] [int] NULL,
 CONSTRAINT [PK_svKhenThuong] PRIMARY KEY CLUSTERED 
(
	[ID_khen_thuong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_KyLuat]    Script Date: 10/6/2026 10:28:46 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_KyLuat](
	[ID_ky_luat] [int] IDENTITY(1,1) NOT NULL,
	[So_qd] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_qd] [datetime] NULL,
	[Hoc_ky] [int] NOT NULL,
	[Nam_hoc] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ID_hanh_vi] [int] NOT NULL,
	[ID_xu_ly] [int] NOT NULL,
	[Noi_dung] [nvarchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[File_dinh_kem] [ntext] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Ngay_hetqd] [datetime] NULL,
	[Id_Cap_KL] [int] NULL,
	[IsKhongDangKyHoc] [int] NULL,
 CONSTRAINT [PK_svKyLuat] PRIMARY KEY CLUSTERED 
(
	[ID_ky_luat] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STU_XuLy]    Script Date: 10/6/2026 10:28:46 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STU_XuLy](
	[ID_xu_ly] [int] IDENTITY(1,1) NOT NULL,
	[ID_cap] [int] NOT NULL,
	[Ma_xl] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Xu_ly] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[So_thang] [int] NOT NULL,
	[Diem_phat] [real] NOT NULL,
	[Muc_xu_ly] [int] NOT NULL,
	[Thoi_hoc] [bit] NULL,
	[Ha_bang] [bit] NULL,
 CONSTRAINT [PK_svXuLy] PRIMARY KEY CLUSTERED 
(
	[ID_xu_ly] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_KyLuat_HKNam]    Script Date: 10/6/2026 10:28:46 AM ******/
CREATE NONCLUSTERED INDEX [IX_KyLuat_HKNam] ON [dbo].[STU_KyLuat]
(
	[Hoc_ky] ASC,
	[Nam_hoc] ASC
)
INCLUDE([ID_ky_luat],[Noi_dung]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[STU_KhenThuong] ADD  CONSTRAINT [DF_svKhenThuong_ID_cap]  DEFAULT ((0)) FOR [ID_cap]
GO
ALTER TABLE [dbo].[STU_KyLuat] ADD  CONSTRAINT [DF_svKyLuatNoiDung]  DEFAULT ('') FOR [Noi_dung]
GO
ALTER TABLE [dbo].[STU_XuLy] ADD  CONSTRAINT [DF_STU_XuLy_Xu_ly]  DEFAULT ('') FOR [Xu_ly]
GO
ALTER TABLE [dbo].[STU_XuLy] ADD  CONSTRAINT [DF_svXuLyDiemPhat]  DEFAULT ((0)) FOR [Diem_phat]
GO
ALTER TABLE [dbo].[STU_XuLy] ADD  CONSTRAINT [DF_svXuLy_Muc_xu_ly]  DEFAULT ((0)) FOR [Muc_xu_ly]
GO
ALTER TABLE [dbo].[STU_XuLy] ADD  DEFAULT ((0)) FOR [Thoi_hoc]
GO
ALTER TABLE [dbo].[STU_XuLy] ADD  DEFAULT ((0)) FOR [Ha_bang]
GO
