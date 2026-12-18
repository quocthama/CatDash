---
name: run-suite
description: "Run Suite: chạy một test suite tính năng Cat Dash (Google Sheet) trên thiết bị qua MCP GMTool3, điền Status / Handle / Notes theo version và đính kèm bằng chứng cho case Fail. Khi gọi, hỏi link test suite và chế độ chạy (full hoặc chỉ verify các case Fail). Dùng khi user nói run suite, chạy test suite, chạy lại suite, verify lại case fail, retest bản build mới theo sheet."
---

# Run Suite – chạy test suite Cat Dash theo sheet

Gom quy trình đã dùng cho suite IAP Christmas Pack (17–18/12/2026), gồm các bài học từ 7 bug bị sót ở lần chạy đầu. Chi tiết bài học: `references/bai-hoc.md`. Mẹo GMTool3: `references/gmtool3.md`.

## Bước 0: Hỏi đầu vào (luôn làm trước tiên)

1. **Link test suite.** Nếu lời gọi chưa có link Google Sheet, hỏi đúng một câu trong chat: "Gửi giúp mình link test suite của tính năng cần chạy nhé." Rồi dừng, chờ user gửi. Không đoán file.
2. **Chế độ chạy.** Khi đã có link, hỏi bằng AskUserQuestion (gộp các câu còn thiếu vào một lần hỏi):
   - Chế độ: **Run full** (chạy toàn bộ test case trong suite) / **Verify Fail** (chỉ chạy lại các case đang Fail ở bộ cột kết quả mới nhất).
   - Build đang test: version và số build (vd `v2.0.78 (202612201)`), nếu user chưa nói. Đọc từ GMTool3 được thì điền sẵn làm lựa chọn đầu.
   - Quyền: cheat counter / ngày cài / danh sách đã mua, mua giả lập (`IsIAPAlwaysSuccess`), xóa data khi cần. Đổi config luôn hỏi riêng từng lần, không gộp ở đây.
   - Phạm vi bỏ qua (vd "bỏ US0"), nếu có.

## Bước 1: Đọc suite

Dùng connector Google Sheets (đọc skill `google-workspace` trước lần ghi đầu tiên).
- `get_spreadsheet` với `fields: ["sheets.properties"]` để lấy tên tab và `sheetId`. Tab case thường là `Test cases`; tab `Summary` có link spec và version trang.
- Đọc header (dòng 1) và cột ID. Một case có thể chiếm nhiều dòng (mỗi dòng một expected); Status chỉ ở dòng có expected tương ứng.
- Tìm **bộ cột kết quả mới nhất**: các tiêu đề dạng `Status vX.Y.Z (build)`, `Handle vX.Y.Z (build)`, `Notes` nằm cạnh nhau; bộ ở bên phải nhất là mới nhất. Sheet cũ chỉ có `Status` / `Notes` trơn thì coi đó là bộ đầu tiên.
- Đọc spec gốc (link ở Summary, Confluence) và `cat_dash_feature_logic.md` để biết expected đúng. Spec mới hơn suite thì ghi lại chỗ lệch.

## Bước 2: Chuẩn bị bộ cột cho version đang test

Quy ước: mỗi version một bộ 3 cột `Status vX.Y.Z (build)` · `Handle vX.Y.Z (build)` · `Notes`.
- **Build mới (chưa có bộ cột):** chèn 3 cột ngay sau bộ mới nhất (`insertDimension`, `inheritFromBefore: true`), copy format và dropdown từ bộ cũ (`copyPaste` với `PASTE_FORMAT` và `PASTE_DATA_VALIDATION`), đặt tiêu đề mới. Dropdown Status: `Pass / Fail / Not run / N/A` (bộ cũ thiếu N/A thì thêm vào rule của cột mới); Handle: `AI Test / QC Test`. Kiểm conditional format (tô màu Pass/Fail/Not run/N/A, dòng tiêu đề US) đã phủ cột mới; chưa thì thêm range vào rule.
- **Cùng build đã có bộ cột:** hỏi user ghi tiếp vào bộ đó hay tạo bộ mới. Không ghi đè kết quả đã có khi chưa được đồng ý.
- Không bao giờ sửa hay xóa cột của version cũ.
- Sau khi chèn cột, đọc lại tab `Summary` và các công thức để chắc không có `#REF!`.

