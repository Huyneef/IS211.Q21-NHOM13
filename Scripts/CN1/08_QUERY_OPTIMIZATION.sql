
-- 1.	Câu truy vấn chưa được tối ưu
SELECT DISTINCT nv.TENNV, nv.CHUCVU, h.MAHD, h.NGAY, dv.TENDV, kq.GIAVON
FROM NHANVIEN nv, HOADON h, BANBIDA b, DICHVU dv, CHINHANH cn, CTHD c, SANPHAM sp, KHO_QUANLY kq
WHERE nv.MANV = h.MANV
  	AND h.MABAN = b.MABAN
 	AND b.MADV = dv.MADV
  	AND h.MACN = cn.MACN
  	AND h.MAHD = c.MAHD
  	AND c.MASP = sp.MASP
 	AND sp.MASP = kq.MASP
  	AND cn.MACN = kq.MACN
  	AND cn.DIACHI = '245 Võ Văn Ngân, Thủ Đức, TP. Hồ Chí Minh'
  	AND h.TONGTIEN > 1500000
  	AND h.SOGIO > 10
  	AND dv.TENDV = 'Carom'    
 	AND kq.GIAVON > 100000;


-- 2.	EXPLAIN QUERY câu truy vấn đơn giản
SELECT /*+ GATHER_PLAN_STATISTICS */ DISTINCT nv.TENNV, nv.CHUCVU, h.MAHD, h.NGAY, dv.TENDV, kq.GIAVON
FROM CN1.NHANVIEN nv, CN1.HOADON h, CN1.BANBIDA b, CN1.DICHVU dv, CN1.CHINHANH cn, CN1.CTHD c, CN1.SANPHAM sp, CN1.KHO_QUANLY kq
WHERE nv.MANV = h.MANV
  AND h.MABAN = b.MABAN
  AND b.MADV = dv.MADV
  AND h.MACN = cn.MACN
  AND h.MAHD = c.MAHD
  AND c.MASP = sp.MASP
  AND sp.MASP = kq.MASP
  AND cn.MACN = kq.MACN
  AND cn.DIACHI = '245 Võ Văn Ngân, Thủ Đức, TP. Hồ Chí Minh'
  AND h.TONGTIEN > 1500000
  AND h.SOGIO > 10
  AND dv.TENDV = 'Carom'    
  AND kq.GIAVON > 100000;

-- Xem chi phí (Cost) của Execution Plan
SELECT * FROM TABLE(DBMS_XPLAN.display_cursor(format=>'ALLSTATS LAST'));


commit;
select * from dichvu;
select * from chinhanh;

--	Câu truy vấn đã tối ưu
SELECT DISTINCT 
    final.TENNV, final.CHUCVU, final.MAHD, final.NGAY, final.TENDV, final.GIAVON
FROM (
    SELECT 
        nv.TENNV, nv.CHUCVU, h.MAHD, h.NGAY, bd.TENDV,kq.GIAVON
    FROM (
        SELECT * 
        FROM HOADON 
        WHERE TONGTIEN > 1500000 
          AND SOGIO > 10
    ) h
    JOIN (
        SELECT * 
        FROM CHINHANH 
        WHERE DIACHI = '245 Võ Văn Ngân, Thủ Đức, TP. Hồ Chí Minh'
    ) cn ON h.MACN = cn.MACN
    JOIN NHANVIEN nv ON nv.MANV = h.MANV
JOIN (
        SELECT 
            b.MABAN, 
            dv.TENDV
        FROM BANBIDA b
        JOIN DICHVU dv ON b.MADV = dv.MADV
        WHERE dv.TENDV = 'Carom'
    ) bd ON h.MABAN = bd.MABAN
    JOIN (
        SELECT 
            c.MAHD, 
            sp.MASP
        FROM CTHD c
        JOIN SANPHAM sp ON c.MASP = sp.MASP
    ) cs ON h.MAHD = cs.MAHD
    JOIN (
        SELECT 
            MASP, 
            MACN, 
            GIAVON 
        FROM KHO_QUANLY 
        WHERE GIAVON > 100000
    ) kq ON cs.MASP = kq.MASP 
       AND cn.MACN = kq.MACN
) final;

