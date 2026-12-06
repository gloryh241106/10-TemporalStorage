# Kịch bản thuyết trình Nhóm 10 (Chủ đề 8: Temporal Database)

File slide: `Slides_Nhom10_TemporalDB.pptx` (bìa, 14 slide nội dung và 1 slide demo). Lời nói dưới đây giống phần ghi chú trong file slide.

Slide trả lời các ý của đề bài: cách DBMS thông thường lưu lịch sử (02), tự xây History bằng trigger (05–06), system-versioned temporal table (03, 07–08), Time Travel Query và đánh giá (11–12), lợi ích của system-versioning (13), hai câu hỏi của đề (14). Không nói về hiệu năng vì nhóm không đo.

Phân công: Hoàng bìa và 01–04, Thùy 05–06, Trung 07–08, Kiệt 09–14; slide 15 là demo.

| Trang | Người nói | Tiêu đề | Thời lượng |
|---|---|---|---|
| 0 | Hoàng | Tìm hiểu Temporal Database | 15 giây |
| 1 | Hoàng | 01  Khi giá thay đổi, giá cũ nằm ở đâu? | 60 giây |
| 2 | Hoàng | 02  DBMS thông thường lưu lịch sử thế nào? | 60 giây |
| 3 | Hoàng | 03  UPDATE chuyển bản cũ từ Current sang History | 60 giây |
| 4 | Hoàng | 04  Cùng dữ liệu nền R0, hai nhánh, một bộ kiểm thử | 60 giây |
| 5 | Thùy | 05  Nhánh Manual: tự xây History bằng trigger | 75 giây |
| 6 | Thùy | 06  Manual chạy đúng nhờ mã của nhóm | 70 giây |
| 7 | Trung | 07  Nhánh Native: bật SYSTEM_VERSIONING | 70 giây |
| 8 | Trung | 08  Retention: giới hạn thời gian giữ History | 65 giây |
| 9 | Kiệt | 09  Hai nhánh khác nhau ở đâu? | 70 giây |
| 10 | Kiệt | 10  T0–T5: hai nhánh cho cùng giá và cùng số phiên bản | 65 giây |
| 11 | Kiệt | 11  T6–T7: truy vấn theo mốc và theo khoảng | 70 giây |
| 12 | Kiệt | 12  Cùng kết quả, khác công viết truy vấn | 65 giây |
| 13 | Kiệt | 13  Lợi ích của system-versioning so với trigger | 75 giây |
| 14 | Kiệt | 14  Kết luận: trả lời hai câu hỏi của đề | 60 giây |
| 15 | Người cầm SSMS (nhóm chốt) | 15  Demo trên SQL Server 2025 | phần demo riêng |

Phần trình bày (bìa đến slide 14) khoảng 15 phút 40 giây; nếu giới hạn 15 phút thì rút ngắn slide 06 và 13. Demo tính riêng.

## Trang 0: Tìm hiểu Temporal Database

**Người nói:** Hoàng

Bìa (~15 giây, Hoàng). Chào thầy cô và các bạn. Nhóm 10 trình bày Chủ đề 8: Temporal Database. Nhóm so sánh hai cách giữ lịch sử giá trên SQL Server 2025: tự xây bằng trigger và History Table, và dùng system-versioned temporal table có sẵn của SQL Server.

## Trang 1: 01  Khi giá thay đổi, giá cũ nằm ở đâu?

**Người nói:** Hoàng

~60 giây. Một quán bán cà phê sữa đá giá 25.000 đồng, sau đó đổi lên 27.000 rồi 30.000. Bảng giá thông thường chỉ giữ giá đang bán, nên SELECT chỉ trả 30.000; hai giá trước không còn trong bảng. Muốn biết tại một thời điểm trong quá khứ hệ thống ghi nhận giá bao nhiêu thì phải lưu lịch sử. Đề bài đặt hai câu hỏi: DBMS cần thêm chức năng gì, và vì sao phải có Temporal native khi trigger cũng làm được. Phần kết luận sẽ trả lời hai câu này. Ba mốc trên hình chỉ minh họa, chưa phải timestamp thật.

