-- 3.1. B-Tree Index (Lọc hóa đơn theo Tổng tiền):
-- Bước 1: Chạy câu query khi chưa có Index Đầu tiên, bạn drop index nếu có (để chắc chắn làm lại từ đầu):

DROP INDEX IDX_CN1_HOADON_TONGTIEN; -- Bỏ qua nếu chưa tạo bao giờ
-- Chạy truy vấn đo chi phí:

SELECT /*+ GATHER_PLAN_STATISTICS */ MAHD, NGAY, TONGTIEN 
FROM CN1.HOADON 
WHERE TONGTIEN  = 2740000;
SELECT * FROM TABLE(DBMS_XPLAN.display_cursor(format=>'ALLSTATS LAST'));
-- Ghi chú báo cáo: Chụp ảnh màn hình EXPLAIN. Chỉ ra phần Operation ghi là TABLE ACCESS FULL (Quét toàn bộ bảng) và con số Cost rất cao.

-- Bước 2: Cài đặt B-Tree Index

CREATE INDEX IDX_CN1_HOADON_TONGTIEN ON CN1.HOADON(TONGTIEN);

-- Bước 3: Chạy lại câu query và so sánh
commit;

EXPLAIN PLAN FOR
SELECT MAHD, NGAY, TONGTIEN 
FROM CN1.HOADON 
WHERE TONGTIEN = 2740000;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- 3.2. Bitmap Index (Lọc Bàn Bida theo Tình trạng)
-- Bước 1: Chạy query chưa có Index
EXPLAIN PLAN FOR
SELECT MABAN, TINHTRANG 
FROM CN1.BANBIDA 
WHERE TINHTRANG = 'Trống';

-- Chạy lệnh này để xem kết quả (sẽ ra TABLE ACCESS FULL)
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Bước 2: Cài đặt Bitmap Index (Bảng BANBIDA có cột TINHTRANG chỉ loanh quanh vài trạng thái nên dùng Bitmap là tối ưu nhất).

DROP INDEX idx_banbida_tinhtrang;
CREATE BITMAP INDEX idx_banbida_tinhtrang ON CN1.BANBIDA(TINHTRANG);

-- Bước 3: Đánh giá tối ưu
EXPLAIN PLAN FOR
SELECT MABAN, TINHTRANG 
FROM CN1.BANBIDA 
WHERE TINHTRANG = 'Trống';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
