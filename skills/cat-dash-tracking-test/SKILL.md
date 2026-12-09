---
name: "cat-dash-tracking-test"
description: "Review và test event tracking của một tính năng Cat Dash (Google Sheets) so với spec: báo WARNING mâu thuẫn / thiếu event-param / sai trigger, chạy test suite General (điền Status, Notes) và xuất report dạng artifact."
---

# Cat Dash – Review & test event tracking

## Đầu vào
- Link Google Sheet tracking (ví dụ sheet có tab `Paw_Trail`, `Monetize_Ad`).
- Test suite **General**: [Event tracking _Testsuite](https://docs.google.com/spreadsheets/d/1hITnZwfX7ag2XnI2MrPXZorH0xtg5Kl1VPpKXZMs-tA/edit?gid=0#gid=0) (spreadsheetId `1hITnZwfX7ag2XnI2MrPXZorH0xtg5Kl1VPpKXZMs-tA`, tab `Sheet1`).
  - Cột: A `No.` · B `FEATURES` · C `#Bug_ID` · D `TEST DESCRIPTIONS` · E `EXPECTATION` · F `STATUS <build>` (ví dụ `STATUS v2.0.74i`) · G `NOTES`.
  - 6 nhóm case (case ID ở cột C): 1 GENERAL (#1.x) · 2 NEGATIVE CASES (#2.x) · 3 FORMAT & DATA TYPE (#3.x) · 4 COMMON PARAM & USER PROPERTY (#4.x) · 5 LIFECYCLE & ENVIRONMENT (#5.x) · 6 MONETIZATION (#6.x). Tên nhóm chỉ ghi ở dòng đầu của nhóm.
  - Tool xác minh ghi trong cột EXPECTATION: Firebase DebugView, log local (logcat / Xcode console / Unity log).
- Spec: Project doc `claude/cat_dash_feature_logic.md`. Nếu feature chưa có trong doc hoặc doc cũ, dùng skill cat-dash-spec-digest để cập nhật trước, hoặc đọc trang Confluence gốc.
- Trước khi ghi vào Google Sheet, đọc skill google-workspace.

## Quy trình

### Bước 1: Đọc sheet tracking
Tab cần đọc lấy từ link sheet tracking user đính kèm khi yêu cầu run skill:
- Link có `gid=<số>` → dùng `get_spreadsheet` để map `gid` sang tên tab, chỉ đọc tab đó (`get_values`).
- User nêu thêm tên tab (ví dụ "đọc thêm Monetize_Ad") → đọc thêm các tab đó.
- Link không có `gid` và user không nêu tab → `get_spreadsheet` liệt kê tab rồi hỏi user một lần cần đọc tab nào. Không tự chọn tab.

### Bước 2: Lập danh sách event
Tên, trigger logic, param, note.

### Bước 3: Review theo 6 nhóm
Nhóm 1, 2, 3, 5, 6: phát hiện gì thì **report thành WARNING** (không tự kết luận là lỗi, không hỏi lại user từng điểm).
1. **Mâu thuẫn trong sheet** → WARNING: cùng một chỉ số được track ở hai event (ví dụ multiply/first clear vừa ở `currency_earn` vừa ở `*_paw_earn`); param tính khác cơ sở (gốc vs đã multiply).
2. **Thiếu param để phân tích** → WARNING: first play vs replay (tỷ lệ nhận khác nhau), `level_type` (main/bonus/SI), `end_reason` (completed/timeout), `multiplier` và nguồn (ad/free), `claim_type` (manual/auto), chỉ số ngày (`active_day_index`), đơn vị của `reward_amount`.
3. **Thiếu event** → WARNING: mỗi popup/UI trong spec cần có show + action (go/close/stay/quit/refill); màn hình có nhiều nguồn mở thì cần `source`; popup cảnh báo mất tiến trình.
4. **Trigger logic: dùng các luật đã chốt bên dưới** để kiểm tra sheet. Sheet làm khác luật → WARNING kèm luật đúng. Không hỏi lại những điểm này.
   - **Event result:** chỉ bắn khi (a) complete màn chơi, hoặc (b) hết heart và hiện popup Level Failed. Quit / Pause về Home / thoát giữa chừng **không** bắn result.
   - **Revive main CP vs mini CP:** revive tại main checkpoint thì user chơi lại từ vị trí xa hơn so với revive tại mini checkpoint. Kiểm tra param revive/checkpoint phân biệt được hai loại này.
   - **Hoàn thành / hết mùa:** các event thuộc tính năng đó ngừng bắn; event của tính năng khác vẫn bắn bình thường.
   - **Một lần chơi đạt nhiều mốc:** mỗi milestone đạt được bắn **một event riêng**, không gộp nhiều mốc vào một event.
   - **Bỏ qua, không review, không nêu trong báo cáo:** qua 00:00 khi app đang mở / định nghĩa "ngày active"; DDA đổi levelid thì event dùng levelid nào; offline queue event với timestamp gốc.
5. **Lệch so với spec** → WARNING: logic có trong sheet mà spec không có (hoặc ngược lại), ghi rõ nguồn cần đối chiếu Confluence bản mới.
6. **Lỗi nhỏ** → WARNING: chính tả, thiếu mô tả ở cột Trigger Logic.

Kết quả bước 3: danh sách WARNING xếp theo ưu tiên (mâu thuẫn trước). Mỗi WARNING gồm: nhóm · tab/dòng · event/param cụ thể · vấn đề · đề xuất sửa (nhóm 4 thì dẫn luật đã chốt).
Hỏi user: ghi cột "QA Review" ngay trong tab gốc hay tạo tab riêng. **Không sửa nội dung gốc của sheet tracking** khi chưa được đồng ý.

### Bước 4: Chạy test suite General
1. **Launch test suite General:** đọc suite (`get_values` `Sheet1!A1:G`), xác định các case được yêu cầu run (theo nhóm / case ID user đưa ra; không rõ thì hỏi một lần). Với mỗi case: làm theo `TEST DESCRIPTIONS` trên build debug (user thao tác, hoặc qua GMTool3 nếu có), kiểm tra event bắn ra (tên, param, giá trị, thời điểm) bằng Firebase DebugView / log local / bằng chứng user gửi, so với `EXPECTATION`, sheet tracking của feature và các luật ở Bước 3.
2. **Fill cột `STATUS <build>`** cho từng case đã chạy: `Pass` / `Fail` / `Blocked` / `Not run`. Không có bằng chứng thì không ghi Pass.
   - Build đang test trùng build ở header cột F → ghi vào cột đó.
   - Build khác → hỏi user trước khi thêm cột mới `STATUS <build>` (giữ cột build cũ để so regression).
   - Chỉ ghi vào cột STATUS và `NOTES`, không sửa các cột khác của suite.
3. **Note đầy đủ case Fail ở cột `NOTES`:** event/param sai hoặc thiếu, giá trị expected vs actual, điều kiện reproduce, tần suất (x/y), bằng chứng (log, ảnh), link attachment (mục 4). Case `Blocked` cũng ghi lý do vào `NOTES`.
4. **Attachment cho case Fail:** mỗi case Fail phải có ít nhất 1 attachment.
   - Attachment là **hình ảnh** (`.png` / `.jpg`), không dùng file `.txt`: ảnh Firebase DebugView (event/param sai), ảnh màn hình thiết bị, ảnh chụp đoạn log local (logcat / Xcode console / Unity log) có phần event/param sai. Ảnh trên thiết bị do user chụp thì nhờ user gửi file.
   - Đặt tên theo Bug ID ở cột C: `<Bug_ID>_<build>.<ext>`, ví dụ `#1.3_v2.0.74i.png`. Nhiều ảnh cho cùng case thì thêm số thứ tự: `#1.3_v2.0.74i_1.png`, `#1.3_v2.0.74i_2.png`.
   - Upload vào folder Drive **Attachment**: https://drive.google.com/drive/folders/1Kvhv77WpT1lQHLArzbQTW8-XPDmR6aoP (folderId `1Kvhv77WpT1lQHLArzbQTW8-XPDmR6aoP`), bằng Drive connector `create_file` với `parentId` = folderId, `disableConversionToGoogleType: true`, nội dung file truyền qua file reference (không tự gõ base64).
   - Dán link file Drive vào cột `NOTES` của case đó.
   - Không đưa token, key hay dữ liệu cá nhân của user thật vào attachment (che trước khi upload nếu có).

### Bước 5: Report
1. **Sum up** toàn bộ status của các case được yêu cầu run thành một report ngắn gọn, đúng và đủ ý chính:
   - Phạm vi: feature, build, thiết bị/OS, sheet tracking + suite đã dùng, ngày test.
   - Số case theo status (Pass / Fail / Blocked / Not run) và tỷ lệ pass.
   - Danh sách case Fail: ID · event/param · expected vs actual · note chính · link attachment.
   - Case Blocked / Not run và lý do.
   - WARNING quan trọng từ Bước 3 (mâu thuẫn, thiếu event/param, sai luật trigger).
   - Rủi ro còn lại và việc cần confirm với PO/Dev.
2. **Xuất report dạng artifact** (claude-artifacts: đọc `guide` trước khi publish lần đầu trong session). Artifact mặc định private; gửi link cho user, không tự share.