## Trang 2: 02  DBMS thông thường lưu lịch sử thế nào?

**Người nói:** Hoàng

~60 giây. Với DBMS thông thường, bảng chỉ giữ giá trị hiện tại. Muốn giữ lịch sử thì nhóm phát triển phải tự chọn một cách: giữ nhiều phiên bản trong cùng bảng, để ứng dụng tự ghi log, dùng CDC hay Change Tracking, hoặc tạo bảng History và viết trigger. Không cách nào có sẵn cú pháp hỏi "giá tại thời điểm t là bao nhiêu". Nhóm so sánh cách trigger cộng History Table, gọi là nhánh Manual, với system-versioned temporal table có sẵn của SQL Server, gọi là nhánh Native. Nhóm chỉ xét system time và không đo hiệu năng.

## Trang 3: 03  UPDATE chuyển bản cũ từ Current sang History

**Người nói:** Hoàng

~60 giây. Khi UPDATE giá 101 từ 25.000 lên 27.000 tại thời điểm t2, bản cũ được đóng với ValidTo = t2 và chuyển sang History; bản mới ở Current mở từ t2 tới giá trị cực đại của datetime2. Khoảng là nửa mở, nên một thời điểm chỉ rơi vào đúng một phiên bản. Với Native, SQL Server lấy mốc là thời điểm bắt đầu giao tác theo UTC. Đây là system time, tức lúc hệ thống ghi nhận, không phải ngày giá có hiệu lực theo nghiệp vụ.

## Trang 4: 04  Cùng dữ liệu nền R0, hai nhánh, một bộ kiểm thử

**Người nói:** Hoàng

~60 giây. Để so sánh công bằng, hai nhánh bắt đầu từ cùng một bộ dữ liệu: năm sản phẩm và bốn dòng giá mỗi bên. Sản phẩm 105 chưa có giá để thử INSERT. Bộ kiểm thử gồm tám ca: T0 kiểm dữ liệu nền, T1 đến T5 là các thay đổi, T6 và T7 là truy vấn theo mốc và theo khoảng. 102 cùng giá với 101 để bắt lỗi quên lọc ProductID. Tiếp theo, Thùy trình bày nhánh Manual.

## Trang 5: 05  Nhánh Manual: tự xây History bằng trigger

**Người nói:** Thùy

~75 giây. Nhánh Manual có một bảng History riêng; khóa chính là một cột tự tăng vì một sản phẩm có nhiều phiên bản. Trigger chạy sau INSERT, UPDATE và DELETE, và làm việc trên cả tập dòng của câu lệnh chứ không từng dòng. Khi UPDATE, trigger lấy một mốc thời gian UTC cho cả câu lệnh, chép mọi bản cũ sang History với thời điểm kết thúc là mốc đó, rồi mở lại bản mới ở bảng chính từ cùng mốc. Câu cập nhật cột thời gian bên trong có thể gọi lại chính trigger, nên trigger phải tự chặn. Trigger cũng báo lỗi nếu ai đó sửa mã sản phẩm, sửa thẳng cột thời gian, hoặc khi mốc thời gian bị lùi. Tất cả phần này nhóm tự viết, khoảng 240 dòng SQL.

## Trang 6: 06  Manual chạy đúng nhờ mã của nhóm

**Người nói:** Thùy

~70 giây. Nhánh Manual đạt cả tám ca kiểm thử và cho cùng kết quả với Native. Nhưng có ba điểm cần lưu ý. Thứ nhất, khi hai câu UPDATE cùng một dòng chạy sát nhau, hai mốc thời gian có thể trùng nhau: nhóm chạy 200 lần thì 327 trên 400 bản trong History có thời điểm bắt đầu bằng thời điểm kết thúc. Vì vậy truy vấn Manual phải tự loại các bản này. Thứ hai, khi thêm một cột, nhóm phải sửa bốn nơi; nếu quên sửa trigger thì History ghi NULL mà không có lỗi nào. Thứ ba, bảng History không được bảo vệ: người có quyền vẫn sửa được. Tiếp theo, Trung trình bày nhánh Native.

## Trang 7: 07  Nhánh Native: bật SYSTEM_VERSIONING

