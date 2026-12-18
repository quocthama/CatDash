---
name: cat-dash-walkthrough
description: Chạy walkthrough tự động các level trên World Map của Cat Dash (GCDAA) bằng AutoPlay qua MCP GMTool3, kiểm tra start/complete, stuck, lỗi gameplay/hiển thị và các form skin (Dash, UFO, Ball, Flying, Spider, Rocket, Jetpack), rồi xuất report từng level kèm % fail và artifact để share. Dùng skill này khi user nói walkthrough, chạy hết level, test tất cả level, test World Map, test lại level bị fail, test một world, check level bị stuck, hoặc có build Cat Dash mới cần quét level, kể cả khi họ không nhắc tên skill. Không dùng để test feature như Paw Trail, Nova Rush hay popup (dùng cat-dash-build-test).
---

# Cat Dash: walkthrough level World Map

AutoPlay của game tự chơi lần lượt từng level; script đọc trạng thái, chụp ảnh và lưu log; Claude xem ảnh, phân loại lỗi và xuất report. Cả World Map mất khoảng 1 giờ ở tốc độ x1 (70 level ở bản 2.0.76).

Trả lời và viết report bằng tiếng Việt.

## Chọn phạm vi

| User muốn | Làm |
|---|---|
| Quét cả World Map (mặc định) | Bước 1 → 6 |
| Một world hoặc vài level | Bước 1, rồi `retry.ps1 -Index ... -Times 1 -ShotFrom 0`, rồi bước 4 → 6 |
| Test lại level fail | Bước 1, rồi bước 3 → 6 |
| Chỉ làm lại report | Bước 5 → 6 |

Gọi skill là user đã đồng ý cho chạy AutoPlay, bật Unity log và đổi checkpoint của batch. Những thứ khác (cheat tiền, đổi config, đổi giờ, xóa data, tạo issue Jira) phải hỏi trước. Không dùng `autoplay-batch/ClearData`, vì lệnh này xóa mọi report cũ trên máy.

Nói trước với user một câu: lượt chạy có gửi event analytics và chiếm thiết bị, đừng chạm vào máy hay đóng app trong lúc chạy.

## Đường dẫn

`$S` là thư mục `scripts` của skill này. `$D` là thư mục kết quả `Report_Walkthrough_<version>` trong thư mục làm việc; nếu đã có thì thêm `_2`, `_3` để không ghi đè lượt cũ. Chạy script bằng:

`powershell -NoProfile -ExecutionPolicy Bypass -Command "& '<S>\run.ps1' -Dir '<D>'"`

Script tự đọc URL và token từ `~\.claude.json`. Không chép token vào file, câu lệnh hay report.

## Bước 1: Kiểm tra trước (chỉ đọc)

1. Nếu không thấy tool `gmtool3`, hoặc kết nối lỗi: nhờ user mở game, kiểm tra cùng mạng LAN/VPN và reconnect. Dừng ở đây.
2. Chạy `preflight.ps1 -Dir $D`. Script ghi `state.json` (trạng thái gốc để khôi phục), `worlds.csv` (mọi ô level) và in build, thiết bị, mode, tốc độ, số level, ô trống.
3. Đối chiếu build với build user yêu cầu. Sai build thì báo Blocked.
4. `mode` phải là World, `speed` phải là x1. Nếu khác, đổi bằng `gm_execute` `NextMode` / `NextSpeed`. Tốc độ cao làm kết quả kém tin cậy.
5. Đóng popup đang mở ở Home. Không bấm nút mua.

Nếu preflight báo không tìm thấy type hoặc path, build mới có thể đã đổi tên. Đọc `references/gmtool3.md` để dò lại.

## Bước 2: Chạy toàn bộ level

Chạy `run.ps1 -Dir $D` ở chế độ nền. Script tự bật log và AutoPlay Plan, chạy từ level đầu, và lưu liên tục vào `$D\raw`:
- `rows.jsonl`: kết quả từng level
- `samples.csv`: form, %, vị trí mỗi 2 giây
- `log.jsonl`: warning/error kèm index level
- `L###_*.jpg`: ảnh mỗi khoảng 8 giây

Kiểm tra sau 1–2 phút rằng `rows.jsonl` và ảnh đang tăng, rồi chờ thông báo hoàn tất. Trong lúc chờ có thể xem ảnh đã chụp.

