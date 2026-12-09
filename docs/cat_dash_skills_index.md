# Cat Dash – Danh mục skill (tạo ngày 07/12/2026)

Các yêu cầu lặp lại trong project CAT DASH_KAPU đã được đóng gói thành skill. Nguồn sự thật chung: `claude/cat_dash_feature_logic.md`.

| Skill | Dùng khi | Đầu vào | Đầu ra |
|---|---|---|---|
| `cat-dash-spec-digest` | Tổng hợp / cập nhật logic tính năng từ Confluence space GS | Link trang GCDAA hoặc tên feature | Cập nhật `cat_dash_feature_logic.md` + danh sách ⚠️ lệch giữa các doc |
| `cat-dash-tracking-test` (trước là `cat-dash-tracking-review`) | Review + test event tracking của một feature | Link sheet tracking, link test suite General | Danh sách WARNING; cột Status/Notes trong suite; report dạng artifact |
| `cat-dash-build-test` | Test build qua MCP GMTool3: test plan, checklist, đối chiếu state, bug report | Build, thiết bị/OS, loại test (Smoke/Feature/Regression/Verify fix), feature, trạng thái user, có được cheat không | Hướng dẫn kết nối (nếu chưa có tool) / test charter + checklist có Priority / bảng kết quả Pass-Fail-Blocked-Not run-Cần confirm PO + tóm tắt Go/No-go / bug report |
| `cat-dash-git-sync` | Push thư mục CAT DASH lên GitHub `quocthama/CatDash` | Phạm vi push | Commit tài liệu + ảnh; bỏ video, `Tool/`, secret |

## Workflow `cat-dash-build-test` (cập nhật 07/12/2026)
0. Kiểm tra tool gmtool3. Nếu chưa có thì hướng dẫn kết nối, trong lúc chờ vẫn lập test plan và checklist (xác minh qua UI).
1. **Test charter:** build, thiết bị/OS, môi trường config, loại test, feature/ticket, fresh install hay account có sẵn, quyền cheat/đổi giờ.
2. **Entry check:** đọc version, config đang bật, counter nền, giờ/timezone; sai thì báo Blocked.
3. **Checklist:** ID · Feature · Loại · Priority · Precondition · Steps · Expected (dẫn spec) · Cách xác minh. Chạy Smoke P0 trước. Kỹ thuật bắt buộc: boundary, state transition, decision table (popup pipeline), time (00:00 / 12:00 / 12:30 / 0h thứ Hai / hết mùa), interruption, integration. Mỗi mục ⚠️ thành một case "Cần confirm PO".
4. **Thực thi:** đọc state trước → thao tác → đọc state sau → so phần thay đổi; Fail thì reproduce, ghi tần suất x/y.
5. **Báo cáo:** tóm tắt + khuyến nghị Go / Go có điều kiện / No-go (quyết định thuộc QC lead/PO); kết quả: Pass / Fail / Blocked / Not run / Cần confirm PO.
6. **Bug report:** Title `[Feature] <hành vi sai> khi <điều kiện>`, build/device/OS, steps, expected/actual, evidence, frequency, severity, priority. Chỉ tạo Jira khi user đồng ý; tìm issue trùng trước.
- Nguyên tắc: không có bằng chứng thì không ghi Pass; chỉ đọc là mặc định, ghi lại state trước khi cheat; spec cũ hơn build thì chạy `cat-dash-spec-digest` trước.
- Lưu trữ: Sheets, mỗi build một cột kết quả để so regression; câu trả lời của PO cập nhật vào `cat_dash_feature_logic.md`.

## Workflow `cat-dash-tracking-test` (cập nhật 09/12/2026, đổi tên từ `cat-dash-tracking-review`)
1. Đọc sheet (`get_spreadsheet`, `get_values` tab feature + Monetize_Ad + user attributes), lập danh sách event.
2. Nhóm 1 mâu thuẫn · 2 thiếu param · 3 thiếu event · 5 lệch spec · 6 lỗi nhỏ → report **WARNING**.
3. Nhóm 4 trigger logic – luật đã chốt (sheet khác luật → WARNING):
   - Event result chỉ bắn khi complete màn, hoặc hết heart và hiện popup Level Failed; Quit / Pause về Home không bắn.
   - Revive main CP: chơi lại từ vị trí xa hơn revive mini CP; param phải phân biệt được.
   - Hoàn thành / hết mùa: chỉ event của tính năng đó ngừng bắn.
   - Đạt nhiều milestone trong một lần chơi: mỗi milestone một event riêng.
   - Bỏ qua: qua 00:00 / ngày active, DDA đổi levelid, offline queue.