**Người nói:** Trung

~70 giây. Bật system-versioning chỉ cần hai câu: thêm hai cột period có GENERATED ALWAYS, rồi bật SYSTEM_VERSIONING và chỉ định tên bảng History. Từ đó SQL Server tự ghi thời gian và tự chuyển bản cũ sang History. Bảng bên phải là sản phẩm 101 sau hai lần đổi giá: hai bản cũ 25.000 và 27.000 nằm ở History, bản 30.000 ở bảng chính, và mỗi bản kết thúc đúng lúc bản sau bắt đầu. Hai cột này là system time: thời điểm bắt đầu giao tác theo UTC, không phải ngày giá có hiệu lực theo nghiệp vụ. Người dùng cũng không ghi tay vào hai cột này được.

## Trang 8: 08  Retention: giới hạn thời gian giữ History

**Người nói:** Trung

~65 giây. Native cho đặt thời hạn giữ History ở từng bảng. Việc dọn chỉ chạy khi cờ ở mức database bật, tuổi phiên bản tính theo thời điểm kết thúc, và do tác vụ nền làm dần chứ không xóa ngay. Nhóm đã thử: để vô thời hạn thì không có gì bị xóa; đổi sang 30 ngày thì SQL Server ghi nhận đúng; chèn một bản rất cũ rồi gọi thủ tục dọn bằng tay thì bản đó bị xóa và bản mới còn nguyên. Nhóm chưa chờ tác vụ nền tự chạy nên chưa kết luận phần đó. Với Manual, nhóm phải tự viết toàn bộ phần này. Tiếp theo, Kiệt trình bày phần so sánh và kết quả đối chứng.

## Trang 9: 09  Hai nhánh khác nhau ở đâu?

**Người nói:** Kiệt

~70 giây (Kiệt). Ở các ca thông thường, hai nhánh cho cùng giá và cùng số phiên bản. Khác biệt đầu tiên là mốc thời gian. Native lấy một mốc cho cả giao tác, nên nếu UPDATE một dòng hai lần trong cùng giao tác thì bản ở giữa có độ dài 0 và FOR SYSTEM_TIME tự bỏ qua. Manual lấy mốc theo từng câu lệnh, nên bản ở giữa có thể được lưu như một phiên bản thật, dù trạng thái đó chưa bao giờ được commit riêng. Khác biệt thứ hai là bảo vệ: Native chặn xóa History và chặn sửa cột thời gian. Manual chặn được sửa cột thời gian nhờ trigger, nhưng ai có quyền thì vẫn sửa thẳng được bảng History. Dòng TRUNCATE nhóm lấy theo tài liệu của Microsoft. Vì vậy nhóm không nói hai cách tương đương hoàn toàn.

## Trang 10: 10  T0–T5: hai nhánh cho cùng giá và cùng số phiên bản

**Người nói:** Kiệt

~65 giây. Đây là kết quả T0 đến T5. Ở mọi bước, Manual và Native cho cùng bảng chính và cùng History, đúng như kỳ vọng. INSERT 105 không sinh lịch sử; hai lần UPDATE 101 sinh hai bản cũ nối liền nhau; DELETE 104 vẫn giữ bản 45.000 trong History, trong khi danh mục sản phẩm vẫn còn 104; một câu UPDATE hai dòng thì History lưu đủ hai bản cũ với cùng một mốc thời gian.

## Trang 11: 11  T6–T7: truy vấn theo mốc và theo khoảng

**Người nói:** Kiệt

~70 giây. Hình là các phiên bản thật của sản phẩm 101 ở hai nhánh; hai nhánh lệch nhau vài mili giây vì chạy nối tiếp. Ba mốc t_ready, t_between, t_after_T3 nằm giữa các lần đổi giá, nên AS OF trả lần lượt 25.000, 27.000, 30.000 ở cả hai nhánh. Với khoảng từ t_ready tới b, trong đó b là lúc bản 30.000 bắt đầu: FROM … TO loại bản 30.000 vì nó bắt đầu đúng cận trên, BETWEEN thì lấy, còn CONTAINED IN chỉ lấy bản 27.000 nằm trọn trong khoảng. Cả hai nhánh đều đúng ở mọi ca.

