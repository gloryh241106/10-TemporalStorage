/*
CSC12003 - Group 10 - Topic 8: Temporal Database
TV3: Trung
Sua 05/12/2026 (Hoang): gop hai cau UPDATE thanh mot, bo PriceNote.
G2: Implement System-Versioning
Run after test_native_t4_delete.sql
T5: one UPDATE statement changes 102 (25000 -> 27000) and 103 (28000 -> 30000),
the same statement as the Manual branch and g3_dml_flow_t1_t5.sql.
PriceNote is not changed, so both branches keep the same values.
*/

USE [TemporalSeminarDB]
GO

UPDATE demo.ProductPrice_Native
SET UnitPrice = UnitPrice + 2000.00
WHERE ProductID IN (102, 103);

SELECT *
FROM demo.ProductPrice_Native
WHERE ProductID IN (102, 103)
ORDER BY ProductID ASC

SELECT *
FROM demo.ProductPrice_Native
FOR SYSTEM_TIME ALL
WHERE ProductID IN (102, 103)
ORDER BY ProductID ASC, ValidFrom DESC
