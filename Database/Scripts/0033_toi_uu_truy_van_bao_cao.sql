IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.ThanhToan') AND name = N'IX_ThanhToan_PhieuId')
  CREATE NONCLUSTERED INDEX IX_ThanhToan_PhieuId ON dbo.ThanhToan (phieu_id) INCLUDE (so_tien);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DangKyHocPhan') AND name = N'IX_DangKyHocPhan_Lop_Active')
  CREATE NONCLUSTERED INDEX IX_DangKyHocPhan_Lop_Active ON dbo.DangKyHocPhan (lop_id, sinh_vien_id) WHERE huy_time IS NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LopHocPhan') AND name = N'IX_LopHocPhan_HocKy_TrangThaiDiem')
  CREATE NONCLUSTERED INDEX IX_LopHocPhan_HocKy_TrangThaiDiem
    ON dbo.LopHocPhan (hoc_ky, trang_thai_diem, id)
    INCLUDE (hoc_phan_id, giang_vien_id, is_deleted, trong_so_cc, trong_so_gk, trong_so_ck);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.PhieuHocPhi') AND name = N'IX_PhieuHocPhi_HocKy')
  CREATE NONCLUSTERED INDEX IX_PhieuHocPhi_HocKy
    ON dbo.PhieuHocPhi (hoc_ky, sinh_vien_id)
    INCLUDE (phai_dong, han_dong);
GO
