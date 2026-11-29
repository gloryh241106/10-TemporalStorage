# Kịch bản thuyết trình & demo – Slide 9, 10, 11 (TV4 – Kiệt)

**Môn:** CSC12003 · **Nhóm:** 10 · **Chủ đề 8:** Temporal Database  
**Người trình bày:** Kiệt (TV4)  
**Thời lượng:** ~4 phút thuyết trình (Slide 9–11) + 6 phút dẫn demo SSMS (phút 4:00–10:00)  
**Tham chiếu:** Quy ước 1.3 (mục 12.1–12.2), `docs/slides/Slides_9_11_Kiet.pptx`, `evidence/Kiet/`

---

## Phần A – Thuyết trình Slide 9–11 (~4 phút)

### Mở đầu chuyển phần (từ Trung – Slide 7)
> "Cảm ơn phần trình bày của Trung. Sau khi cả hai nhánh Trigger thủ công và Temporal native đều đã lưu được phiên bản giá cũ, câu hỏi quan trọng nhất là: **hai cách này có cho ra cùng kết quả lịch sử không, truy vấn lại giá cũ khác nhau thế nào, và vì sao DBMS cần cung cấp Temporal native?** Em xin trình bày phần đối chứng và kết luận của nhóm qua 3 slide."

---

### Slide 9 – Trục thời gian & Kết quả đối chứng T0–T7 (~1 phút 15 giây)

**Ý chính cần truyền đạt:**
- Dùng trục thời gian của sản phẩm 101 (*Cà phê sữa đá*): `25.000` → `27.000` (T2) → `30.000` (T3) với 3 mốc UTC thật (`@t_ready`, `@t_between`, `@t_after_T3`).
- Cả hai nhánh chạy cùng bộ kịch bản T0–T7 trên SQL Server 2025 (`17.0.1000.7`): **49/49 mục kiểm tra PASS**, giá và thứ tự phiên bản khớp nhau hoàn toàn.
- Điểm khác biệt về timestamp: Manual lấy lúc trigger chạy, Native lấy lúc bắt đầu giao tác (chênh nhau vài mili-giây khi chạy nối tiếp, không ép bằng nhau).

**Lời thoại:**
> "Trên màn hình là trục thời gian thực tế của sản phẩm 101 – Cà phê sữa đá – khi nhóm chạy đối chứng trên SQL Server 2025. Ban đầu giá là 25.000, ở T2 tăng lên 27.000, và ở T3 trong một giao tác riêng tăng lên 30.000.
>
> Nhóm ghi lại ba mốc UTC thật từ chính máy SQL Server: `@t_ready` trước T2, `@t_between` nằm giữa T2 và T3, và `@t_after_T3` sau T3.
>
> Kết quả kiểm chứng trên toàn bộ 8 ca T0 đến T7 – bao gồm cả thêm mới 105 không sinh History, xóa 104 vẫn giữ History và cập nhật nhiều dòng 102–103 trong một lệnh – đều đạt **49/49 PASS** ở cả hai nhánh. Cả hai cho cùng dữ liệu và cùng thứ tự phiên bản; khác biệt duy nhất về mốc thời gian là Manual ghi lúc trigger chạy, còn Native ghi lúc bắt đầu giao tác."

---

### Slide 10 – So sánh Time Travel Query & Điều kiện biên T6–T7 (~1 phút 15 giây)

**Ý chính cần truyền đạt:**
- So trực tiếp cú pháp: Native chỉ cần `FOR SYSTEM_TIME AS OF @t`, còn Manual phải `UNION ALL` Current + History, lọc phiên bản độ dài 0 và tự viết điều kiện `ValidFrom <= @t AND ValidTo > @t`.
- Minh họa biên khoảng nửa mở `[ValidFrom, ValidTo)` ở T7 khi cận trên `@e = ValidFrom` của bản `30.000`: `FROM…TO` trả `25.000, 27.000`, còn `BETWEEN` nhận thêm `30.000`, `CONTAINED IN` chỉ lấy `27.000`.

**Lời thoại:**
> "Sự khác biệt rõ nhất khi sử dụng nằm ở cách truy vấn lịch sử.
>
> Ở phía trái là nhánh Native: để hỏi giá tại một mốc thời gian, ta chỉ cần viết `FOR SYSTEM_TIME AS OF @t`. Còn bên phải là nhánh Manual: lập trình viên phải tự `UNION ALL` bảng Current với bảng History, tự loại phiên bản độ dài 0 và tự viết đúng bất đẳng thức `ValidFrom <= @t AND ValidTo > @t`.
>
> Khi truy vấn theo khoảng ở T7, mỗi phiên bản có khoảng nửa mở `[ValidFrom, ValidTo)`. Nếu đặt cận trên đúng bằng thời điểm bắt đầu của giá 30.000, mệnh đề `FROM…TO` sẽ loại bản 30.000 và chỉ trả về 25.000 và 27.000; trong khi `BETWEEN` lấy cả 30.000, còn `CONTAINED IN` chỉ lấy 27.000. Với Manual, chỉ cần viết nhầm dấu `<` thành `<=` là kết quả biên bị sai ngay."

