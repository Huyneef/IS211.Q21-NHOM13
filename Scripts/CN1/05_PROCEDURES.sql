-- CREATE PROCEDURES FOR CN1

select * from hoadon;
select * from cthd;
-- 1. Xử lý trả hàng phân tán
CREATE OR REPLACE PROCEDURE CN1.XuLyTraHangPhanTan(
    P_MAHD IN VARCHAR2,
    P_MASP IN VARCHAR2,
    P_SOLUONG IN NUMBER,
    P_MACN IN VARCHAR2
) AS
    V_SOLUONG_CTHD NUMBER;
    V_SQL_CTHD VARCHAR2(4000);
BEGIN
    IF P_MACN = 'CN1' THEN
        SELECT SOLUONG INTO V_SOLUONG_CTHD
        FROM CN1.CTHD
        WHERE MAHD = P_MAHD AND MASP = P_MASP;
        
        IF V_SOLUONG_CTHD < P_SOLUONG THEN
            RAISE_APPLICATION_ERROR(-20001, 'SỐ LƯỢNG TRẢ LỚN HƠN SỐ LƯỢNG ĐÃ MUA');
        END IF;
        
        IF V_SOLUONG_CTHD = P_SOLUONG THEN
            DELETE FROM CN1.CTHD WHERE MAHD = P_MAHD AND MASP = P_MASP;
        ELSE
            UPDATE CN1.CTHD SET SOLUONG = SOLUONG - P_SOLUONG WHERE MAHD = P_MAHD AND MASP = P_MASP;
        END IF;
    ELSE
        -- Dynamically execute on the specified branch link
        v_sql_cthd := '
        DECLARE
            v_soluong_cthd NUMBER;
        BEGIN
            SELECT SOLUONG INTO v_soluong_cthd FROM ' || P_MACN || '.CTHD@DBLINK_' || P_MACN || ' WHERE MAHD = :1 AND MASP = :2;
            IF v_soluong_cthd < :3 THEN
                RAISE_APPLICATION_ERROR(-20001, ''Số lượng trả lớn hơn số lượng đã mua'');
            END IF;
            IF v_soluong_cthd = :3 THEN
                DELETE FROM ' || P_MACN || '.CTHD@DBLINK_' || P_MACN || ' WHERE MAHD = :1 AND MASP = :2;
            ELSE
                UPDATE ' || P_MACN || '.CTHD@DBLINK_' || P_MACN || ' SET SOLUONG = SOLUONG - :3 WHERE MAHD = :1 AND MASP = :2;
            END IF;
            COMMIT;
        END;';
        EXECUTE IMMEDIATE v_sql_cthd USING P_MAHD, P_MASP, P_SOLUONG;
    END IF;
    
    -- Add to local inventory
    UPDATE CN1.KHO_QUANLY
    SET SOLUONG = SOLUONG + p_soluong
    WHERE MASP = p_masp;
    
    IF SQL%ROWCOUNT = 0 THEN
        DECLARE
            v_soluong_min CN1.KHO_QUANLY.SOLUONG_MIN%TYPE;
            v_giavon CN1.KHO_QUANLY.GIAVON%TYPE;
            v_nhacungcap CN1.KHO_QUANLY.NHACUNGCAP%TYPE;
            v_sql VARCHAR2(1000);
        BEGIN
            v_sql := 'SELECT SOLUONG_MIN, GIAVON, NHACUNGCAP FROM KHO_QUANLY@DBLINK_' || P_MACN || ' WHERE MASP = :1';
            EXECUTE IMMEDIATE v_sql INTO v_soluong_min, v_giavon, v_nhacungcap USING p_masp;
            INSERT INTO CN1.KHO_QUANLY (MACN, MASP, SOLUONG, SOLUONG_MIN, GIAVON, NHACUNGCAP, NGAYCAPNHAT)
            VALUES ('CN1', p_masp, p_soluong, v_soluong_min, v_giavon, v_nhacungcap, SYSDATE);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO CN1.KHO_QUANLY (MACN, MASP, SOLUONG, NGAYCAPNHAT)
                VALUES ('N1', p_masp, p_soluong, SYSDATE);
        END;
    END IF;
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Không tìm thấy hóa đơn hoặc sản phẩm');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END XuLyTraHangPhanTan;
/
-- Cửa sổ CN1, kiểm tra tồn kho trước:
    select * from cthd WHERE MASP = 'SP000403';
    SELECT SOLUONG FROM KHO_QUANLY WHERE MASP = 'SP000403';
-- Trả 10 sản phẩm 'SP000200' của hóa đơn 'HD000010' đã mua ở CN1 tại quầy CN1:
    EXEC XuLyTraHangPhanTan ('HD003740', 'SP000403', 1, 'CN1');