4. Kết quả review: WARNING gồm nhóm · tab/dòng · event/param · vấn đề · đề xuất sửa. Hỏi ghi "QA Review" vào tab gốc hay tab riêng; không sửa nội dung gốc khi chưa được đồng ý.
5. **Test suite General:** chạy các case được yêu cầu → điền cột `Status` (Pass / Fail / Blocked / Not run; không bằng chứng thì không Pass) → ghi đầy đủ case Fail (và lý do Blocked) ở cột `Notes`. Chỉ ghi 2 cột này. Case Fail: đủ 2 attachment, (a) ảnh chụp Firebase DebugView thấy rõ event/param sai `<Bug_ID>_<build>.png` (chụp ngay sau khi reproduce vì DebugView chỉ giữ 30 phút) và (b) đoạn log `<Bug_ID>_<build>_logcat.txt` (dòng sai đánh dấu `>>`, đã xóa device ID / user ID). Upload lên folder Drive Attachment, dán 2 link (`DebugView:` / `Logcat:`) ở đầu ô `Notes`. Sheet tracking (4B) dùng cùng quy tắc, tên `<tab>_<event>_<build>`.
6. **Report:** tóm tắt phạm vi, số case theo status, danh sách Fail, Blocked/Not run, WARNING chính, rủi ro / việc cần confirm → xuất dạng artifact (private, gửi link).

## Quy ước chung
- Viết tiếng Việt; giữ nguyên tên config key và text UI tiếng Anh.
- Không ghi token / API key (GMTool3 Bearer, `google-services-desktop.json`) vào file hay repo.
- Không sửa nội dung gốc (sheet, spec) khi chưa được đồng ý.

## Việc còn treo (từ các chat trước)
- Push GitHub: ĐÃ XONG 07/12/2026 – commit `a610d40` trên `main` (tài liệu + ảnh; video, `Tool/`, secret bị loại). Video chỉ đưa lên nếu cần, qua Git LFS.
- Skill `cat-dash-tracking-test` (đổi tên từ `cat-dash-tracking-review` 09/12/2026, thêm bước test suite + report): cần cập nhật bản skill trên claude.ai theo `skills/cat-dash-tracking-test/SKILL.md`.
- GMTool3: chạy được qua HTTP trực tiếp khi token MCP trong config bị revoke (09/12/2026). Firebase DebugView chưa nhận event: cần `adb shell setprop debug.firebase.analytics.app com.musicgame.catdashgame` trên máy cắm điện thoại.
- Chạy thử `cat-dash-tracking-test` với Paw Trail 09/12/2026: Pass 14 · Fail 3 (#1.7, #2.2, #3.2) · Blocked 1 (#1.1 DebugView) · Not run 8 · N/A 4.
- Chạy lại v2.0.74i_v2 (09/12/2026): suite General Pass 15 · Fail 3 (#1.7, #2.2, #3.2) · Not run 8 · N/A 4; tab Copy of Paw Trail 86 Pass · 5 Fail. Report trong `Attachment_v2.0.74i_v2/`. Attachment hiện là ảnh render log, chưa có ảnh DebugView + `logcat.txt` theo quy tắc mới.
- Skill `cat-dash-tracking-test` (09/12/2026): attachment case Fail đổi sang ảnh Firebase DebugView + `logcat.txt`; cần cập nhật bản trên claude.ai.
- Sheet Paw Trail: chờ chọn ghi "QA Review" vào tab gốc hay tab riêng.
- Skill `cat-dash-build-test`: đã đề xuất bản cập nhật workflow QC (07/12/2026); chạy thử lần đầu với Paw Trail build 74a khi có GMTool3.