---

### Slide 11 – So sánh 6 tiêu chí (C1–C6) & Tại sao DBMS cần Temporal native? (~1 phút 30 giây)

**Ý chính cần truyền đạt:**
- Bảng đối chiếu gọn: phần SQL Server tiếp quản (Native) vs phần nhóm tự viết & bảo trì (Manual) trên 6 tiêu chí.
- Nhấn mạnh bằng chứng thực nghiệm **C4 (bảo trì schema)**: khi thêm cột `PriceSource`, Manual phải sửa History + trigger + truy vấn (quên sửa trigger thì History âm thầm ghi `NULL`), còn Native tự đồng bộ schema.
- Chốt nguyên tắc: **không kết luận hiệu năng** vì nhóm không đo.
- Trả lời thẳng câu hỏi của đề bài, rồi chuyển sang phần demo SSMS.

**Lời thoại:**
> "Tổng hợp từ kết quả T0 đến T7, bảng này đối chiếu phần SQL Server tự quản lý ở nhánh Native và phần nhóm phải tự viết, tự bảo trì ở nhánh Manual.
>
> Điểm đáng chú ý nhất là tiêu chí bảo trì schema: trong thực nghiệm thêm cột `PriceSource`, nhánh Manual phải sửa cả bảng History, sửa trigger và sửa truy vấn `UNION ALL` – nếu quên sửa trigger, hệ thống không báo lỗi mà âm thầm ghi `NULL` vào History. Trong khi đó, Native tự động đồng bộ cột mới sang bảng History, đồng thời khóa không cho sửa trực tiếp History và có sẵn cơ chế retention dọn nền.
>
> Lưu ý là nhóm không kết luận cách nào nhanh hơn vì không đo hiệu năng trong phạm vi đồ án.
>
> Vậy để trả lời câu hỏi trọng tâm: **Trigger vẫn làm được bài toán này và linh hoạt hơn khi cần logic riêng, nhưng DBMS vẫn cần cung cấp Temporal Database native để chuyển trách nhiệm toàn vẹn lịch sử, chuẩn hóa cú pháp Time Travel và giảm chi phí bảo trì dài hạn vào trong engine.**
>
> Câu hỏi lúc mở đầu là tìm lại giá 27.000 giữa hai lần đổi. Giờ mình sang SSMS để chạy cùng kịch bản trên cả hai nhánh và xem kết quả trực tiếp."

---

## Phần B – Dẫn Demo trên SSMS (phút 4:00 – 10:00)

*(Theo mục 12.2 Quy ước 1.3; một thành viên thao tác SSMS, Kiệt giải thích theo từng tab)*

| Thời gian | Thao tác trên SSMS | Lời dẫn của Kiệt |
|---|---|---|
| **4:00 – 7:00** | Mở tab `T6_T7_time_travel_queries.sql`, điền 3 mốc UTC vừa ghi ở phút 1:00–4:00, chạy phần **T6 (`AS OF`)** cho cả Manual và Native. | "Đây là mốc `@t_between` nằm giữa hai lần đổi giá. Mình kiểm tra xem tại đúng thời điểm đó hai nhánh đang ghi nhận giá bao nhiêu. Bên Manual phải hợp nhất Current và History rồi lọc khoảng; bên Native dùng `FOR SYSTEM_TIME AS OF`. Kết quả cả hai đều trả về đúng **27.000 đồng** — và đủ 25.000, 27.000, 30.000 ở ba mốc." |
| **7:00 – 9:00** | Chạy phần **T7 (`FROM…TO` + phụ lục `BETWEEN`, `CONTAINED IN`)**, chỉ vào cột `Expected`, `Actual`, `Status = PASS`. | "Tiếp theo là truy vấn khoảng `FROM @t_ready TO ValidFrom_30000`. Cả hai nhánh đều trả về **25.000 và 27.000**; bản 30.000 bắt đầu đúng cận trên nên bị loại. Còn với `BETWEEN`, bản 30.000 vẫn được lấy. Điều này chứng minh điều kiện biên `[ValidFrom, ValidTo)` khớp giữa hai nhánh." |
| **9:00 – 10:00** | Quay lại **Slide 11** để chốt bài. | "Tóm lại, với Manual, nhóm phải tự viết phần lưu, bảo vệ period và truy vấn lịch sử. Với Native, SQL Server quản lý phiên bản, bảo vệ History và cung cấp sẵn cú pháp Time Travel. Phần trình bày và demo của nhóm 10 xin kết thúc tại đây, cảm ơn thầy và các bạn đã lắng nghe." |

> **Dự phòng (mục 12.3):** Nếu SSMS gặp sự cố lúc trình bày, mở 2 ảnh chụp thực tế [`evidence/Kiet/T1_T5.png`](../../evidence/Kiet/T1_T5.png) và [`evidence/Kiet/T6_T7.png`](../../evidence/Kiet/T6_T7.png) và nói rõ đây là kết quả chạy thử trước buổi seminar trên SQL Server 2025 (`17.0.1000.7`).