## Bước 3: Chọn case cần chạy

- **Run full:** mọi case trong suite trừ phạm vi user bảo bỏ qua. Trước khi chạy, đối chiếu suite với **ma trận phủ bắt buộc** (Bước 5). Ô nào suite thiếu case thì báo user và đề nghị thêm case (không tự thêm khi chưa được đồng ý); ô đó vẫn được chạy trong lượt khám phá.
- **Verify Fail:** chỉ các case có `Fail` ở bộ cột mới nhất. Với mỗi case, đọc Notes và attachment cũ để biết điều kiện tái hiện. Thêm các bug đã biết trong `references/bai-hoc.md` thuộc cùng tính năng làm regression.
- Liệt kê danh sách case sẽ chạy (số lượng, ID) cho user thấy trước khi bắt đầu.

## Bước 4: Entry check (GMTool3)

Tìm tool bằng ToolSearch từ khóa `gmtool3`. Không có tool hoặc mất kết nối thì báo user (chỉ dùng được trong Claude Desktop cùng LAN/VPN, game đang chạy) và dừng phần chạy máy.
Đọc và ghi lại: version build (so với build user nói, khác thì dừng và hỏi); config tính năng (enable, duration, giá…); counter `song_start`, `song_end`, `star_earned`, `open_app`, `days_from_1st_open`; danh sách đã mua, `IsIAPAlwaysSuccess`, cờ đã hiện của gói; giờ và timezone. Bật Unity log (`gm_unity_log enabled=true`) để có log `[HomeFeatures]`.
Tính năng đang tắt hoặc config khác spec: các case liên quan là **Blocked**, không phải Pass.

## Bước 5: Chạy case

Nguyên tắc:
- **Bằng chứng cho đúng expected đó** (giá trị trước/sau, ảnh, log). Không có bằng chứng thì Not run hoặc "Chưa xác minh", không ghi Pass. Không suy Pass từ case khác.
- **Ưu tiên flow thật** (`gm_tap_element`: Play → Pause → Replay / World / thua / complete). Cheat chỉ để rút ngắn, và ghi rõ trong Notes đã cheat gì. Mỗi trigger theo counter phải có ít nhất một lần đạt bằng thao tác thật, trên user mới không bỏ onboarding.
- **Không tự quy bất thường cho cheat.** Icon mất, popup thừa, text trống, giá sai… ghi thành dòng/bug riêng rồi chạy lại trên save sạch. Chỉ kết luận "do cheat" khi chạy lại không cheat mà hết lỗi.
- **Không mua thật.** Đọc `get IsIAPAlwaysSuccess` = True ngay trước mỗi lần bấm CTA giá tiền; Store sheet mua thật thì không bấm.
- Case Fail: chạy lại ít nhất 1 lần, ghi tần suất x/y.

Ma trận phủ bắt buộc (Run full: phủ hết; Verify Fail: phủ các ô liên quan tới case Fail):
1. **Config biên của UI:** duration / timer / giá / text ở 0, rỗng, vĩnh viễn, lớn nhất; nhìn từng thành phần UI.
2. **Đường vào × trạng thái "đã thấy":** mỗi đường mở tính năng (popup tự động, icon Home, Skin Shop / OFFER, node map, Shop, sau khi mua gói khác), chạy trên save chưa từng thấy; đóng → về Home → kiểm icon và cờ state.
3. **Trạng thái user × chỗ hiển thị:** mỗi trạng thái trong bảng spec × popup / icon / Skin Shop / node / Shop; kiểm cả icon lẫn popup, cờ "đã hiện" false và true.
4. **Sau khi mua:** kiểm ngay popup vừa đóng có đổi sang gói khác, gói giảm giá hay upsell bật lên không; rồi mọi chỗ bán ở lượt Home sau.
5. **Trigger bằng flow thật:** đọc lý do `Rejected` trong log; lý do không có trong spec (vd `TutorialIncomplete`) → bug hoặc "Cần confirm PO".
6. **Giới hạn popup mỗi lượt Home:** đếm popup thật trên màn hình (ảnh + log `Presented`), ít nhất 3 lượt liên tiếp cho mỗi loại user (mới nhiều popup lần đầu, cũ, lượt có nhiều hơn `maxPopupsPerHome` ứng viên). Tính cả popup bật ngoài hàng đợi. Có `Backfilled` hoặc vượt trần do protect → ghi lại.
7. **Text và popup phụ:** mở mọi popup info / description / tooltip ở mọi trạng thái khóa; text trống hoặc key thô là Fail.
8. **Nâng cấp / dữ liệu cũ:** user mua gói cũ rồi update app cần update thật; không làm được thì Not run kèm lý do.

