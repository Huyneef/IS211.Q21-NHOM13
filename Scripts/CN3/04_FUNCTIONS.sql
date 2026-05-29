-- CREATE FUNCTIONS FOR CN3

CREATE OR REPLACE FUNCTION CN3.total_revenue_customer (
    p_makh       VARCHAR2,
    p_start_date DATE DEFAULT NULL,
    p_end_date   DATE DEFAULT NULL
) RETURN NUMBER IS
    v_total_revenue NUMBER := 0;
    v_exists NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM (
        SELECT MAKH FROM CN3.HOADON WHERE MAKH = p_makh
        UNION ALL
        SELECT MAKH FROM CN1.HOADON@DBLINK_CN1 WHERE MAKH = p_makh
        UNION ALL
        SELECT MAKH FROM CN2.HOADON@DBLINK_CN2 WHERE MAKH = p_makh
    );
    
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
        SELECT SUM(TONGTIEN) AS TONGTIEN_CN FROM CN3.HOADON
        WHERE MAKH = p_makh
          AND (p_start_date IS NULL OR NGAY >= p_start_date)
          AND (p_end_date IS NULL OR NGAY <= p_end_date)
        GROUP BY MAKH
        UNION ALL
        SELECT SUM(TONGTIEN) AS TONGTIEN_CN FROM CN1.HOADON@DBLINK_CN1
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
    );
    RETURN v_total_revenue;
END;
/
