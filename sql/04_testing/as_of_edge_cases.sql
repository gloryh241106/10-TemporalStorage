/*
================================================================================
CSC12003 | Nhom 10 | Chu de 8
Script   : as_of_edge_cases.sql
Giai doan: G4 - chi doc, khong thay doi du lieu
Muc dich : Hai ca bien cua AS OF tren ca hai nhanh, chay sau g3_dml_flow_t1_t5.sql.
  E11. Dong da DELETE (104, xoa o T4):
       AS OF @t_after_T3 (truoc T4) -> con 104 = 45000
       AS OF thoi diem hien tai      -> khong con 104
  E12. Moc @t_r0: da nap R0 (T0 PASS) nhung chua cai Manual/Native.
       AS OF @t_r0 tra 0 dong o ca hai nhanh, du luc do bang da co du lieu R0.
       Script cung kiem @t_r0 nho hon ValidFrom som nhat cua tung nhanh.
Cach dung: dien @t_after_T3 la moc thu 3 do g3_dml_flow_t1_t5.sql in ra va
           @t_r0 la SYSUTCDATETIME() lay ngay sau 01_verify_setup.sql
           (run_g3_sqlcmd.ps1 tu dien ca hai).
           Neu de @t_r0 = NULL, script dung 1 micro giay truoc ValidFrom som
           nhat cua tung nhanh; khi do E12 chi la kiem tra yeu (luon 0 dong).
================================================================================
*/
USE [TemporalSeminarDB];
GO
SET NOCOUNT ON;

DECLARE @t_after_T3 DATETIME2(7) = NULL;
DECLARE @t_r0       DATETIME2(7) = NULL;

IF @t_after_T3 IS NULL
    THROW 56000, N'Dien @t_after_T3 (moc sau commit T3, truoc T4) truoc khi chay.', 1;

DECLARE @now DATETIME2(7) = SYSUTCDATETIME();
DECLARE @Result TABLE (TestCase NVARCHAR(10), Branch NVARCHAR(10), Point NVARCHAR(80),
                       Expected NVARCHAR(60), Actual NVARCHAR(200), Status NVARCHAR(10));

-- Thoi diem truoc khi bat moi nhanh: @t_r0 neu co, neu khong thi 1 micro giay
-- truoc ValidFrom som nhat. Moc phai nho hon ValidFrom som nhat moi tinh la "truoc khi bat".
DECLARE @nFirst DATETIME2(7), @mFirst DATETIME2(7);
SELECT @nFirst = MIN(ValidFrom) FROM demo.ProductPrice_Native FOR SYSTEM_TIME ALL;
SELECT @mFirst = MIN(ValidFrom) FROM (
    SELECT ValidFrom FROM demo.ProductPrice_Manual
    UNION ALL SELECT ValidFrom FROM demo.ProductPrice_ManualHistory) v;
DECLARE @nBefore DATETIME2(7) = ISNULL(@t_r0, DATEADD(MICROSECOND, -1, @nFirst));
DECLARE @mBefore DATETIME2(7) = ISNULL(@t_r0, DATEADD(MICROSECOND, -1, @mFirst));
DECLARE @e12Src NVARCHAR(20) = CASE WHEN @t_r0 IS NULL THEN N'ValidFrom-1us' ELSE N't_r0' END;

-- Native: FOR SYSTEM_TIME AS OF
DECLARE @nA NVARCHAR(200), @nB NVARCHAR(200), @nC INT;
SELECT @nA = STRING_AGG(CONVERT(NVARCHAR(20), UnitPrice), N', ')
FROM demo.ProductPrice_Native FOR SYSTEM_TIME AS OF @t_after_T3 WHERE ProductID = 104;
SELECT @nB = STRING_AGG(CONVERT(NVARCHAR(20), UnitPrice), N', ')
FROM demo.ProductPrice_Native FOR SYSTEM_TIME AS OF @now WHERE ProductID = 104;
SELECT @nC = COUNT(*) FROM demo.ProductPrice_Native FOR SYSTEM_TIME AS OF @nBefore;

-- Manual: UNION ALL Current + History, [ValidFrom, ValidTo), bo phien ban do dai 0
DECLARE @mA NVARCHAR(200), @mB NVARCHAR(200), @mC INT;
;WITH v AS (
    SELECT ProductID, UnitPrice, ValidFrom, ValidTo FROM demo.ProductPrice_Manual
    UNION ALL
    SELECT ProductID, UnitPrice, ValidFrom, ValidTo FROM demo.ProductPrice_ManualHistory)
SELECT @mA = STRING_AGG(CASE WHEN ValidFrom <= @t_after_T3 AND ValidTo > @t_after_T3
                             THEN CONVERT(NVARCHAR(20), UnitPrice) END, N', '),
       @mB = STRING_AGG(CASE WHEN ValidFrom <= @now AND ValidTo > @now
                             THEN CONVERT(NVARCHAR(20), UnitPrice) END, N', ')
FROM v WHERE ProductID = 104 AND ValidFrom < ValidTo;
;WITH v AS (
    SELECT ValidFrom, ValidTo FROM demo.ProductPrice_Manual
    UNION ALL
    SELECT ValidFrom, ValidTo FROM demo.ProductPrice_ManualHistory)
SELECT @mC = COUNT(*) FROM v
WHERE ValidFrom <= @mBefore AND ValidTo > @mBefore AND ValidFrom < ValidTo;

INSERT INTO @Result VALUES
 (N'E11', N'Native', N'AS OF t_after_T3 (truoc T4), ProductID 104', N'45000.00', ISNULL(@nA, N'(0 dong)'),
  CASE WHEN @nA = N'45000.00' THEN N'PASS' ELSE N'FAIL' END),
 (N'E11', N'Manual', N'AS OF t_after_T3 (truoc T4), ProductID 104', N'45000.00', ISNULL(@mA, N'(0 dong)'),
  CASE WHEN @mA = N'45000.00' THEN N'PASS' ELSE N'FAIL' END),
 (N'E11', N'Native', N'AS OF hien tai (sau T4), ProductID 104', N'(0 dong)', ISNULL(@nB, N'(0 dong)'),
  CASE WHEN @nB IS NULL THEN N'PASS' ELSE N'FAIL' END),
 (N'E11', N'Manual', N'AS OF hien tai (sau T4), ProductID 104', N'(0 dong)', ISNULL(@mB, N'(0 dong)'),
  CASE WHEN @mB IS NULL THEN N'PASS' ELSE N'FAIL' END),
 (N'E12', N'Native', N'AS OF ' + CONVERT(NVARCHAR(30), @nBefore, 121) + N' (' + @e12Src + N', truoc khi bat)', N'0 dong',
  CONVERT(NVARCHAR(10), @nC) + N' dong',
  CASE WHEN @nC = 0 AND @nBefore < @nFirst THEN N'PASS' ELSE N'FAIL' END),
 (N'E12', N'Manual', N'AS OF ' + CONVERT(NVARCHAR(30), @mBefore, 121) + N' (' + @e12Src + N', truoc khi bat)', N'0 dong',
  CONVERT(NVARCHAR(10), @mC) + N' dong',
  CASE WHEN @mC = 0 AND @mBefore < @mFirst THEN N'PASS' ELSE N'FAIL' END);

SELECT TestCase, Branch, Point, Expected, Actual, Status,
       CONVERT(NVARCHAR(30), @t_after_T3, 121) AS t_after_T3,
       CONVERT(NVARCHAR(30), @now, 121) AS t_now,
       (SELECT COUNT(*) FROM dbo.Product) AS ProductRows
FROM @Result;
GO
