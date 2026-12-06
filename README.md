# 10-TemporalStorage

Đồ án lý thuyết CSC12003, Nhóm 10, Chủ đề 8. Nhóm dùng cùng một bộ giá mẫu để đối chiếu History tự xây bằng trigger (Manual) và system-versioned temporal table (Native) trên SQL Server 2025.

Nhóm đã xong G1 đến G3 và đang hoàn thiện G4 (báo cáo, slide, gói nộp). Lần chạy lại gần nhất ngày 05/12/2026 trên build **17.0.1155.3** đều PASS: [luồng chung T0–T7 và hai ca AS OF bổ sung](evidence/G4_20261205_chung/run_info.txt), [script T1–T5 riêng của từng nhánh](evidence/G4_20261205_script_rieng/run_info.txt).

## Chạy lại toàn bộ

Cần SQL Server 2025, `sqlcmd` và quyền tạo database. Dùng một tên database mới để không đụng dữ liệu đang có:

```powershell
powershell -ExecutionPolicy Bypass -File sql\04_testing\run_g3_sqlcmd.ps1 -Database TemporalSeminarDB_Test -OutDir evidence\lan_chay_moi
```

Script chạy lần lượt:

| Bước | Script |
|---|---|
| Tạo dữ liệu R0 và kiểm tra T0 | [`00_create_and_seed.sql`](sql/00_setup/00_create_and_seed.sql), [`01_verify_setup.sql`](sql/00_setup/01_verify_setup.sql) |
| Cài nhánh Manual (Thùy) | [`create_manual_history.sql`](sql/01_trigger/create_manual_history.sql), [`add_manual_period_columns.sql`](sql/01_trigger/add_manual_period_columns.sql), [`create_manual_trigger.sql`](sql/01_trigger/create_manual_trigger.sql) |
| Bật nhánh Native (Trung) | [`enable_system_versioning.sql`](sql/02_native_temporal/enable_system_versioning.sql) |
| Luồng DML chung T1–T5 (Kiệt) | [`g3_dml_flow_t1_t5.sql`](sql/04_testing/g3_dml_flow_t1_t5.sql) |
| Kiểm chứng T1–T5, T6–T7 | [`T1_T5_verify_dml_events.sql`](sql/04_testing/T1_T5_verify_dml_events.sql), [`T6_T7_time_travel_queries.sql`](sql/04_testing/T6_T7_time_travel_queries.sql) |
| AS OF cho dòng đã DELETE và trước khi bật versioning | [`as_of_edge_cases.sql`](sql/04_testing/as_of_edge_cases.sql) |

Script T1–T5 riêng của từng nhánh nằm ở [`sql/01_trigger`](sql/01_trigger) (`test_manual_t*.sql`) và [`sql/02_native_temporal`](sql/02_native_temporal) (`test_native_t*.sql`). Hai bộ dùng cùng câu lệnh nghiệp vụ: T5 là một câu UPDATE cho 102 và 103, và T2, T3, T5 không đổi PriceNote. Các file này ghi cứng `USE [TemporalSeminarDB]`, nên khi chạy trên database khác phải đổi tên trong file. Thứ tự chạy: `00_create_and_seed`, `01_verify_setup`, ba script cài Manual, `enable_system_versioning`, `test_manual_t1`…`t5`, `test_native_t1`…`t5`, rồi `T1_T5_verify_dml_events.sql`.

## Phân công

Hoàng (TV1, trưởng nhóm): dữ liệu nền G1, báo cáo và slide mở đầu. Thùy (TV2): nhánh Manual. Trung (TV3): nhánh Native. Kiệt (TV4): kế hoạch kiểm thử và đối chứng G3.

[Quy ước đã chốt và bảng tiến độ](https://docs.google.com/document/d/1mPEMmDRuefvWg4WnW67O9pyIm1HDXP-jaOmJqN2wasI/edit?tab=t.0) · [Hợp đồng dữ liệu V4](docs/planning/02_team_data_contract.md) · [Runbook G3](docs/planning/07_G3_runbook_Kiet.md)