Nếu app thoát hoặc batch treo giữa chừng, nhờ user mở lại game rồi chạy `run.ps1 -Dir $D -FromIndex <index kế tiếp>`. Kết quả cũ được giữ.

**Không gửi lệnh Stop khi level đang load**: việc này từng làm batch treo với NullReferenceException. `retry.ps1` đã xử lý đúng thời điểm, nên hãy dùng nó thay vì tự gửi Stop.

## Bước 3: Chạy lại level fail

AutoPlay fail chưa có nghĩa là level lỗi, vì chính bộ tính đường có thể sai. Với mỗi level fail:

1. `retry.ps1 -Dir $D -Index 23,25 -Times 2 -ShotFrom 4,84`: lặp lại để có tần suất. `ShotFrom` là % bắt đầu chụp dày, đặt thấp hơn chỗ chết khoảng 5%. Index bắt đầu từ 0, theo cột `idx` trong `worlds.csv`.
2. Vẫn fail cùng chỗ: thêm `-SwitchAt <% ngay trước chỗ chết>` để chuyển sang AutoPlay Predict. Chết ngay đầu level thì dùng `-SwitchAt 0`. Thắng được một lần là đủ chứng minh level qua được.
3. Xem ảnh và log quanh chỗ chết để tìm nguyên nhân: địa hình chặn thật, tutorial/booster bật lên, hay planner báo `NO ROUTE FOUND`.

Chạy lại một lần cả những level có hiện tượng hiển thị lạ, để ghi được tần suất x/y.

| Bằng chứng | Kết luận |
|---|---|
| Thắng mọi lượt | Pass |
| Có lượt fail, có lượt thắng | Fail bằng AutoPlay, level qua được; đề nghị test tay |
| Fail mọi lượt, cả Plan và Predict | Fail; kèm % và vật cản, đề nghị test tay trước khi log bug |
| Không có level hoặc không chạy được | Không test được; ghi lý do cụ thể |

Lượt ghi `valid: false` là lỗi điều khiển tool, không tính vào kết quả.

## Bước 4: Xem ảnh và log

1. `sheets.ps1 -Dir $D` ghép ảnh thành `raw\sheet_##.jpg`. Đọc hết các sheet. Tìm: mất background, mất sprite, mèo lọt ra ngoài, UI chồng nhau, mảng trắng/tím trơn, form sai hình, đứng yên một chỗ. Nghi ngờ thì mở ảnh gốc.
2. Đọc phần tóm tắt log mà `sheets.ps1` in ra. Tách exception trong gameplay khỏi log nhiễu lặp lại ở mọi level. `references/known-issues.md` có danh sách đã biết ở 2.0.76; dùng để so với build mới (còn / đã hết / mới), đừng chép lại mà không kiểm chứng.
3. Với ô trống, kiểm tra node trên map có bị ẩn không trước khi nói người chơi có thấy hay không.

Không thấy lỗi trên ảnh thì viết "không thấy lỗi trên ảnh đã chụp", vì ảnh chụp cách quãng.

## Bước 5: Khôi phục và xuất report

1. `restore.ps1 -Dir $D` trả Plan, Predict và Unity log về như ban đầu. Làm bước này kể cả khi lượt chạy bị dừng giữa chừng.
2. Viết `$D\findings.json` theo mẫu `assets/findings.example.json`: kết luận, phân tích level fail, vấn đề tìm thấy kèm tần suất và ảnh, giới hạn riêng của lượt này. Người đọc ngoài team cũng phải hiểu được.
3. `report.ps1 -Dir $D` tạo `artifact\index.html` và `Report_WorldMap.csv`. Số liệu tổng do script tính; đối chiếu với lời kết luận bạn viết.
4. Mở trang trong trình duyệt và xem một lần ở cỡ desktop và điện thoại.

## Bước 6: Giao kết quả

1. Publish `artifact\index.html` bằng `publish_files` của claude-artifacts (tiêu đề `Walkthrough World Map <version>`, icon `map`). Artifact để riêng tư; nhắc user tự bấm Share. Không có connector này thì gửi file HTML.
2. Gửi file CSV.
3. Trả lời ngắn: số Pass / Fail / Không test được, từng level fail kèm %, vấn đề cần Dev/PO xem, phần chưa test. Chỉ soạn bug report khi user muốn.
