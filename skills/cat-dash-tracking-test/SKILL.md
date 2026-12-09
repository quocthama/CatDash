---
name: "cat-dash-tracking-test"
description: "Review và test event tracking của một tính năng Cat Dash (Google Sheets) so với spec: báo WARNING mâu thuẫn / thiếu event-param / sai trigger, chạy test suite General và test từng event trong sheet tracking đính kèm (điền Status, Notes), xuất report dạng artifact."
---

# Cat Dash – Review & test event tracking

## Đầu vào
- Link Google Sheet tracking, đính kèm ở mỗi lần yêu cầu run test (ví dụ sheet có tab `Paw_Trail`, `Monetize_Ad`). Sheet này vừa để review (Bước 3) vừa để test từng event (Bước 4B). Sheet có cột `Status` và `Notes`. Vị trí cột có thể khác nhau giữa các tab, nên xác định cột theo tên header.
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
Hỏi user: ghi cột "QA Review" ngay trong tab gốc hay tạo tab riêng. **Không sửa nội dung gốc của sheet tracking** khi chưa được đồng ý. Ngoại lệ duy nhất: được ghi vào cột `Status` và `Notes` khi chạy Bước 4B.

### Bước 4: Chạy test
Mỗi lần run test chạy **cả hai phần**: 4A suite General và 4B sheet tracking đính kèm. User chỉ yêu cầu một phần thì chỉ chạy phần đó.

#### 4A. Test suite General
1. **Launch test suite General:** đọc suite (`get_values` `Sheet1!A1:G`), xác định các case được yêu cầu run (theo nhóm / case ID user đưa ra; không rõ thì hỏi một lần). Với mỗi case: làm theo `TEST DESCRIPTIONS` trên build debug (user thao tác, hoặc qua GMTool3 nếu có), kiểm tra event bắn ra (tên, param, giá trị, thời điểm) bằng Firebase DebugView / log local / bằng chứng user gửi, so với `EXPECTATION`, sheet tracking của feature và các luật ở Bước 3.
2. **Fill cột `STATUS <build>`** cho từng case đã chạy: `Pass` / `Fail` / `Blocked` / `Not run`. Không có bằng chứng thì không ghi Pass.
   - Build đang test trùng build ở header cột F → ghi vào cột đó.
   - Build khác → hỏi user trước khi thêm cột mới `STATUS <build>` (giữ cột build cũ để so regression).
   - Chỉ ghi vào cột STATUS và `NOTES`, không sửa các cột khác của suite.
3. **Note đầy đủ case Fail ở cột `NOTES`:** event/param sai hoặc thiếu, giá trị expected vs actual, điều kiện reproduce, tần suất (x/y), bằng chứng (log, ảnh), link attachment (mục 4). Case `Blocked` cũng ghi lý do vào `NOTES`.
4. **Attachment cho case Fail:** mỗi case Fail phải có **đủ 2 loại** attachment:
   - **(a) Ảnh chụp Firebase DebugView** (`.png`): mở DebugView của build đang test (built-in browser), chọn đúng debug device, bấm vào event sai để mở panel param, chụp màn hình sao cho thấy rõ tên event, param và giá trị sai (và thời điểm trên timeline nếu lỗi về thứ tự / bắn thừa). Lỗi liên quan nhiều event (ví dụ bắn result mà không có start) thì chụp thêm ảnh timeline. Ảnh render từ text log **không** thay thế ảnh DebugView.
     - DebugView chỉ giữ event trong **30 phút gần nhất**: chụp ngay sau khi reproduce, không để dồn tới cuối buổi test. Event đã trôi khỏi cửa sổ thì reproduce lại rồi chụp. Không reproduce lại được thì ghi rõ ở `NOTES` là thiếu ảnh DebugView và lý do.
     - Trước khi test: bật debug mode cho thiết bị (Android `adb shell setprop debug.firebase.analytics.app <package>`, hoặc GM `set EnableFirebaseDebugView true`) và kiểm tra DebugView đã nhận device.
   - **(b) File `logcat.txt`**: đoạn log local (logcat / Xcode console / Unity log, qua `adb logcat` hoặc GMTool3 `gm_logs`) quanh thời điểm lỗi, gồm các dòng `[Analytics]` / AmaGDK JSON của event sai và event liên quan trước/sau. Đầu file ghi: case ID, build, thiết bị, thời điểm, bước reproduce; đánh dấu dòng sai bằng tiền tố `>>`. Lưu UTF-8.
   - Đặt tên theo Bug ID ở cột C: ảnh `<Bug_ID>_<build>.png` (ví dụ `#1.3_v2.0.74i.png`; nhiều ảnh thì `#1.3_v2.0.74i_1.png`, `_2.png`), log `<Bug_ID>_<build>_logcat.txt` (ví dụ `#1.3_v2.0.74i_logcat.txt`).
   - Upload vào folder Drive **Attachment**: https://drive.google.com/drive/folders/1Kvhv77WpT1lQHLArzbQTW8-XPDmR6aoP (folderId `1Kvhv77WpT1lQHLArzbQTW8-XPDmR6aoP`), bằng Drive connector `create_file` với `parentId` = folderId, `disableConversionToGoogleType: true`, nội dung file truyền qua file reference (không tự gõ base64). File reference không nhận đường dẫn có `#`: lưu file local với tên thay `#` bằng `case`, còn `title` trên Drive giữ đúng tên có `#`.
   - Dán link vào **đầu** ô `NOTES` của case đó, mỗi link một dòng: `DebugView: <link ảnh>` và `Logcat: <link txt>`, sau đó mới tới mô tả lỗi.
   - Không đưa token, key hay dữ liệu cá nhân của user thật vào attachment: xóa / che `ama_device_id`, advertising ID, `user_id`, email trong `logcat.txt`, và che các giá trị này nếu hiện trên ảnh DebugView (ví dụ panel User properties) trước khi upload.

