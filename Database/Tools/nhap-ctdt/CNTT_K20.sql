-- Nhập chương trình CNTT (7480201) cho K20 từ docs/ctdt/CNTT_2026_dien_tham_khao_VN-v2.csv. KHÔNG phải migration; chạy tay, chạy lại không tạo trùng.
-- Số liệu là THAM KHẢO, chưa được trường xác nhận: học phần nhập ở trạng thái nháp (NHAP), duyệt trên giao diện thì mới mở lớp được.
SET NOCOUNT ON; SET XACT_ABORT ON;
IF COL_LENGTH('dbo.HocPhanTienQuyet', 'loai') IS NULL THROW 50000, N'Chưa chạy migration 0028.', 1;
BEGIN TRAN;
CREATE TABLE #m (ma NVARCHAR(20), ten NVARCHAR(200), tc INT, bm NVARCHAR(20), loai VARCHAR(8), ky INT, nhom NVARCHAR(100));
INSERT #m VALUES
(N'FFS702001',N'Pháp luật đại cương',2,N'A1',N'BAT_BUOC',1,NULL),
(N'FFS703007',N'Đại số tuyến tính',3,N'A1',N'BAT_BUOC',1,NULL),
(N'CSE702040',N'Nhập môn CNTT',2,N'B1',N'BAT_BUOC',1,NULL),
(N'FBE702001',N'Quản trị học',2,N'C1',N'BAT_BUOC',1,NULL),
(N'FFS703013',N'Vật lý 1',3,N'A1',N'BAT_BUOC',1,NULL),
(N'CSE703038',N'Cơ sở lập trình',3,N'B1',N'BAT_BUOC',2,NULL),
(N'FFS703008',N'Giải tích',3,N'A1',N'BAT_BUOC',2,NULL),
(N'FFS703002',N'Triết học Mác – Lênin',3,N'A1',N'BAT_BUOC',2,NULL),
(N'FEL703001',N'Ngoại ngữ 1 (Anh/Trung/Nhật/Hàn)',3,N'A1',N'BAT_BUOC',2,NULL),
(N'CSE703008',N'Cơ sở dữ liệu',3,N'B1',N'BAT_BUOC',3,NULL),
(N'EEE703044',N'Kỹ thuật số',3,N'B1',N'BAT_BUOC',3,NULL),
(N'CSE703024',N'Toán rời rạc',3,N'A1',N'BAT_BUOC',3,NULL),
(N'FFS703010',N'Lý thuyết xác suất thống kê',3,N'A1',N'BAT_BUOC',3,NULL),
(N'CSE702036',N'Mạng máy tính',2,N'B1',N'BAT_BUOC',4,NULL),
(N'CSE703006',N'Cấu trúc dữ liệu và thuật toán',3,N'B1',N'BAT_BUOC',4,NULL),
(N'CSE703029',N'Lập trình hướng đối tượng',3,N'B1',N'BAT_BUOC',4,NULL),
(N'FFS702003',N'Kinh tế chính trị Mác – Lênin',2,N'A1',N'BAT_BUOC',4,NULL),
(N'FEL703002',N'Ngoại ngữ 2',3,N'A1',N'BAT_BUOC',4,NULL),
(N'CSE703064',N'Phát triển ứng dụng web',3,N'B1',N'BAT_BUOC',5,NULL),
(N'CSE702017',N'Hệ điều hành',2,N'B1',N'BAT_BUOC',5,NULL),
(N'CSE703023',N'Kiến trúc máy tính',3,N'B1',N'BAT_BUOC',5,NULL),
(N'CSE702116',N'Khoa học dữ liệu và trí tuệ nhân tạo',2,N'A1',N'BAT_BUOC',5,NULL),
(N'FFS702004',N'Chủ nghĩa xã hội khoa học',2,N'A1',N'BAT_BUOC',5,NULL),
(N'CSE702011',N'Điện toán đám mây',2,N'B1',N'BAT_BUOC',6,NULL),
(N'CSE702027',N'Phát triển ứng dụng di động',2,N'D1',N'BAT_BUOC',6,NULL),
(N'CSE702025',N'Kỹ thuật phần mềm',2,N'B1',N'BAT_BUOC',6,NULL),
(N'CSE703004',N'An toàn và bảo mật thông tin',3,N'B1',N'BAT_BUOC',6,NULL),
(N'FEL703003',N'Ngoại ngữ 3',3,N'A1',N'BAT_BUOC',6,NULL),
(N'FEL703004',N'Viết và thuyết trình tiếng Anh',3,N'A1',N'BAT_BUOC',7,NULL),
(N'CSE703048',N'Phân tích và thiết kế phần mềm',3,N'D1',N'BAT_BUOC',7,NULL),
(N'CSE703066',N'Học máy ứng dụng',3,N'D2',N'BAT_BUOC',7,NULL),
(N'CSE703018',N'Hệ nhúng',3,N'D2',N'BAT_BUOC',7,NULL),
(N'CSE702131',N'Đồ án cơ sở CNTT',2,N'E1',N'BAT_BUOC',8,NULL),
(N'CSE702005',N'Bảo mật ứng dụng và hệ thống',2,N'D2',N'BAT_BUOC',8,NULL),
(N'CSE703016',N'Giao diện người máy',3,N'D2',N'BAT_BUOC',8,NULL),
(N'CSE702063',N'Ứng dụng phân tán',2,N'D2',N'BAT_BUOC',8,NULL),
(N'CSE703014',N'Đồ án chuyên ngành CNTT',3,N'E1',N'BAT_BUOC',9,NULL),
(N'CSE703010',N'Đánh giá và kiểm định phần mềm',3,N'D1',N'BAT_BUOC',9,NULL),
(N'CSE702049',N'Quản trị dự án CNTT',2,N'D2',N'BAT_BUOC',9,NULL),
(N'CSE704067',N'Thực tập tốt nghiệp',4,N'E1',N'BAT_BUOC',10,NULL),
(N'FFS702005',N'Lịch sử Đảng Cộng sản Việt Nam',2,N'A1',N'BAT_BUOC',10,NULL),
(N'CSE710068',N'Đồ án tốt nghiệp',10,N'E2',N'BAT_BUOC',11,NULL),
(N'FFS702006',N'Tư tưởng Hồ Chí Minh',2,N'A1',N'BAT_BUOC',12,NULL),
(N'CSE702031',N'Lập trình phân tích dữ liệu với Python',2,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE702022',N'Khai phá dữ liệu',2,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE702046',N'Phân tích nghiệp vụ kinh doanh',2,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE702060',N'Trực quan hóa dữ liệu',2,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE703054',N'Tích hợp và phân tích dữ liệu lớn',3,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE703032',N'Lập trình song song',3,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE703037',N'Mạng nơron và học sâu',3,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'CSE703065',N'Xử lý ngôn ngữ tự nhiên',3,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'EEE703068',N'Thị giác máy tính',3,N'B1',N'BAT_BUOC',NULL,NULL),
(N'CSE703015',N'Đồ họa máy tính và thực tế ảo',3,N'D2',N'TU_CHON',NULL,N'Chuyên ngành'),
(N'FTS702002',N'Kỹ năng quản lý dự án',2,N'C2',N'TU_CHON',NULL,N'Kiến thức bổ trợ'),
(N'FTS702004',N'Kỹ năng tư duy sáng tạo và phản biện',2,N'C2',N'TU_CHON',NULL,N'Kiến thức bổ trợ'),
(N'FTS702001',N'Kỹ năng khởi nghiệp và lãnh đạo',2,N'C2',N'TU_CHON',NULL,N'Kiến thức bổ trợ'),
(N'FTS702003',N'Kỹ năng đàm phán và thương lượng',2,N'C2',N'TU_CHON',NULL,N'Kiến thức bổ trợ');

