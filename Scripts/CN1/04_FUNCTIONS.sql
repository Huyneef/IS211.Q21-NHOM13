
-- CREATE FUNCTIONS FOR CN1

CREATE OR REPLACE FUNCTION total_revenue_customer (
    p_makh       VARCHAR2,
    p_start_date DATE DEFAULT NULL,
    p_end_date   DATE DEFAULT NULL
) RETURN NUMBER IS
    v_total_revenue NUMBER := 0;
    v_exists NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM (
        SELECT MAKH FROM HOADON WHERE MAKH = p_makh
        UNION ALL
        SELECT MAKH FROM CN2.HOADON@DBLINK_CN2 WHERE MAKH = p_makh
        UNION ALL
        SELECT MAKH FROM CN3.HOADON@DBLINK_CN3 WHERE MAKH = p_makh);
  IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20020, 'Mã khách hàng không tồn tại trong hệ thống.');
    END IF;
    
    IF p_start_date IS NOT NULL AND p_end_date IS NOT NULL THEN
        IF p_start_date > p_end_date THEN
            RAISE_APPLICATION_ERROR(-20011, 'Ngày bắt đầu phải nhỏ hơn hoặc bằng ngày kết thúc.');
        END IF;
    END IF;

    SELECT NVL(SUM(TONGTIEN_CN), 0) INTO v_total_revenue
    FROM (
        SELECT SUM(TONGTIEN) AS TONGTIEN_CN FROM HOADON
        WHERE MAKH = p_makh
          AND (p_start_date IS NULL OR NGAY >= p_start_date)
          AND (p_end_date IS NULL OR NGAY <= p_end_date)
        GROUP BY MAKH

        UNION ALL

        SELECT SUM(TONGTIEN) AS TONGTIEN_CN FROM CN2.HOADON@DBLINK_CN2
        WHERE MAKH = p_makh
          AND (p_start_date IS NULL OR NGAY >= p_start_date)
          AND (p_end_date IS NULL OR NGAY <= p_end_date)
        GROUP BY MAKH
UNION ALL
    
        SELECT SUM(TONGTIEN) AS TONGTIEN_CN FROM CN3.HOADON@DBLINK_CN3
        WHERE MAKH = p_makh
          AND (p_start_date IS NULL OR NGAY >= p_start_date)
          AND (p_end_date IS NULL OR NGAY <= p_end_date)
        GROUP BY MAKH
    );

    RETURN v_total_revenue;
END;  
  
commit;

DECLARE
        v_total NUMBER;
    BEGIN
        v_total := total_revenue_customer('KH0182', NULL, NULL);
        DBMS_OUTPUT.PUT_LINE('Doanh thu toàn hệ thống của KH0182: ' || v_total);
    END;

    
DECLARE
    p_makh       VARCHAR2(20) := '&makh_input';  
    p_start_date DATE := TO_DATE('&tungay_input', 'dd/mm/yyyy');  
    p_end_date   DATE := TO_DATE('&denngay_input', 'dd/mm/yyyy'); 
    v_total_revenue NUMBER;
BEGIN
    v_total_revenue := total_revenue_customer(p_makh, p_start_date, p_end_date);

    DBMS_OUTPUT.PUT_LINE('Tổng doanh thu khách hàng ' || p_makh ||
                         ' từ ngày ' || TO_CHAR(p_start_date, 'dd/mm/yyyy') ||
                         ' đến ngày ' || TO_CHAR(p_end_date, 'dd/mm/yyyy') ||
                         ' là: ' || v_total_revenue || ' đồng.');
END;

