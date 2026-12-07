---
name: cat-dash-build-test
description: Test build Cat Dash qua MCP GMTool3 so với spec: hỗ trợ kết nối GMTool3, lập test plan và checklist theo feature, đối chiếu state game, báo cáo Pass/Fail và soạn bug report.
---

# Cat Dash – Test build qua GMTool3

## Nguyên tắc
- Nguồn spec: Project doc `claude/cat_dash_feature_logic.md`. Ghi lại ngày tổng hợp spec trong doc. Nếu build mới hơn spec, hoặc feature cần test chưa có trong doc, đề nghị chạy `cat-dash-spec-digest` trước.
- Đọc trước, sửa sau. Mặc định chỉ đọc counter/state. Cheat, đổi config, đổi giờ thiết bị hay reset data chỉ làm khi user đồng ý từng lần. Trước khi đổi, ghi lại state hiện tại để có thể khôi phục.
- Mọi kết luận cần bằng chứng (giá trị gmtool3 trước/sau, ảnh, log). Không có bằng chứng thì ghi "Chưa xác minh", không ghi Pass.
- Không bao giờ ghi token Bearer vào file hay repo.

## Bước 0: kiểm tra có tool gmtool3 không
Tìm bằng ToolSearch với từ khoá `gmtool3`.

### Nếu KHÔNG có tool
GMTool3 là MCP local chạy qua `npx mcp-remote` tới IP nội bộ (dạng `http://172.16.x.x:7357/mcp`). Nó chỉ dùng được trong **Claude Desktop** trên máy cùng LAN/VPN; chat web/cloud không kết nối được và không sửa được config hộ user. Hướng dẫn ngắn:
1. `node -v` có version; `curl -i <url>/mcp` không timeout (401/405 là ổn).
2. Config: Windows `%APPDATA%\Claude\claude_desktop_config.json`, macOS `~/Library/Application Support/Claude/claude_desktop_config.json`; thêm `gmtool3` trong `mcpServers`, giữ server khác, chú ý dấu phẩy.
3. Quit hẳn Claude Desktop từ tray rồi mở lại; xem trạng thái ở Settings > Developer. Log: Windows `%APPDATA%\Claude\logs\mcp-server-gmtool3.log`, macOS `~/Library/Logs/Claude/mcp-server-gmtool3.log`.
4. Mở **chat mới trong Claude Desktop**; game phải đang chạy và thiết bị đang kết nối GMTool.

Nhắc một lần: token Bearer đã dán vào chat nên được rotate.
Nếu user dán lại cùng đoạn hướng dẫn, **không lặp lại toàn bộ**: hỏi bằng AskUserQuestion họ đang kẹt ở bước nào (chưa biết sửa config / Developer báo lỗi / không thấy tool / đang dùng web).
Không có tool vẫn làm được Bước 1 và Bước 3 (test plan + checklist); đề nghị làm luôn trong lúc chờ. Khi đó cột "Cách xác minh" ghi rõ user cần nhìn gì trên UI.

## Bước 1: Xác định phạm vi (test charter)
Suy ra từ yêu cầu trước; chỉ hỏi phần còn thiếu, gộp trong một lần AskUserQuestion:
- Build (version + build number), thiết bị, OS, môi trường config (dev/staging/prod).
- Loại test: Smoke / Feature mới / Regression / Verify bug fix (kèm ticket).
- Feature và phạm vi (story/ticket Jira nếu có).
- Trạng thái user: fresh install hay account có sẵn; có được dùng cheat / đổi giờ không.
Ghi các thông tin này làm phần đầu của test run.

## Bước 2: Entry check (nếu có gmtool3)
Đọc và ghi lại: version build; config đang bật của feature (`*_enabled`, tham số Firebase/Balancy liên quan); counter nền `song_start`, `song_end`, `star_earned`, `open_app`, `days_from_1st_open`; giờ và timezone thiết bị.
Nếu build sai, config tắt, hoặc config khác spec, dừng lại và báo **Blocked** kèm lý do thay vì test tiếp.