-- Kiểm tra lại tồn kho:
    SELECT SOLUONG FROM KHO_QUANLY WHERE MASP = 'SP000403';
-- KẾT QUẢ: Tồn kho tại CN1 sẽ tăng lên 1, đồng thời CTHD bên CN2 đã tự động bị trừ đi 1.


-- 2. GetSanPhamTheoSoLuongMin (Non-repeatable read demo support)
CREATE OR REPLACE PROCEDURE CN1.GetSanPhamTheoSoLuongMin (
    p_SoLuongMin IN NUMBER
) IS
BEGIN
    FOR rec IN (
        SELECT k.MASP, k.GIAVON, k.SOLUONG_MIN
        FROM CN2.KHO_QUANLY@quankho2_linked k
        WHERE k.SOLUONG_MIN <= p_SoLuongMin
        ORDER BY k.SOLUONG_MIN ASC
        FETCH FIRST 5 ROWS ONLY
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'MASP: ' || rec.MASP || ', GIAVON: ' || rec.GIAVON || ', SOLUONG_MIN: ' || rec.SOLUONG_MIN
        );
    END LOOP;
END;
/

-- 3. UpdateGiaVonGiamPhanTram
CREATE OR REPLACE PROCEDURE UpdateGiaVonGiamPhanTram (
    p_SoLuongMin IN NUMBER,
    p_PhanTramGiam IN NUMBER
)
IS
BEGIN
    UPDATE KHO_QUANLY
    SET GIAVON = GIAVON * (1 - p_PhanTramGiam / 100)
    WHERE SOLUONG_MIN <= p_SoLuongMin;

    DBMS_OUTPUT.PUT_LINE(
        SQL%ROWCOUNT || ' dòng đã được cập nhật'
    );

    COMMIT;
END;
/
--CREATE OR REPLACE PROCEDURE CN1.UpdateGiaVonGiamPhanTram (
--    p_SoLuongMin IN NUMBER,
--    p_PhanTramGiam IN NUMBER
--) IS
--BEGIN
--    UPDATE CN1.KHO_QUANLY
--    SET GIAVON = GIAVON * (1 - p_PhanTramGiam / 100)
--    WHERE MASP IN (
--        SELECT MASP
--        FROM (
--            SELECT k.MASP
--            FROM CN2.KHO_QUANLY@quankho2_linked k
--            WHERE k.SOLUONG_MIN <= p_SoLuongMin
--            ORDER BY k.GIAVON DESC
--        )
--        WHERE ROWNUM <= 5
--    );
--    COMMIT;
--END;
/

-- 4. GetHoaDonTheoSanPhamHomNay (Phantom read demo support)
CREATE OR REPLACE PROCEDURE CN1.GetHoaDonTheoSanPhamHomNay ( p_MASP IN VARCHAR2 ) IS 
    v_STT NUMBER := 0; 
BEGIN 
    DBMS_OUTPUT.PUT_LINE('Danh sách hóa đơn có sản phẩm ' || p_MASP || ' trong ngày hôm nay:');
    FOR hd IN (    
        SELECT DISTINCT h.MAHD    
        FROM CN2.HOADON@DBLINK_CN2 h    
        JOIN CN2.CTHD@DBLINK_CN2 c ON h.MAHD = c.MAHD    
        WHERE TRUNC(h.NGAY) = TRUNC(SYSDATE)      
          AND c.MASP = p_MASP    
        ORDER BY h.MAHD
    ) LOOP    
        v_STT := v_STT + 1;    
        DBMS_OUTPUT.PUT_LINE(v_STT || '. ' || hd.MAHD);
    END LOOP; 
END; 
/

-- 5. AddHoaDonVaCTHD_NoSeq
CREATE OR REPLACE PROCEDURE CN1.AddHoaDonVaCTHD_NoSeq ( 
    p_MANV IN VARCHAR2, p_MABAN IN VARCHAR2, p_MAKH IN VARCHAR2, p_MACN IN VARCHAR2, p_MASP IN VARCHAR2, p_SOLUONG IN NUMBER 
) IS 
    v_MAHD VARCHAR2(20); 
    v_MACTHD VARCHAR2(20); 
    v_ThanhTien NUMBER(12,2); 
    v_MaxHD NUMBER; 
    v_MaxCTHD NUMBER; 