#### 4B. Sheet event tracking đính kèm
1. **Xác định phạm vi:** test các tab đã đọc ở Bước 1. Tìm cột `Status` và `Notes` theo header của từng tab.
   - Tab không có cột `Status` / `Notes` → hỏi user, không tự thêm cột.
   - Header có ghi build (ví dụ `Status v2.0.74i`) mà khác build đang test → hỏi user trước khi thêm cột mới, giữ cột cũ.
   - Header không ghi build nhưng ô `Status` đã có giá trị từ lần test trước → hỏi user một lần: ghi đè hay thêm cột `Status <build>` mới.
2. **Test từng event:** tạo đúng điều kiện ở cột trigger logic của event (user thao tác, hoặc qua GMTool3 nếu có). Kiểm tra bằng Firebase DebugView / log local / bằng chứng user gửi:
   - event có bắn đúng thời điểm, đúng số lần không (mỗi milestone một event riêng, v.v.),
   - tên event, đủ param, giá trị và kiểu dữ liệu từng param khớp sheet,
   - không bắn trong các trường hợp không được bắn (theo luật đã chốt ở Bước 3, nhóm 4).
   Một event có nhiều trigger case thì test đủ từng case trước khi kết luận.
3. **Fill cột `Status`** trên đúng dòng của event: `Pass` / `Fail` / `Blocked` / `Not run`. Không có bằng chứng thì không ghi Pass. Event chia nhiều dòng (mỗi param một dòng) và dòng nào cũng có ô Status → đánh giá từng dòng param. Chỉ ghi vào `Status` và `Notes`, không sửa cột khác.
4. **Cột `Notes`:** áp dụng y như 4A mục 3–4: case Fail ghi đủ expected vs actual, điều kiện reproduce, tần suất (x/y), link attachment; case Blocked ghi lý do. Attachment gồm đủ 2 loại như 4A mục 4 (ảnh Firebase DebugView + `logcat.txt`), upload vào folder Drive **Attachment**, tên file `<tab>_<event_name>_<build>.png` và `<tab>_<event_name>_<build>_logcat.txt` (thêm `_1`, `_2` nếu nhiều ảnh), ví dụ `Paw_Trail_pt_paw_earn_v2.0.74i.png`, `Paw_Trail_pt_paw_earn_v2.0.74i_logcat.txt`. Nếu lỗi trùng với một case Fail ở 4A đã có attachment thì dùng lại link đó, không upload trùng.
5. WARNING ở Bước 3 chỉ là review tài liệu. Event chỉ được ghi Fail khi build thực tế bắn sai so với sheet. Build bắn đúng sheet nhưng sheet có WARNING thì ghi Pass và nhắc lại WARNING đó ở `Notes`.

### Bước 5: Report
1. **Sum up** toàn bộ status của các case được yêu cầu run thành một report ngắn gọn, đúng và đủ ý chính:
   - Phạm vi: feature, build, thiết bị/OS, sheet tracking + suite đã dùng, ngày test.
   - Số case theo status (Pass / Fail / Blocked / Not run) và tỷ lệ pass, **tách riêng** suite General (4A) và sheet tracking (4B, theo từng tab).
   - Danh sách case Fail: ID (4A) hoặc tab · event (4B) · event/param · expected vs actual · note chính · link attachment.
   - Case Blocked / Not run và lý do.
   - WARNING quan trọng từ Bước 3 (mâu thuẫn, thiếu event/param, sai luật trigger).
   - Rủi ro còn lại và việc cần confirm với PO/Dev.
2. **Xuất report dạng artifact** (claude-artifacts: đọc `guide` trước khi publish lần đầu trong session). Artifact mặc định private; gửi link cho user, không tự share.