## Bước 3: Thiết kế checklist
Mỗi case gồm: ID · Feature · Loại (Positive / Negative / Boundary / State / Time / Interruption / Integration) · Priority (P0/P1/P2) · Precondition · Steps · Expected (dẫn mục spec) · Cách xác minh (field gmtool3 hoặc điểm nhìn trên UI).

Smoke P0 trước: feature hiện/ẩn theo config, trigger đúng ngưỡng, nhận thưởng cơ bản, không crash/kẹt flow.

Kỹ thuật bắt buộc:
- **Boundary:** test ngay dưới / đúng / ngay trên ngưỡng: counter trigger (song_end_2, ≥3, ≥4, star_earned ≥9/10/12…), paw base tại 300 và 600, quota, `maxPopupsPerHome` với 3/4/5 popup, capPerDay.
- **State transition:** EP Nova Rush (START / ĐANG THAM GIA / FAILED / FINISHED), Dash Duels (Start / Active / Hết entry), card SI (NEW / chơi dở / Completed), và các chuyển trạng thái không hợp lệ.
- **Decision table:** pipeline popup (enabled × sẵn sàng × ngưỡng × cap × luật show lại × protectMode × aging).
- **Time:** qua 00:00, 12:00pm (DD), 12:30pm (NR), 0h thứ Hai (League), hết mùa Paw Trail, đổi timezone.
- **Interruption:** kill app, offline → online, background, hết energy, OOH, Quit / Practice / Replay giữa bài.
- **Integration:** Paw Trail claim ở Home × popup cap; NR "bài mới" × DDA đổi levelid; paw từ SI; thứ tự màn sau complete (result → RW → League → NR).

Logic dễ sai cần phủ: Paw Trail (paw chỉ chốt khi qua main CP, first clear +50%, replay 30%, revive main vs mini CP, base/quota/penalty DDA, claim chỉ ở Home); Popup exposure (pipeline, cap, aging, protectMode, maxPopupsPerHome=4); Nova Rush; Dash Duels; Song Inventory; DDA levelid; League; Visual Progression.

Mỗi mục ⚠️ lệch giữa các doc liên quan đến feature → một case "Cần confirm PO", ghi cả hai giá trị và nguồn.

## Bước 4: Thực thi và đối chiếu
Với mỗi case: đọc state trước → user thao tác trên thiết bị (hoặc cheat nếu đã được đồng ý) → đọc state sau → so phần thay đổi với expected.
- Ghi bằng chứng: tên field, giá trị trước/sau, thời điểm.
- Case Fail: reproduce thêm ít nhất 1 lần, ghi tần suất (x/y).
- gmtool3 không đọc được field cần thì ghi "Cần xác minh thủ công" và nói rõ user cần nhìn gì.

## Bước 5: Báo cáo
Tóm tắt ở đầu: build, thiết bị, phạm vi, số case theo kết quả, bug theo severity, rủi ro còn lại, khuyến nghị (Go / Go có điều kiện / No-go). Khuyến nghị chỉ là gợi ý; quyết định thuộc QC lead / PO.

Bảng: ID · Case · Priority · Mong đợi (theo spec) · Thực tế (bằng chứng) · Kết quả.
Kết quả dùng một trong: Pass / Fail / Blocked / Not run / Cần confirm PO.

## Bước 6: Bug report
Với mỗi Fail, soạn bug theo mẫu:
- Title: `[Feature] <hành vi sai> khi <điều kiện>`
- Build · Device · OS · Môi trường config
- Precondition · Steps to reproduce
- Expected (dẫn mục spec) · Actual
- Evidence (giá trị gmtool3, ảnh, log) · Frequency (x/y)
- Severity (Critical / Major / Minor / Trivial) · Priority
Chỉ tạo issue Jira (Atlassian MCP) khi user đồng ý và đã xác nhận project/component; tìm issue trùng trước khi tạo.

## Lưu trữ
- Checklist hoặc kết quả muốn giữ / chia sẻ → artifact Sheets (sau list_types). Mỗi build một cột kết quả để so regression giữa các build.
- PO trả lời mục ⚠️ → cập nhật `claude/cat_dash_feature_logic.md` (đọc, sửa, ghi lại cả file).
- Feature có tracking → gợi ý chạy `cat-dash-tracking-review` và kiểm tra event fire trong lúc test.