## Trang 12: 12  Cùng kết quả, khác công viết truy vấn

**Người nói:** Kiệt

~65 giây. Cùng một truy vấn khoảng: bên Native chỉ cần một mệnh đề FOR SYSTEM_TIME FROM … TO. Bên Manual phải ghép bảng chính và History bằng UNION ALL, tự loại bản có độ dài 0, và tự viết điều kiện giao hai khoảng. Viết sai một dấu so sánh là sai ở biên. Nhóm thử thêm hai ca AS OF trên cả hai nhánh, đều đúng: hỏi tại một mốc trước khi xóa 104 thì vẫn thấy 104 giá 45.000; hỏi tại mốc trước khi bật cơ chế lịch sử thì trả 0 dòng, vì lịch sử chỉ bắt đầu từ lúc bật.

## Trang 13: 13  Lợi ích của system-versioning so với trigger

**Người nói:** Kiệt

~75 giây. Đề bài hỏi lợi ích của system-versioning so với trigger tự xây, gồm ba ý: History do hệ thống quản lý, cú pháp truy vấn thời gian, và giảm chi phí bảo trì. Bảng này trả lời theo sáu tiêu chí. Native bật bằng hai câu ALTER, còn Manual cần ba script khoảng 240 dòng. Về mốc thời gian, Native lấy mốc bắt đầu giao tác, Manual lấy mốc theo từng câu lệnh. Native có sẵn cú pháp FOR SYSTEM_TIME; Manual tự viết truy vấn. Khi thêm cột, Manual phải sửa bốn nơi và có thể ghi NULL mà không báo lỗi, còn Native tự thêm cột vào History; một số thay đổi khác theo tài liệu thì phải tắt versioning. Manual linh hoạt hơn về thiết kế. Native chặn sửa History và có sẵn retention.

## Trang 14: 14  Kết luận: trả lời hai câu hỏi của đề

**Người nói:** Kiệt

~60 giây (Kiệt). Trả lời câu thứ nhất: DBMS cần sáu chức năng. Ba chức năng thiết yếu là period do hệ thống ghi, tự tạo phiên bản theo tập dòng trong giao tác, và cú pháp truy vấn thời gian. Bảo vệ và đồng bộ History cần cho vận hành lâu dài; retention và metadata là chức năng quản trị. Trả lời câu thứ hai: trigger và History Table mô phỏng được lịch sử và cho cùng kết quả trong các ca nhóm đã chạy, nhưng nhóm phải tự viết và duy trì mọi phần. Native chuyển các việc đó vào engine. Trigger vẫn hợp lý khi cần logic riêng. Nghiên cứu chỉ dùng một DBMS, dữ liệu nhỏ, chỉ system time và không đo hiệu năng. Sau đây nhóm demo trực tiếp trên SQL Server 2025.

## Trang 15: 15  Demo trên SQL Server 2025

**Người nói:** Người cầm SSMS (nhóm chốt)

Demo (nhóm chốt người cầm SSMS). Chuẩn bị trước: dựng database mới từ nhánh main, vì các script dùng tên TemporalSeminarDB; mở sẵn các file theo thứ tự; có sẵn ảnh chụp dự phòng nếu SSMS gặp sự cố. Bước 1: chạy script tạo dữ liệu nền và script kiểm tra, thấy T0 PASS. Bước 2: chạy ba script Manual (create_manual_history, add_manual_period_columns, create_manual_trigger) và script enable_system_versioning. Bước 3: chạy g3_dml_flow_t1_t5.sql; script in ra ba dòng DECLARE chứa ba mốc UTC. Bước 4: SELECT bảng chính và History của hai nhánh để thấy 101 có hai bản cũ 25.000 và 27.000. Bước 5: dán ba dòng DECLARE vào T6_T7_time_travel_queries.sql và chạy, thấy cột Status đều PASS. Bước 6: thử DELETE thẳng bảng History của Native để thấy SQL Server báo lỗi; với Manual, mở giao tác, UPDATE bảng History thì sửa được, rồi ROLLBACK.
