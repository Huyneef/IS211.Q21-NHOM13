-- CREATE TRIGGERS FOR CN1
commit;
CREATE OR REPLACE TRIGGER CN1.trg_check_stock
BEFORE INSERT OR UPDATE ON CN1.CTHD
FOR EACH ROW
DECLARE
    v_solTonKho NUMBER;
BEGIN
    SELECT SOLUONG INTO v_solTonKho
    FROM CN1.KHO_QUANLY
    WHERE MASP = :NEW.MASP;

    IF :NEW.SOLUONG > v_solTonKho THEN
        RAISE_APPLICATION_ERROR(-20001, 'Số lượng sản phẩm vượt quá tồn kho tại chi nhánh.');
    END IF;
END;
/
--3. Chạy Trigger - Bán không được vượt tồn kho:
-- Cửa sổ CN1, thử bán lố 9999 cái:
    INSERT INTO CTHD(MACTHD, MAHD, MASP, SOLUONG, THANHTIEN) 
    VALUES ('CT999999', 'HD000001', 'SP000200', 9999, 50000000);
-- KẾT QUẢ: Văng lỗi ngay lập tức "ORA-20001: Số lượng sản phẩm vượt quá tồn kho...".