SELECT * FROM TABLE(DBMS_XPLAN.display_cursor(format=>'ALLSTATS LAST'));

-- Viết lại câu query trong môi trường phân tán
SELECT DISTINCT 
    final.TENNV, final.CHUCVU, final.MAHD, final.NGAY, final.TENDV, final.GIAVON
FROM (
    SELECT 
        nv.TENNV, nv.CHUCVU, h.MAHD, h.NGAY, bd.TENDV, kq.GIAVON
    FROM (
        SELECT * 
        FROM CN1.HOADON 
        WHERE TONGTIEN > 1500000 
          AND SOGIO > 10
    ) h
    JOIN (
        SELECT * 
        FROM CN1.CHINHANH 
        WHERE DIACHI = '245 Võ Văn Ngân, Thủ Đức, TP. Hồ Chí Minh'
    ) cn ON h.MACN = cn.MACN
    JOIN CN1.NHANVIEN nv ON nv.MANV = h.MANV
    JOIN (
        SELECT 
            b.MABAN, dv.TENDV
        FROM CN1.BANBIDA b
        JOIN CN1.DICHVU dv ON b.MADV = dv.MADV
        WHERE dv.TENDV = 'Carom'
    ) bd ON h.MABAN = bd.MABAN
    JOIN (
        SELECT 
            c.MAHD, 
            sp.MASP
        FROM CN1.CTHD c
        JOIN CN1.SANPHAM sp ON c.MASP = sp.MASP
    ) cs ON h.MAHD = cs.MAHD
    JOIN (
        SELECT 
            MASP, 
            MACN, 
            GIAVON 
        FROM CN1.KHO_QUANLY 
        WHERE GIAVON > 100000
    ) kq ON cs.MASP = kq.MASP 
       AND cn.MACN = kq.MACN
) final;

-- explain
SELECT /*+ GATHER_PLAN_STATISTICS */ DISTINCT 
    final.TENNV, final.CHUCVU, final.MAHD, final.NGAY, final.TENDV, final.GIAVON
FROM (
    SELECT 
        nv.TENNV, nv.CHUCVU, h.MAHD, h.NGAY, bd.TENDV, kq.GIAVON
    FROM (
        SELECT * 
        FROM CN1.HOADON 
        WHERE TONGTIEN > 1500000 
          AND SOGIO > 10
    ) h
    JOIN (
        SELECT * 
        FROM CN1.CHINHANH 
        WHERE DIACHI = '245 Võ Văn Ngân, Thủ Đức, TP. Hồ Chí Minh'
    ) cn ON h.MACN = cn.MACN
    JOIN CN1.NHANVIEN nv ON nv.MANV = h.MANV
    JOIN (
        SELECT 
            b.MABAN, dv.TENDV
        FROM CN1.BANBIDA b
        JOIN CN1.DICHVU dv ON b.MADV = dv.MADV
        WHERE dv.TENDV = 'Carom'
    ) bd ON h.MABAN = bd.MABAN
    JOIN (
        SELECT 
            c.MAHD, 
            sp.MASP
        FROM CN1.CTHD c
        JOIN CN1.SANPHAM sp ON c.MASP = sp.MASP
    ) cs ON h.MAHD = cs.MAHD
    JOIN (
        SELECT 
            MASP, 
            MACN, 
            GIAVON 
        FROM CN1.KHO_QUANLY 
        WHERE GIAVON > 100000
    ) kq ON cs.MASP = kq.MASP 
       AND cn.MACN = kq.MACN
) final;

SELECT * FROM TABLE(DBMS_XPLAN.display_cursor(format=>'ALLSTATS LAST'));