IF NOT EXISTS (SELECT 1 FROM dbo.Khoa WHERE ma = N'CNTT') INSERT dbo.Khoa (ma, ten) VALUES (N'CNTT', N'Khoa Công nghệ thông tin');
IF NOT EXISTS (SELECT 1 FROM dbo.Nganh WHERE ma = N'7480201')
  INSERT dbo.Nganh (ma, ten, khoa_id) SELECT N'7480201', N'Công nghệ thông tin', id FROM dbo.Khoa WHERE ma = N'CNTT';
DECLARE @nganh INT = (SELECT id FROM dbo.Nganh WHERE ma = N'7480201');

-- Chưa biết tên đơn vị của các mã A1, B1, C1, C2, D1, D2, E1, E2: đặt tạm trong khoa "Chưa phân đơn vị", đổi bộ môn của học phần sau trên giao diện
IF NOT EXISTS (SELECT 1 FROM dbo.Khoa WHERE ma = N'CHUA_PHAN') INSERT dbo.Khoa (ma, ten) VALUES (N'CHUA_PHAN', N'Chưa phân đơn vị');
INSERT dbo.BoMon (khoa_id, ma, ten)
SELECT k.id, x.bm, CONCAT(CASE LEFT(x.bm, 1) WHEN 'A' THEN N'Đại cương' WHEN 'B' THEN N'Cơ sở ngành' WHEN 'C' THEN N'Nhóm tự chọn' WHEN 'D' THEN N'Chuyên ngành' ELSE N'Đồ án, thực tập' END, N' (', x.bm, N')') FROM (SELECT DISTINCT bm FROM #m) x CROSS JOIN dbo.Khoa k
WHERE k.ma = N'CHUA_PHAN' AND NOT EXISTS (SELECT 1 FROM dbo.BoMon b WHERE b.ma = x.bm);

-- Đổi tên tạm của lần nhập trước (nếu có). Đây là khối kiến thức, chưa phải bộ môn phụ trách.
UPDATE x SET ten = CONCAT(CASE LEFT(x.ma, 1) WHEN 'A' THEN N'Đại cương' WHEN 'B' THEN N'Cơ sở ngành' WHEN 'C' THEN N'Nhóm tự chọn' WHEN 'D' THEN N'Chuyên ngành' ELSE N'Đồ án, thực tập' END, N' (', x.ma, N')') FROM dbo.BoMon x WHERE x.ten LIKE N'Đơn vị % (chưa rõ tên)';
-- Tổng tín chỉ tốt nghiệp của ngành (người phụ trách xác nhận: 136); áp dụng cho mọi khóa của ngành
UPDATE dbo.Nganh SET tin_chi_toi_thieu = 136 WHERE id = @nganh;

-- Học phần đã có mã thì giữ nguyên, không ghi đè
INSERT dbo.HocPhan (ma, ten, bo_mon_id, so_tin_chi, trang_thai)
SELECT m.ma, m.ten, b.id, m.tc, 'NHAP' FROM #m m JOIN dbo.BoMon b ON b.ma = m.bm WHERE NOT EXISTS (SELECT 1 FROM dbo.HocPhan h WHERE h.ma = m.ma);

-- Cách A đã xác nhận: chọn 3 áp dụng cho nhóm tự chọn chuyên ngành; 5 môn D2 trong lộ trình vẫn bắt buộc.
INSERT dbo.NhomTuChon (nganh_id, khoa_hoc, ten, so_mon_toi_thieu, tin_chi_toi_thieu)
SELECT @nganh, 20, v.ten, v.so, 0 FROM (VALUES (N'Chuyên ngành', 3), (N'Kiến thức bổ trợ', 1)) v(ten, so)
WHERE NOT EXISTS (SELECT 1 FROM dbo.NhomTuChon n WHERE n.nganh_id = @nganh AND n.khoa_hoc = 20 AND n.ten = v.ten);

INSERT dbo.ChuongTrinhHocPhan (nganh_id, khoa_hoc, hoc_phan_id, loai, hoc_ky_goi_y, nhom_id)
SELECT @nganh, 20, h.id, m.loai, m.ky, n.id FROM #m m JOIN dbo.HocPhan h ON h.ma = m.ma
LEFT JOIN dbo.NhomTuChon n ON n.nganh_id = @nganh AND n.khoa_hoc = 20 AND n.ten = m.nhom
WHERE NOT EXISTS (SELECT 1 FROM dbo.ChuongTrinhHocPhan c WHERE c.nganh_id = @nganh AND c.khoa_hoc = 20 AND c.hoc_phan_id = h.id);

-- PRE: phải đạt; CO: chỉ cần đã học trước
INSERT dbo.HocPhanTienQuyet (hoc_phan_id, tien_quyet_id, loai)
SELECT a.id, b.id, v.loai FROM (VALUES (N'CSE703024',N'FFS703007',N'HOC_TRUOC'), (N'CSE703006',N'CSE703038',N'DAT'), (N'CSE703029',N'CSE703038',N'DAT'), (N'FFS702003',N'FFS703002',N'HOC_TRUOC'), (N'CSE703064',N'CSE702040',N'HOC_TRUOC'), (N'FFS702004',N'FFS702003',N'HOC_TRUOC'), (N'CSE702011',N'CSE702036',N'HOC_TRUOC'), (N'CSE702027',N'CSE703038',N'HOC_TRUOC'), (N'CSE702027',N'CSE703029',N'DAT'), (N'CSE702025',N'CSE703038',N'HOC_TRUOC'), (N'CSE703004',N'CSE703038',N'HOC_TRUOC'), (N'CSE703048',N'CSE703029',N'HOC_TRUOC'), (N'CSE703048',N'CSE702025',N'HOC_TRUOC'), (N'CSE703018',N'CSE703023',N'HOC_TRUOC'), (N'CSE703018',N'CSE703038',N'DAT'), (N'CSE702131',N'CSE703008',N'DAT'), (N'CSE702131',N'CSE703029',N'DAT'), (N'CSE702131',N'CSE702025',N'DAT'), (N'CSE702005',N'CSE702036',N'HOC_TRUOC'), (N'CSE702005',N'CSE703004',N'DAT'), (N'CSE703016',N'CSE702025',N'DAT'), (N'CSE702063',N'CSE703029',N'HOC_TRUOC'), (N'CSE703014',N'CSE702131',N'HOC_TRUOC'), (N'CSE703010',N'CSE703048',N'HOC_TRUOC'), (N'CSE702049',N'CSE703048',N'HOC_TRUOC'), (N'CSE704067',N'CSE702131',N'DAT'), (N'FFS702005',N'FFS702004',N'HOC_TRUOC'), (N'CSE710068',N'CSE704067',N'HOC_TRUOC'), (N'CSE710068',N'CSE702131',N'DAT'), (N'CSE710068',N'CSE703014',N'DAT'), (N'FFS702006',N'FFS702004',N'HOC_TRUOC'), (N'CSE702022',N'FFS703007',N'HOC_TRUOC'), (N'CSE702022',N'CSE703006',N'DAT'), (N'CSE702060',N'CSE702116',N'DAT'), (N'CSE703054',N'CSE703006',N'HOC_TRUOC'), (N'CSE703054',N'CSE703008',N'HOC_TRUOC'), (N'CSE703032',N'CSE703038',N'HOC_TRUOC'), (N'CSE703037',N'FFS703010',N'HOC_TRUOC'), (N'CSE703065',N'FFS703007',N'HOC_TRUOC'), (N'EEE703068',N'FFS703007',N'HOC_TRUOC'), (N'EEE703068',N'FFS703008',N'HOC_TRUOC'), (N'CSE703015',N'EEE703068',N'HOC_TRUOC')) v(hp, tq, loai)
JOIN dbo.HocPhan a ON a.ma = v.hp JOIN dbo.HocPhan b ON b.ma = v.tq
WHERE NOT EXISTS (SELECT 1 FROM dbo.HocPhanTienQuyet t WHERE t.hoc_phan_id = a.id AND t.tien_quyet_id = b.id);
-- Thị giác máy tính (khối B) là bắt buộc; sửa cả bản đã nhập trước đó
UPDATE c SET loai = 'BAT_BUOC', nhom_id = NULL FROM dbo.ChuongTrinhHocPhan c JOIN dbo.HocPhan h ON h.id = c.hoc_phan_id
WHERE c.nganh_id = @nganh AND c.khoa_hoc = 20 AND h.ten = N'Thị giác máy tính';
COMMIT;

SELECT loai, COUNT(*) AS so_hoc_phan FROM dbo.ChuongTrinhHocPhan WHERE nganh_id = @nganh AND khoa_hoc = 20 GROUP BY loai;
