-- DANH SÁCH 10 CÂU TRUY VẤN 
-- LƯU Ý CHUNG:
-- 1. Các câu truy vấn này được thiết kế để chạy từ Máy ảo Chi nhánh 1 (CN1).
-- 2. Đảm bảo bạn đã tạo Database Link (DBLINK_CN2 và DBLINK_CN3).
-- 3. Một số câu yêu cầu quyền cụ thể, hãy đăng nhập bằng User tương ứng (ví dụ: QUANKHO_CN1, GIAMDOC_CN1, ...).

-- QLNS: 1,6
-- QUAN KHO: 2,3,5
-- KE TOAN: 4
-- GIAM DOC: 7,8
-- CSKH: 9, 10

show user;

--------------------------------------------------------------------------------
-- CÂU 1: "Quản lý nhân sự" hiển thị danh sách nhân viên lập hóa đơn nhiều nhất trong tháng 5 tại mỗi chi nhánh. Kết quả hiển thị: MACN, MANV, TENNV, SO_HD
-- Nơi thực thi: CN1
-- User/Role: QLNS_CN1 (hoặc CN1, GIAMDOC_CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
(SELECT NV.MACN, NV.MANV, NV.TENNV, COUNT(MAHD) AS SO_HD
FROM CN1.HOADON HD JOIN CN1.NHANVIEN NV ON NV.MANV = HD.MANV
WHERE NGAY BETWEEN TO_DATE('2025-05-01','YYYY-MM-DD') AND TO_DATE('2025-05-31','YYYY-MM-DD')
GROUP BY NV.MACN, NV.MANV, NV.TENNV
ORDER BY SO_HD DESC
FETCH FIRST 1 ROW WITH TIES)
UNION ALL
(SELECT NV.MACN, NV.MANV, NV.TENNV, COUNT(MAHD) AS SO_HD
FROM CN2.HOADON@DBLINK_CN2 HD JOIN CN2.NHANVIEN@DBLINK_CN2 NV ON NV.MANV = HD.MANV
WHERE NGAY BETWEEN TO_DATE('2025-05-01','YYYY-MM-DD') AND TO_DATE('2025-05-31','YYYY-MM-DD')
GROUP BY NV.MACN, NV.MANV, NV.TENNV
ORDER BY SO_HD DESC
FETCH FIRST 1 ROW WITH TIES)
UNION ALL
(SELECT NV.MACN, NV.MANV, NV.TENNV, COUNT(MAHD) AS SO_HD
FROM CN3.HOADON@DBLINK_CN3 HD JOIN CN3.NHANVIEN@DBLINK_CN3 NV ON NV.MANV = HD.MANV
WHERE NGAY BETWEEN TO_DATE('2025-05-01','YYYY-MM-DD') AND TO_DATE('2025-05-31','YYYY-MM-DD')
GROUP BY NV.MACN, NV.MANV, NV.TENNV
ORDER BY SO_HD DESC
FETCH FIRST 1 ROW WITH TIES);
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 2: "Quản kho" liệt kê những sản phẩm ngừng bán nhưng vẫn còn tồn kho ở cả 3 chi nhánh. Kết quả hiển thị: MASP, TENSP
-- Nơi thực thi: CN1
-- User/Role: QUANKHO_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
SELECT SP.MASP, SP.TENSP 
FROM CN1.KHO_QUANLY KQ_1 JOIN CN1.KHO_NVBH KB_1 ON KQ_1.MASP = KB_1.MASP 
JOIN CN1.SANPHAM SP ON KQ_1.MASP = SP.MASP
WHERE KB_1.TINHTRANG = 'Ngừng bán' AND KQ_1.SOLUONG > 0 AND SP.MASP IN (
    SELECT KQ_2.MASP FROM CN2.KHO_NVBH@DBLINK_CN2 KB_2
    JOIN CN2.KHO_QUANLY@DBLINK_CN2 KQ_2 ON KB_2.MASP = KQ_2.MASP
    WHERE KB_2.TINHTRANG = 'Ngừng bán' AND KQ_2.SOLUONG > 0
    INTERSECT
    SELECT KQ_3.MASP FROM CN3.KHO_NVBH@DBLINK_CN3 KB_3
    JOIN CN3.KHO_QUANLY@DBLINK_CN3 KQ_3 ON KB_3.MASP = KQ_3.MASP
    WHERE KB_3.TINHTRANG = 'Ngừng bán' AND KQ_3.SOLUONG > 0
);
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 3: "Quản kho" liệt kê danh sách sản phẩm cần nhập hàng ở ít nhất 2 chi nhánh trở lên. Kết quả hiển thị: MASP, TENSP, TINHTRANG, SO_CHI_NHANH
-- Nơi thực thi: CN1
-- User/Role: QUANKHO_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
SELECT MASP, TENSP, TINHTRANG, COUNT(DISTINCT MACN) AS SO_CHI_NHANH
FROM (
    SELECT SP.MASP, KQ.MACN, SP.TENSP, KB.TINHTRANG 
    FROM CN1.KHO_QUANLY KQ JOIN CN1.SANPHAM SP ON KQ.MASP = SP.MASP 
    JOIN CN1.KHO_NVBH KB ON KB.MASP = KQ.MASP
    WHERE SOLUONG < SOLUONG_MIN
    UNION ALL
    SELECT SP.MASP, KQ.MACN, SP.TENSP, KB.TINHTRANG 
    FROM CN2.KHO_QUANLY@DBLINK_CN2 KQ JOIN CN2.SANPHAM@DBLINK_CN2 SP ON KQ.MASP = SP.MASP 
    JOIN CN2.KHO_NVBH@DBLINK_CN2 KB ON KB.MASP = KQ.MASP
    WHERE SOLUONG < SOLUONG_MIN
    UNION ALL
    SELECT SP.MASP, KQ.MACN, SP.TENSP, KB.TINHTRANG 
    FROM CN3.KHO_QUANLY@DBLINK_CN3 KQ JOIN CN3.SANPHAM@DBLINK_CN3 SP ON KQ.MASP = SP.MASP 
    JOIN CN3.KHO_NVBH@DBLINK_CN3 KB ON KB.MASP = KQ.MASP
    WHERE SOLUONG < SOLUONG_MIN
)
GROUP BY MASP, TENSP, TINHTRANG
HAVING COUNT(DISTINCT MACN) >= 2
ORDER BY SO_CHI_NHANH DESC, MASP;
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 4: "Kế toán" tính tổng doanh thu theo từng chi nhánh trong 2 tháng gần nhất (5,6). Kết quả hiển thị: MACN, TONG_DOANHTHU
-- Nơi thực thi: CN1
-- User/Role: KETOAN_CN1 (hoặc CN1, GIAMDOC_CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
COMMIT;
SELECT MACN, SUM(TONG_DOANHTHU) AS TONG_DOANHTHU
FROM (
    SELECT MACN, SUM(TONGTIEN) AS TONG_DOANHTHU
    FROM CN1.HOADON
    WHERE NGAY BETWEEN TO_DATE('2025-05-01', 'YYYY-MM-DD') AND TO_DATE('2025-06-30', 'YYYY-MM-DD')
    GROUP BY MACN
    UNION ALL
    SELECT MACN, SUM(TONGTIEN) AS TONG_DOANHTHU
    FROM CN2.HOADON@DBLINK_CN2
    WHERE NGAY BETWEEN TO_DATE('2025-05-01', 'YYYY-MM-DD') AND TO_DATE('2025-06-30', 'YYYY-MM-DD')
    GROUP BY MACN
    UNION ALL
    SELECT MACN, SUM(TONGTIEN) AS TONG_DOANHTHU
    FROM CN3.HOADON@DBLINK_CN3
    WHERE NGAY BETWEEN TO_DATE('2025-05-01', 'YYYY-MM-DD') AND TO_DATE('2025-06-30', 'YYYY-MM-DD')
    GROUP BY MACN
) 
GROUP BY MACN
ORDER BY TONG_DOANHTHU DESC;
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 5: "Quản kho" tìm những sản phẩm ngừng bán ở chi nhánh 2 nhưng còn bán ở các chi nhánh còn lại.  Kết quả hiển thị: MASP, TENSP
-- Nơi thực thi: CN1
-- User/Role: QUANKHO_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
SELECT SP2.MASP, SP2.TENSP 
FROM CN2.KHO_NVBH@DBLINK_CN2 KN2
JOIN CN2.SANPHAM@DBLINK_CN2 SP2 ON KN2.MASP = SP2.MASP 
WHERE TINHTRANG = 'NGỪNG BÁN'
MINUS
(
    SELECT SP.MASP, TENSP FROM CN1.KHO_NVBH K JOIN CN1.SANPHAM SP ON K.MASP = SP.MASP WHERE TINHTRANG != 'Ngừng bán' 
    UNION 
    SELECT SP.MASP, TENSP FROM CN3.KHO_NVBH@DBLINK_CN3 K JOIN CN3.SANPHAM@DBLINK_CN3 SP ON K.MASP = SP.MASP WHERE TINHTRANG != 'Ngừng bán'
);
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 6: "Quản lý nhân sự" liệt kê những nhân viên có tổng doanh thu lập hóa đơn lớn hơn trung bình doanh thu trong tháng 5 tại chi nhánh của mình. Kết quả hiển thị: MANV, TENNV, DOANH_THU
-- Nơi thực thi: CN1
-- User/Role: QLNS_CN1 (hoặc CN1)
-- Lưu ý: Đây là câu truy vấn cục bộ, không dùng Database Link.
--------------------------------------------------------------------------------
SELECT MANV, TENNV, DOANH_THU
FROM (
  SELECT 
    NV.MANV, NV.TENNV, SUM(HD.TONGTIEN) AS DOANH_THU,
    AVG(SUM(HD.TONGTIEN)) OVER () AS TRUNG_BINH_DOANH_THU
  FROM CN1.NHANVIEN NV
  JOIN CN1.HOADON HD ON NV.MANV = HD.MANV
  WHERE HD.NGAY BETWEEN TO_DATE('2025-05-01', 'YYYY-MM-DD') AND TO_DATE('2025-05-31', 'YYYY-MM-DD')
  GROUP BY NV.MANV, NV.TENNV
) 
WHERE DOANH_THU > TRUNG_BINH_DOANH_THU
ORDER BY DOANH_THU DESC;
COMMIT;

--------------------------------------------------------------------------------
-- CÂU 7: "Quản lý chi nhánh" tìm top 5 sản phẩm bán chạy của chi nhánh 2 mà không trùng với top 5 của các chi nhánh khác. Kết quả hiển thị: MASP, TENSP, TONG_SOLUONG
-- Nơi thực thi: CN1
-- User/Role: GIAMDOC_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
WITH top_products AS (
    -- Top 5 from local
    SELECT MASP
    FROM (
        SELECT MASP,
               SUM(SOLUONG) AS SL,
               DENSE_RANK() OVER (ORDER BY SUM(SOLUONG) DESC) rnk
        FROM CTHD
        GROUP BY MASP
    )
    WHERE rnk <= 5
    UNION
    -- Top 5 from CN3
    SELECT MASP
    FROM (
        SELECT MASP,
               SUM(SOLUONG) AS SL,
               DENSE_RANK() OVER (ORDER BY SUM(SOLUONG) DESC) rnk
        FROM CN3.CTHD@DBLINK_CN3
        GROUP BY MASP
    )
    WHERE rnk <= 5
),

cn1_sales AS (
    SELECT C.MASP,
           SP.TENSP,
           SUM(C.SOLUONG) AS TONG_SOLUONG
    FROM CN2.CTHD@DBLINK_CN2 C
    JOIN CN2.SANPHAM@DBLINK_CN2 SP
         ON SP.MASP = C.MASP
    GROUP BY C.MASP, SP.TENSP
)

SELECT *
FROM (
    SELECT s.MASP,
           s.TENSP,
           s.TONG_SOLUONG
    FROM cn1_sales s
    LEFT JOIN top_products t
           ON t.MASP = s.MASP
    WHERE t.MASP IS NULL
    ORDER BY s.TONG_SOLUONG DESC
)
FETCH FIRST 5 ROWS WITH TIES;

COMMIT;

--------------------------------------------------------------------------------
-- CÂU 8: "Quản lý chi nhánh" tìm các hóa đơn có tổng tiền lớn nhất tại mỗi chi nhánh trong năm 2025, hiển thị thông tin khách hàng và nhân viên lập hóa đơn. Kết quả hiển thị: MACN, MAHD, TONGTIEN, MAKH, TENKH, MANV, TENNV
-- Nơi thực thi: CN1
-- User/Role: GIAMDOC_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2, DBLINK_CN3
--------------------------------------------------------------------------------
SELECT MACN, MAHD, TONGTIEN, MAKH, TENKH, MANV, TENNV
FROM (
    SELECT H.MACN,
           H.MAHD,
           H.TONGTIEN,
           KH.MAKH,
           KH.TENKH,
           NV.MANV,
           NV.TENNV,
           DENSE_RANK() OVER (ORDER BY H.TONGTIEN DESC) rnk
    FROM HOADON H
    JOIN KHACHHANG KH ON KH.MAKH = H.MAKH
    JOIN NHANVIEN NV ON NV.MANV = H.MANV
    WHERE H.NGAY >= DATE '2025-01-01'
      AND H.NGAY < DATE '2026-01-01'
)
WHERE rnk = 1

UNION ALL

SELECT MACN, MAHD, TONGTIEN, MAKH, TENKH, MANV, TENNV
FROM (
    SELECT /*+ DRIVING_SITE(H) */
           H.MACN,
           H.MAHD,
           H.TONGTIEN,
           KH.MAKH,
           KH.TENKH,
           NV.MANV,
           NV.TENNV,
           DENSE_RANK() OVER (ORDER BY H.TONGTIEN DESC) rnk
    FROM CN2.HOADON@DBLINK_CN2 H
    JOIN CN2.KHACHHANG@DBLINK_CN2 KH
         ON KH.MAKH = H.MAKH
    JOIN CN2.NHANVIEN@DBLINK_CN2 NV
         ON NV.MANV = H.MANV
    WHERE H.NGAY >= DATE '2025-01-01'
      AND H.NGAY < DATE '2026-01-01'
)
WHERE rnk = 1

UNION ALL

SELECT MACN, MAHD, TONGTIEN, MAKH, TENKH, MANV, TENNV
FROM (
    SELECT /*+ DRIVING_SITE(H) */
           H.MACN,
           H.MAHD,
           H.TONGTIEN,
           KH.MAKH,
           KH.TENKH,
           NV.MANV,
           NV.TENNV,
           DENSE_RANK() OVER (ORDER BY H.TONGTIEN DESC) rnk
    FROM CN3.HOADON@DBLINK_CN3 H
    JOIN CN3.KHACHHANG@DBLINK_CN3 KH
         ON KH.MAKH = H.MAKH
    JOIN CN3.NHANVIEN@DBLINK_CN3 NV
         ON NV.MANV = H.MANV
    WHERE H.NGAY >= DATE '2025-01-01'
      AND H.NGAY < DATE '2026-01-01'
)
WHERE rnk = 1;

COMMIT;

--------------------------------------------------------------------------------
-- CÂU 9: "Bộ phận chăm sóc KH" liệt kê những khách hàng tiềm năng chơi bida ít nhất 4 lần và mua ít nhất 1 sản phẩm trong mỗi lần chơi tại chi nhánh 1 và 2. Kết quả hiển thị: MAKH, TENKH
-- Nơi thực thi: CN1
-- User/Role: CSKH_CN1 (hoặc CN1)
-- Database Link: DBLINK_CN2
--------------------------------------------------------------------------------
SELECT MAKH, TENKH
FROM (
    SELECT HD.MAKH, KH.TENKH, HD.MAHD
    FROM CN1.HOADON HD
    JOIN CN1.CTHD C ON HD.MAHD = C.MAHD
    JOIN CN1.KHACHHANG KH ON KH.MAKH = HD.MAKH
    GROUP BY HD.MAKH, KH.TENKH, HD.MAHD
    HAVING SUM(C.SOLUONG) >= 1
)
GROUP BY MAKH, TENKH
HAVING COUNT(DISTINCT MAHD) >= 4
INTERSECT
SELECT MAKH, TENKH
FROM (
    SELECT HD.MAKH, KH.TENKH, HD.MAHD
    FROM CN2.HOADON@DBLINK_CN2 HD
    JOIN CN2.CTHD@DBLINK_CN2 C ON HD.MAHD = C.MAHD
    JOIN CN2.KHACHHANG@DBLINK_CN2 KH ON KH.MAKH = HD.MAKH
    GROUP BY HD.MAKH, KH.TENKH, HD.MAHD
    HAVING SUM(C.SOLUONG) >= 1
)
GROUP BY MAKH, TENKH
HAVING COUNT(DISTINCT MAHD) >= 4;
COMMIT;


--------------------------------------------------------------------------------
-- CÂU 10: Tìm những khách hàng sử dụng hết tất cả dịch vụ của chi nhánh 1 nhưng chi nhánh 2 thì chưa. Kết quả hiển thị: MAKH, TENKH
-- Nơi thực thi: CN1
-- User/Role: GIAMDOC (hoặc CN1)
-- Database Link: DBLINK_CN2
--------------------------------------------------------------------------------
SELECT H.MAKH, H.TENKH
FROM CN1.KHACHHANG H
JOIN CN1.HOADON HD ON H.MAKH = HD.MAKH
JOIN CN1.BANBIDA B ON HD.MABAN = B.MABAN
WHERE HD.MACN = 'CN02'
GROUP BY H.MAKH, H.TENKH
HAVING COUNT(DISTINCT B.MADV) =
       (SELECT COUNT(*) FROM CN1.DICHVU)
MINUS
SELECT H.MAKH, H.TENKH
FROM CN2.KHACHHANG@DBLINK_CN2 H
JOIN CN2.HOADON@DBLINK_CN2 HD
  ON H.MAKH = HD.MAKH
JOIN CN2.BANBIDA@DBLINK_CN2 B
  ON HD.MABAN = B.MABAN
WHERE HD.MACN = 'CN02'
GROUP BY H.MAKH, H.TENKH
HAVING COUNT(DISTINCT B.MADV) =
       (SELECT COUNT(*) FROM DICHVU);
       

COMMIT;