**Lượt khám phá (chỉ Run full, bắt buộc kể cả khi suite Pass hết):** trên save sạch, chạy các ô ma trận suite chưa có case, 3 lượt Home đếm popup, mở từng đường vào rồi về Home, mua giả lập từng SKU liên quan, bấm thử mọi nút và popup phụ. Mỗi bất thường một dòng riêng kèm ảnh.

## Bước 6: Điền sheet

Ghi vào bộ cột của version đang test:
- **Status:** `Pass` / `Fail` / `Not run` / `N/A` (hoặc Blocked ghi Not run + lý do "Blocked: …" nếu dropdown không có Blocked). `N/A` chỉ dùng khi case không áp dụng cho build/spec đang test, ghi lý do trong Notes; không dùng N/A thay cho "chưa chạy được". Chỉ ở dòng có expected.
- **Ô gộp:** Status / Notes của một case thường gộp nhiều dòng; giá trị ghi vào dòng phụ bị bỏ. Đọc `sheets.merges` trước, ghi một kết quả gộp cho cả case ở dòng đầu.
- **Handle:** `AI Test` cho mọi dòng mình chạy. Dòng QC đã tự điền thì giữ nguyên và ghi `QC Test`.
- **Notes:** thực tế quan sát (ngắn, có số liệu), cheat đã dùng, tần suất x/y với Fail, lý do với Not run.
- **Verify Fail:** chỉ điền các case đã chạy lại; ghi Notes "Verify fail từ <version cũ>: đã fix" hoặc "vẫn lỗi" kèm bằng chứng mới. Các case không chạy lại để trống, không chép kết quả cũ.
- **Attachment cho Fail:** ảnh/video đưa lên thư mục Drive user chỉ định (hỏi nếu chưa biết; thường có trong lần chạy trước), link trong Notes.
- Ghi theo từng khối liên tục bằng `update_values`, giá trị text, `null` cho ô bỏ qua. Đọc lại sau khi ghi.

## Bước 7: Khôi phục máy

Trả `IsIAPAlwaysSuccess = false`; xóa danh sách đã mua giả lập và cờ No Ads / Unlimited Hearts / UGC; trả counter, ngày cài về giá trị đã ghi ở Bước 4. Báo những gì không trả lại được (data đã xóa, world đã mở, skin đã mở khóa).

## Bước 8: Báo cáo

Tóm tắt cho user:
- Build, thiết bị, chế độ (Run full / Verify Fail), số case theo Pass / Fail / Not run / N/A / Blocked.
- Verify Fail: bảng case → đã fix / vẫn lỗi / không chạy được.
- **Bất thường ngoài suite** (lượt khám phá) và các ô ma trận suite chưa có case.
- Điểm cần confirm PO, rủi ro còn lại, cheat đã dùng, trạng thái máy sau khôi phục.
- Đề nghị (không tự làm): thêm case còn thiếu vào suite, soạn bug report hoặc tạo Jira (chỉ khi user đồng ý và đã xác nhận project).

Bug mới đã xác nhận → thêm vào `references/bai-hoc.md` để lần sau chạy như regression.
