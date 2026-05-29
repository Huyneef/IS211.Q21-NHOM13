-- Khối 1: Tự tính toán dữ liệu nội bộ ngay tại Server CN2 hiện tại
SELECT 
    hd.MAHD AS MA_HOA_DON,
    hd.MACN AS MA_CHI_NHANH,
    hd.MANV AS MA_NHAN_VIEN_LAP,
    hd.MAKH AS MA_KHACH_HANG,
    COUNT(DISTINCT ct.MASP) AS SO_CHUNG_LOAI_SAN_PHAM,
    SUM(ct.SOLUONG * sp.DONGIA) AS TONG_TIEN_HOA_DON
FROM 
    HOADON hd
JOIN 
    CTHD ct ON hd.MAHD = ct.MAHD
JOIN 
    SANPHAM sp ON ct.MASP = sp.MASP
GROUP BY 
    hd.MAHD, hd.MACN, hd.MANV, hd.MAKH

UNION ALL

-- Khối 2: Đẩy lệnh sang Server CN3 thông qua DB Link để bên đó tự tính, rồi gửi kết quả về
SELECT 
    hd.MAHD AS MA_HOA_DON,
    hd.MACN AS MA_CHI_NHANH,
    hd.MANV AS MA_NHAN_VIEN_LAP,
    hd.MAKH AS MA_KHACH_HANG,
    COUNT(DISTINCT ct.MASP) AS SO_CHUNG_LOAI_SAN_PHAM,
    SUM(ct.SOLUONG * sp.DONGIA) AS TONG_TIEN_HOA_DON
FROM 
    CN2.HOADON@DBLINK_CN2 hd
JOIN 
    CN2.CTHD@DBLINK_CN2 ct ON hd.MAHD = ct.MAHD
JOIN CN2.SANPHAM@DBLINK_CN2 sp on sp.MASP = ct.MASP
GROUP BY 
    hd.MAHD, hd.MACN, hd.MANV, hd.MAKH

-- Sắp xếp lại toàn bộ kết quả sau khi gộp từ cả 2 nơi
ORDER BY 
    TONG_TIEN_HOA_DON DESC;