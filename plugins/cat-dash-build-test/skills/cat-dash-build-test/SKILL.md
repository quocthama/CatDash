---
name: cat-dash-build-test
description: "Test build Cat Dash (GCDAA) qua MCP GMTool3 so với spec, hoặc chạy một test suite có sẵn (Google Sheet) trên thiết bị: lập checklist, chạy flow thật, đối chiếu state game, điền Pass/Fail/Not run kèm bằng chứng và soạn bug report. Dùng khi user nói test build, chạy test suite, verify bug, double check bug, regression cho feature Cat Dash (IAP pack, popup Home, Paw Trail, Nova Rush, Dash Duels, SI, League...). Không dùng để quét level trên World Map (dùng cat-dash-walkthrough)."
---

# Cat Dash – Test build qua GMTool3

Bản này bổ sung các bước bắt buộc rút ra từ đợt test IAP Christmas Pack (17/12/2026): 7 bug bị sót ở lần chạy đầu và chỉ lộ ra khi double check. Xem `references/bai-hoc-christmas-pack.md` để biết từng bug bị sót vì sao.

## Nguyên tắc
- Nguồn spec: `cat_dash_feature_logic.md` trong thư mục dự án. Build mới hơn spec hoặc feature chưa có trong doc → đề nghị chạy `cat-dash-spec-digest` trước.
- Đọc trước, sửa sau. Cheat, đổi config, đổi giờ, xóa data chỉ làm khi user đồng ý (có thể đồng ý một lần cho cả suite; ghi rõ phạm vi được phép). Trước khi đổi, ghi lại state để khôi phục.
- **Mọi kết luận cần bằng chứng** (giá trị gmtool3 trước/sau, ảnh, log). Không có bằng chứng → "Chưa xác minh" hoặc Not run, **không ghi Pass**.
- **Không tự quy hành vi lạ cho cheat.** Icon mất, popup thừa, text trống, giá sai… luôn ghi lại thành một dòng riêng, rồi chạy lại trên save sạch bằng flow thật. Chỉ được kết luận "do cheat" khi đã chạy lại không có cheat mà hết lỗi.
- **Mỗi bất thường một dòng/bug riêng**, không gộp vào Notes của case khác.
- Không bao giờ ghi token Bearer vào file hay repo; không lặp lại token trong câu trả lời.
- Không mua thật: trước mỗi lần bấm CTA giá tiền, đọc `get IsIAPAlwaysSuccess` = True ngay trong cùng lượt; Store sheet ở chế độ mua thật thì không bấm.

## Bước 0: kiểm tra có tool gmtool3 không
Tìm bằng ToolSearch với từ khoá `gmtool3`.

Nếu không có tool: GMTool3 là MCP local chạy qua `npx mcp-remote` tới IP nội bộ (dạng `http://172.16.x.x:7357/mcp`), chỉ dùng được trong Claude Desktop trên máy cùng LAN/VPN.
1. `node -v` có version; `curl -i <url>/mcp` không timeout (401/405 là ổn).
2. Config: Windows `%APPDATA%\Claude\claude_desktop_config.json`, macOS `~/Library/Application Support/Claude/claude_desktop_config.json`; thêm `gmtool3` trong `mcpServers`, giữ server khác.
3. Quit hẳn Claude Desktop rồi mở lại; xem Settings > Developer. Log: `%APPDATA%\Claude\logs\mcp-server-gmtool3.log`.
4. Game phải đang chạy và thiết bị đang kết nối GMTool.
Nhắc một lần: token đã dán vào chat nên được rotate. Không có tool vẫn làm được Bước 1 và Bước 3.

## Bước 1: Phạm vi (test charter)
Suy ra từ yêu cầu; chỉ hỏi phần còn thiếu, gộp trong một lần AskUserQuestion:
- Build, thiết bị, OS, môi trường config.
- Loại test: Smoke / Feature mới / Regression / Verify bug fix / Chạy suite có sẵn.
- Feature, story, ticket, link suite.
- Trạng thái user và quyền: fresh install hay save có sẵn; được cheat gì (counter, ngày cài, danh sách đã mua, mua giả lập), được xóa data không. Đổi config luôn hỏi riêng.