BEGIN 
    SELECT NVL(MAX(TO_NUMBER(SUBSTR(MAHD, 3))), 0) + 1 INTO v_MaxHD FROM CN1.HOADON; 
    v_MAHD := 'HD' || TO_CHAR(v_MaxHD, 'FM000000');
    
    SELECT NVL(MAX(TO_NUMBER(SUBSTR(MACTHD, 5))), 0) + 1 INTO v_MaxCTHD FROM CN1.CTHD;
    v_MACTHD := 'CTHD' || TO_CHAR(v_MaxCTHD, 'FM000000');
    
    INSERT INTO CN1.HOADON(MAHD, MANV, MABAN, MAKH, MACN, NGAY, TONGTIEN, GIO_BATDAU, GIO_KETTHUC, SOGIO) 
    VALUES (v_MAHD, p_MANV, p_MABAN, p_MAKH, p_MACN, SYSDATE, 0, NULL, NULL, NULL);
    
    SELECT NVL(DONGIA, 0) * p_SOLUONG INTO v_ThanhTien FROM CN1.SANPHAM WHERE MASP = p_MASP;
    
    INSERT INTO CN1.CTHD(MACTHD, MAHD, MASP, SOLUONG, THANHTIEN)
    VALUES (v_MACTHD, v_MAHD, p_MASP, p_SOLUONG, v_ThanhTien);
    
    UPDATE CN1.HOADON SET TONGTIEN = v_ThanhTien WHERE MAHD = v_MAHD;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Thêm hóa đơn ' || v_MAHD || ' thành công với tổng tiền: ' || v_ThanhTien); 
EXCEPTION 
    WHEN OTHERS THEN 
        ROLLBACK; 
        DBMS_OUTPUT.PUT_LINE('Lỗi khi thêm hóa đơn: ' || SQLERRM); 
END; 
/

-- 6. XemSanPhamTheoSoLuongVaNCC
CREATE OR REPLACE PROCEDURE CN1.XemSanPhamTheoSoLuongVaNCC ( p_SoLuongMax IN NUMBER, p_NhaCungCap IN VARCHAR2 ) IS 
BEGIN 
    DBMS_OUTPUT.PUT_LINE('Danh sách sản phẩm có số lượng <= ' || p_SoLuongMax || ' của nhà cung cấp "' || p_NhaCungCap || '":'); 
    DBMS_OUTPUT.PUT_LINE('MASP | SOLUONG | NHACUNGCAP | GIAVON');
    FOR rec IN (    
        SELECT MASP, SOLUONG, NHACUNGCAP, GIAVON    
        FROM CN2.KHO_QUANLY@giamdoc2_linked    
        WHERE SOLUONG <= p_SoLuongMax      
          AND NHACUNGCAP = p_NhaCungCap    
        ORDER BY SOLUONG ASC
    ) LOOP    
        DBMS_OUTPUT.PUT_LINE(rec.MASP || ' | ' || rec.SOLUONG || ' | ' || rec.NHACUNGCAP || ' | ' || rec.GIAVON);
    END LOOP; 
END; 
/

-- 7. UpdateGiaVonTheoHeSo
CREATE OR REPLACE PROCEDURE CN1.UpdateGiaVonTheoHeSo ( p_SoLuongMax IN NUMBER, p_NhaCungCap IN VARCHAR2, p_HeSo IN NUMBER ) IS 
BEGIN 
    UPDATE CN1.KHO_QUANLY 
    SET GIAVON = GIAVON * p_HeSo 
    WHERE SOLUONG <= p_SoLuongMax AND NHACUNGCAP = p_NhaCungCap;
    
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật giá vốn với hệ số ' || p_HeSo || ' cho các sản phẩm của nhà cung cấp "' || p_NhaCungCap || '" có số lượng <= ' || p_SoLuongMax); 
    COMMIT;
END; 
/
CREATE OR REPLACE PROCEDURE CN1.UpdateGiaVonTheoHeSocn2 ( p_SoLuongMax IN NUMBER, p_NhaCungCap IN VARCHAR2, p_HeSo IN NUMBER ) IS 
BEGIN 
    UPDATE CN2.KHO_QUANLY@DBLINK_CN2 
    SET GIAVON = GIAVON * p_HeSo 
    WHERE SOLUONG <= p_SoLuongMax AND NHACUNGCAP = p_NhaCungCap;
    
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật giá vốn với hệ số ' || p_HeSo || ' cho các sản phẩm của nhà cung cấp "' || p_NhaCungCap || '" có số lượng <= ' || p_SoLuongMax); 
    COMMIT;
END; 
/
CREATE OR REPLACE PROCEDURE CN1.UpdateGiaVonTheoHeSocn1 ( p_SoLuongMax IN NUMBER, p_NhaCungCap IN VARCHAR2, p_HeSo IN NUMBER ) IS 
BEGIN 
    UPDATE CN1.KHO_QUANLY
    SET GIAVON = GIAVON * p_HeSo 
    WHERE SOLUONG <= p_SoLuongMax AND NHACUNGCAP = p_NhaCungCap;
    
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật giá vốn với hệ số ' || p_HeSo || ' cho các sản phẩm của nhà cung cấp "' || p_NhaCungCap || '" có số lượng <= ' || p_SoLuongMax); 
    COMMIT;
END; 
/