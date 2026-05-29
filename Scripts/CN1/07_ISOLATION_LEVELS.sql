-------------------------------------------------------------------
-- Chương 3
-------------------------------------------------------------------
-- 1. LOST UPDATE
-------------------------------------------------------------------
-- CN1:
UPDATE CN1.SANPHAM
SET DONGIA = 100000
WHERE MASP = 'SP000010';
--
SELECT DONGIA 
FROM CN1.SANPHAM
WHERE MASP ='SP000010';
-- CN2:
SELECT DONGIA  
FROM CN1.SANPHAM@QUANKHO_LINK1 
WHERE MASP = 'SP000010';
--
UPDATE CN1.SANPHAM@QUANKHO_LINK1
SET DONGIA = DONGIA * 1.2
WHERE MASP = 'SP000010';

-- CN1:
UPDATE CN1.SANPHAM
SET DONGIA = DONGIA * 1.2
WHERE MASP = 'SP000010';

-- CN1,CN2:
Commit;

SELECT DONGIA  
FROM CN1.SANPHAM 
WHERE MASP = 'SP000010';

--	Cách giải quyết
set transaction isolation level serializable;
 
-- CN1:
UPDATE CN1.SANPHAM
SET DONGIA = 100000
WHERE MASP = 'SP000010';
--
SELECT DONGIA 
FROM CN1.SANPHAM
WHERE MASP ='SP000010';
-- CN2:
SELECT DONGIA  
FROM CN1.SANPHAM@QUANKHO_LINK1 
WHERE MASP = 'SP000010';
--
UPDATE CN1.SANPHAM@QUANKHO_LINK1
SET DONGIA = DONGIA * 1.2
WHERE MASP = 'SP000010';

-- CN1:
UPDATE CN1.SANPHAM
SET DONGIA = DONGIA * 1.2
WHERE MASP = 'SP000010';

-- CN1,CN2:
Commit;

SELECT DONGIA  
FROM CN1.SANPHAM 
WHERE MASP = 'SP000010';

-------------------------------------------------------------------
-- 2. Non – repeatable
-------------------------------------------------------------------
-- CN1:
EXEC GetSanPhamTheoSoLuongMin(5); (CN2)

-- CN2:
EXEC UpdateGiaVonGiamPhanTram(5, 15); (CN2)

Commit;

EXEC GetSanPhamTheoSoLuongMin(5); (CN1)


-- CN1: 
EXEC GetSanPhamTheoSoLuongMin(5); (CN2)

EXEC UpdateGiaVonGiamPhanTram(5, 15); (CN1)

Commit;
-- CN2:
EXEC GetSanPhamTheoSoLuongMin(5); (CN1)


--  Cách giải quyết
-- CN1:
set transaction isolation level serializable;

EXEC GetSanPhamTheoSoLuongMin(5); (CN2)

-- CN2:
set transaction isolation level serializable;

EXEC UpdateGiaVonGiamPhanTram(5, 15); (CN2)

Commit;

EXEC GetSanPhamTheoSoLuongMin(5); (CN1)


-- CN1: 
EXEC GetSanPhamTheoSoLuongMin(5); (CN2)

EXEC UpdateGiaVonGiamPhanTram(5, 15); (CN1)

Commit;

-- CN2:
EXEC GetSanPhamTheoSoLuongMin(5); (CN1)



-------------------------------------------------------------------
-- 3.	Phantom read
-------------------------------------------------------------------
-- CN1:
EXEC GetHoaDonTheoSanPhamHomNay('SP000200'); (CN2)

-- CN2:
BEGIN
    AddHoaDonVaCTHD_NoSeq(
        p_MANV => 'NV000117',
        p_MABAN => 'B0219',
        p_MAKH => 'KH0182',
        p_MACN => 'CN02',
        p_MASP => 'SP000200',
        p_SOLUONG => 3
    );
END;

Commit;
 
-- CN1:
EXEC GetHoaDonTheoSanPhamHomNay('SP000200'); (CN2)
 
--  Cách giải quyết

-- CN1:
set transaction isolation level serializable;

EXEC GetHoaDonTheoSanPhamHomNay('SP000200'); (CN2)

-- CN2:
BEGIN
    AddHoaDonVaCTHD_NoSeq(
        p_MANV => 'NV000117',
        p_MABAN => 'B0219',
        p_MAKH => 'KH0182',
        p_MACN => 'CN02',
        p_MASP => 'SP000200',
        p_SOLUONG => 3
    );
END;

Commit;
 
-- CN1:
EXEC GetHoaDonTheoSanPhamHomNay('SP000200'); (CN2)


-------------------------------------------------------------------
-- 4. Deadlock
-------------------------------------------------------------------
-- CN1:
BEGIN
  UpdateGiaVonTheoHeSo(100, 'NCC1', 0.8);
END; -- (CN1)

-- CN2:
begin
UpdateGiaVonTheoHeSo(100, 'NCC2', 0.8);
end; -- (CN1)

-- CN1:
BEGIN
 UpdateGiaVonTheoHeSo(100, 'NCC2', 0.8);
END; (CN1)
-- 	Có hiện tượng chờ và xảy ra deadlock.

-- CN2:
Begin
UpdateGiaVonTheoHeSoCn1(100, 'NCC1', 0.8); 
End; (CN1)
-- 	Có hiện tượng chờ.

-- giải quyết bằng cách thêm commit
begin
UpdateGiaVonTheoHeSocn1(100, 'NCC1', 0.8); 
end;  
commit;