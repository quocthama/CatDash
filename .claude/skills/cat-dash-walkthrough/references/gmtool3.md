# GMTool3: các điểm truy cập đã dùng (kiểm chứng trên 2.0.76)

Đọc file này khi script báo không tìm thấy type/path, hoặc cần thao tác ngoài script.

## Batch AutoPlay
- Type tĩnh `AutoPlayBatch`, runner `AutoPlayBatchRunner`.
- Trạng thái: `AutoPlayBatchRunner.IsRunning`, `AutoPlayBatch._phase`, `AutoPlayBatch._report.nextIndex`, `.total`, `.rows[i]`.
- Row: levelId, levelName, outcome, speed, deathPercent, deathReason, realSeconds.
- Chọn level bắt đầu: `gm_invoke` `AutoPlayBatch.SaveCheckpoint(nextIndex, total)`, rồi `gm_execute autoplay-batch/Run`. `Run` luôn tiếp tục từ checkpoint còn lại.
- `autoplay-batch/Stop` dừng sau level hiện tại. Chỉ gửi khi level đã `playing`.
- Index batch bắt đầu từ 0 và bỏ qua ô có levelId rỗng.

## Bộ điều khiển
- `IsAutoPlayByPlan`: tính trước đường đi. Phải bật khi chạy batch; nếu tắt, mèo chết sớm và kết quả không có giá trị.
- `IsAutoPlayByPredict`: phương án thay thế để kiểm chứng level fail.
- Đọc/đổi bằng `gm_execute "get X"` / `"set X true"`.

## Dữ liệu level
- Danh sách world: `/GP_Manager/GameInitializer/LevelManager:LevelManager._worldSystemConfigAsset.items[w]`. `w = 0` là Tutorial. Đọc `.levels` với depth 2.
- Đang chơi: `game_mini_revive_run` (state, lives, pct, x), `game_invisible_support_state` (có `form=`), `game_convert_level_summary`.
- Node trên map: component `HomeUX_OneLevel` dưới `/Renderer/Woldmap_2D/WM_*/Levels`. Node `(off)` là bị ẩn.

## Log
- Game mặc định tắt Unity log; bật bằng `gm_unity_log`. Khởi động lại app thì log tắt lại.
- `gm_logs session=previous` đọc log của lần mở app trước, kể cả sau khi app thoát.
- Trang trả về quá lớn có `oversized: true`: giảm `limit` rồi gọi lại.

## Lỗi kết nối
- "Too many wrong tokens": chờ 35–40 giây. Nếu lặp lại, token đã đổi; nhờ user lấy hướng dẫn kết nối mới.
- IP trong URL thay đổi theo mạng của thiết bị.

## Dò lại khi build đổi tên
Dùng `gm_discover` với từ khóa `autoplay batch`, rồi `gm_find_types` và `gm_describe_type` (`include_private: true`). Cập nhật file này và script sau khi tìm ra.