## Bước 2: Entry check
Đọc và ghi: version; config feature (`*_enabled`, duration, giá, Firebase/Balancy); counter `song_start`, `song_end`, `star_earned`, `open_app`, `days_from_1st_open`; giờ và timezone; với feature IAP: danh sách đã mua, `IsIAPAlwaysSuccess`, cờ đã hiện của gói (vd `WorldPack.HasBeenShown`).
- Bật Unity log (`gm_unity_log enabled=true`) để có log `[HomeFeatures]` (Selected / Trimmed / Presented / Rejected + lý do / Backfilled).
- Build sai, config tắt hoặc khác spec → dừng, báo **Blocked**. Feature đang tắt thì mọi case liên quan là Blocked, không phải Pass.

## Bước 3: Thiết kế checklist / rà suite có sẵn
Mỗi case: ID · Feature · Loại · Priority · Precondition · Steps · Expected (dẫn mục spec) · Cách xác minh.

Kỹ thuật bắt buộc: Boundary, State transition, Decision table (pipeline popup), Time, Interruption, Integration (như spec doc).

**Khi chạy suite người khác viết:** trước khi chạy, đối chiếu suite với ma trận ở Bước 3b. Thiếu ô nào thì báo user và đề nghị thêm case (không tự sửa sheet khi chưa được đồng ý); ô thiếu đó vẫn phải chạy trong lượt khám phá ở Bước 4b.

### Bước 3b: Ma trận phủ bắt buộc
Áp cho mọi feature có popup, entry point hoặc IAP. Mỗi ô phải có ít nhất một case hoặc một lần chạy trong lượt khám phá.

1. **Giá trị config biên của UI**: với mỗi tham số hiển thị (duration, timer, giá, % giảm, text), chạy giá trị 0 / rỗng / vĩnh viễn / lớn nhất. Nhìn từng thành phần UI có bị trống, vỡ, hiện "00:00" hay không. *(bug timer rỗng khi duration = 0)*
2. **Đường vào × trạng thái "đã thấy"**: liệt kê mọi đường mở feature (popup tự động ở Home, icon Home, Skin Shop / OFFER, node trên map, Shop, sau khi mua gói khác). Với **mỗi** đường, chạy trên save **chưa từng thấy** feature: mở → đóng → về Home → kiểm icon/entry point và cờ state. *(bug mở từ Skin Shop rồi back ra không có icon)*
3. **Trạng thái user × chỗ hiển thị**: mỗi trạng thái trong bảng spec (A, B, C…, G1/G2/G3: đã mua gói nào) × mỗi chỗ hiển thị (popup, icon Home, Skin Shop, node, Shop). Kiểm **cả icon lẫn popup**, cả khi cờ "đã hiện" = false và = true. *(bug G1/G2/G3 không có icon)*
4. **Sau khi mua**: sau mỗi lần mua (giả lập), kiểm ngay: popup vừa đóng có tự đổi sang gói nâng cấp không, có gói giảm giá / gói khác bật lên không; rồi kiểm mọi chỗ bán (popup Home lượt sau, icon, Skin Shop OFFER, Shop). Gói đã sở hữu hoặc spec bảo không bán nữa thì không được chào lại ở bất kỳ đâu. *(bug mua No Ads basic vẫn chào Premium)*
5. **Trigger bằng flow thật**: đạt ngưỡng counter bằng thao tác thật (Play → Pause → Replay / World / thua / complete), trên user mới **không bỏ qua onboarding**. Cheat counter chỉ để làm nhanh, sau đó phải có ít nhất một lần chạy thật. Đọc lý do Rejected trong log: lý do không có trong spec (vd `TutorialIncomplete`) → ghi thành bug hoặc "Cần confirm PO". *(bug replay đủ 3 song_start không thấy gói)*
6. **Giới hạn popup mỗi lượt Home**: đếm popup **thật trên màn hình** (ảnh + log Presented), không chỉ đọc hàng đợi. Chạy ít nhất 3 lượt Home liên tiếp cho mỗi loại user: user mới có nhiều popup lần đầu (protect `first`/`unlock`), user cũ, lượt có > `maxPopupsPerHome` ứng viên. Tính cả popup bật ngoài hàng đợi (sau khi mua, Thank you, upsell). Có log `Backfilled` hoặc vượt trần do protect → ghi lại và đối chiếu spec. *(bug show thêm gói Christmas vượt limit)*
7. **Text và popup phụ**: mở mọi popup info / description / tooltip của feature, ở mọi trạng thái khóa (Battle Pass, ads, coin, OFFER, gói bật/tắt, đã mua). Text trống hoặc là key thô → Fail. *(bug popup info skin thiếu description)*
8. **Nâng cấp / dữ liệu cũ**: user đã mua gói cũ rồi update app. Mua giả lập chỉ thay được một phần; case này cần update thật, không làm được thì ghi Not run kèm lý do, không ghi Pass.

