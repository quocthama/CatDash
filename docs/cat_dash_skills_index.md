# Cat Dash – Danh mục skill (tạo ngày 07/12/2026)

Các yêu cầu lặp lại trong project CAT DASH_KAPU đã được đóng gói thành skill. Nguồn sự thật chung: `claude/cat_dash_feature_logic.md`.

| Skill | Dùng khi | Đầu vào | Đầu ra |
|---|---|---|---|
| `cat-dash-spec-digest` | Tổng hợp / cập nhật logic tính năng từ Confluence space GS | Link trang GCDAA hoặc tên feature | Cập nhật `cat_dash_feature_logic.md` + danh sách ⚠️ lệch giữa các doc |
| `cat-dash-tracking-review` | Review sheet event tracking của một feature | Link Google Sheet | Danh sách WARNING (mâu thuẫn, thiếu param/event, sai luật trigger đã chốt, lệch spec, lỗi nhỏ); tuỳ chọn cột "QA Review" |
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

## Workflow `cat-dash-tracking-review` (cập nhật 07/12/2026)
1. Đọc sheet (`get_spreadsheet`, `get_values` tab feature + Monetize_Ad + user attributes), lập danh sách event.
2. Nhóm 1 mâu thuẫn · 2 thiếu param · 3 thiếu event · 5 lệch spec · 6 lỗi nhỏ → report **WARNING**.
3. Nhóm 4 trigger logic – luật đã chốt (sheet khác luật → WARNING):
   - Event result chỉ bắn khi complete màn, hoặc hết heart và hiện popup Level Failed; Quit / Pause về Home không bắn.
   - Revive main CP: chơi lại từ vị trí xa hơn revive mini CP; param phải phân biệt được.
   - Hoàn thành / hết mùa: chỉ event của tính năng đó ngừng bắn.
   - Đạt nhiều milestone trong một lần chơi: mỗi milestone một event riêng.
   - Bỏ qua: qua 00:00 / ngày active, DDA đổi levelid, offline queue.
4. Đầu ra: WARNING gồm nhóm · tab/dòng · event/param · vấn đề · đề xuất sửa. Hỏi ghi "QA Review" vào tab gốc hay tab riêng; không sửa nội dung gốc khi chưa được đồng ý.

## Quy ước chung
- Viết tiếng Việt; giữ nguyên tên config key và text UI tiếng Anh.
- Không ghi token / API key (GMTool3 Bearer, `google-services-desktop.json`) vào file hay repo.
- Không sửa nội dung gốc (sheet, spec) khi chưa được đồng ý.

## Việc còn treo (từ các chat trước)
- Push GitHub: ĐÃ XONG 07/12/2026 – commit `a610d40` trên `main` (tài liệu + ảnh; video, `Tool/`, secret bị loại). Video chỉ đưa lên nếu cần, qua Git LFS.
- Skill `cat-dash-tracking-review`: đã cập nhật luật review (07/12/2026), commit `f52db5f`; cần cập nhật bản skill trên claude.ai theo `skills/cat-dash-tracking-review/SKILL.md`.
- GMTool3: chưa kết nối được; cần chạy trong Claude Desktop trên LAN/VPN.
- Sheet Paw Trail: chờ chọn ghi "QA Review" vào tab gốc hay tab riêng.
- Skill `cat-dash-build-test`: đã đề xuất bản cập nhật workflow QC (07/12/2026); chạy thử lần đầu với Paw Trail build 74a khi có GMTool3.