## Bước 4: Thực thi
Với mỗi case: đọc state trước → thao tác (ưu tiên thao tác tay thật qua `gm_tap_element`) → đọc state sau → so với expected → chụp ảnh.
- Bằng chứng: field, giá trị trước/sau, thời điểm, ảnh. Case Fail: chạy lại ít nhất 1 lần, ghi tần suất x/y.
- Case dùng cheat: ghi rõ trong Notes đã cheat gì.
- Case Pass phải có bằng chứng của **chính** expected đó (vd expected "icon hiện" thì phải có ảnh Home có icon), không suy từ case khác.

### Bước 4b: Lượt khám phá bắt buộc (sau khi chạy hết suite)
Không bỏ qua bước này kể cả khi suite đã Pass hết. Chạy trên **save sạch** (user mới, gói chưa từng hiện), bằng flow thật:
1. Đi qua ma trận Bước 3b, ưu tiên các ô suite chưa có case.
2. Ít nhất 3 lượt Home: mỗi lượt đếm popup thật, ghi thứ tự, đối chiếu log.
3. Mở từng đường vào feature rồi quay về Home, kiểm icon.
4. Mua giả lập từng SKU liên quan, kiểm Bước 3b mục 4.
5. Bấm thử mọi nút và popup phụ trong màn của feature.
Mỗi bất thường → một dòng/bug riêng, kèm ảnh.

## Bước 5: Báo cáo
Tóm tắt: build, thiết bị, phạm vi, số case theo kết quả, bug theo severity, các ô ma trận chưa phủ, rủi ro còn lại, khuyến nghị (chỉ là gợi ý).
Bảng: ID · Case · Priority · Mong đợi · Thực tế (bằng chứng) · Kết quả (Pass / Fail / Blocked / Not run / Cần confirm PO).
Thêm mục **"Bất thường ngoài suite"** liệt kê những gì lượt khám phá tìm ra.
Khi điền sheet: Fail kèm attachment (ảnh/video lên thư mục Drive user chỉ định); Not run ghi lý do.

**Cột kết quả theo version (quy ước của QA):**
- Mỗi version chạy một bộ 3 cột: `Status vX.Y.Z (build)` · `Handle vX.Y.Z (build)` · `Notes`. Ví dụ `Status v2.0.77 (202612171)`.
- `Handle` là dropdown `AI Test` (Claude chạy) / `QC Test` (QC tự test tay). Case mình chạy ghi `AI Test`; case QC đã điền sẵn thì giữ nguyên và ghi `QC Test`. Chỉ điền ở dòng có Status.
- Khi được nhờ chạy lại cho version mới: **clone thêm 3 cột mới** (chèn ngay sau bộ cột của version trước, copy format, dropdown và tô màu), đặt tiêu đề theo version và build mới. Không ghi đè cột của version cũ. Hỏi số build nếu user chưa đưa.

## Bước 6: Bug report
- Title: `[Feature] <hành vi sai> khi <điều kiện>`
- Build · Device · OS · Môi trường config
- Precondition (save mới hay cũ, đã mua gì, cờ đã hiện) · Steps
- Expected (dẫn mục spec) · Actual · Evidence · Frequency (x/y)
- Severity · Priority · Cheat đã dùng
Chỉ tạo issue Jira khi user đồng ý và đã xác nhận project/component; tìm issue trùng trước.

## Bước 7: Khôi phục máy
Trả lại `IsIAPAlwaysSuccess = false`, xóa danh sách đã mua giả lập và các cờ No Ads / Unlimited Hearts / UGC, trả counter và ngày cài về giá trị cũ. Báo user những gì không trả lại được (data đã xóa, world đã mở, skin đã mở khóa).

## Mẹo GMTool3 (tránh làm hỏng phiên test)
Xem `references/gmtool3-cat-dash.md`.

## Lưu trữ
- Kết quả muốn giữ → Google Sheet (mỗi build một cột kết quả).
- PO trả lời mục ⚠️ → cập nhật `cat_dash_feature_logic.md`.
- Bug đã xác nhận → thêm vào `references/bai-hoc-christmas-pack.md` (hoặc file bài học của feature tương ứng) để lần sau kiểm lại như regression.
