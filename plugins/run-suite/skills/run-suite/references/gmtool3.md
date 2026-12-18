# Mẹo GMTool3 cho Cat Dash (build 2.0.77)

## Tránh kẹt phiên
- Bảng GM có thể chặn chạm: đọc `GameKit.GMTool3.GMTool.IsInputBlocked`; trước mỗi chuỗi chạm gọi `gm_invoke GameKit.GMTool3.GMTool Close`. Ưu tiên `gm_tap_element` theo path hơn chạm toạ độ.
- Không chạy `RestartGameAndClearData` rồi chơi tiếp trong cùng process: lỗi NullReference booster (`GP_UIIngame_BoosterPopup.RearrangeBoosterItems`) làm kẹt loading. Xóa data xong phải nhờ user kill và mở lại app.
- Chạm toạ độ ở góc trên phải (vd (0.96, 0.08)) mở bảng GM và chặn mọi chạm sau đó. Nút X góc trên phải luôn chạm bằng `gm_tap_element` theo path.
- `RestartGameAndClearData` + `SkipFTUE` (18/12): save kẹt FTUE, Play vào level 9999 trống và kẹt loading, không có lượt Home (homeIndex = 0). Không dùng cặp này để lấy save sạch; muốn save sạch thì nhờ user cài lại app và đi tutorial thật.
- `FinishLevel` có thể để lại lớp `GP_UIBoosterTutorial` chặn chạm; lượt popup Home đó không còn tự nhiên. Muốn đếm popup thì đi một lượt Home thật khác.
- Không ghi cùng một field quá 5 lần trong 30 giây (loop guard, vd cuộn danh sách bằng `horizontalNormalizedPosition`). Bị chặn thì dừng, không chạm toạ độ mù: lần trước chạm mù đã mở khóa skin và tiêu coin của save test.
- Kết quả `gm_execute get` không phải JSON, không dùng `expect` trên nó.

## Flow thật về Home
`//BtnPlay` → `//GP_UIPopupWorldLevelPlay_New(Clone)//BtnPlay` → chờ 5–8s → `//Button Pause` → `//ButtonGroup/Button Replay` hoặc `Button World` → `//GP_UIWinningStreak_LostStreak(Clone)//BtnConfirm` → chạm (0.5, 0.94) → chờ 8s.

## Đọc popup Home
- `gm_unity_log enabled=true`, rồi `gm_logs since=<seq> tag=": Selected" / ": Trimmed" / ": Presented" / "Rejected" / "Backfill"`.
- `game_home_feature_visits count=1` cho queue, trimmedByCap, overCapKeptBecauseProtected, rejected + lý do.
- Đóng popup: No Ads / Skin Bundle `//GP_UIBundleDetailSelection(Clone)/Control/Content/CloseButton`; VIP `//GP_UISubscription(Clone)/Control/ButtonClose`; Christmas chạm (0.5, 0.97); Skin Deal chạm (0.5, 0.93).

## IAP giả lập
- `set IsIAPAlwaysSuccess true`, đọc lại = True trước mỗi CTA. Tắt lại khi xong.
- Mua: `gm_invoke IAPService PurchaseProduct ["<sku>", null, null, "Home"]` hoặc bấm CTA trên popup thật (gần thực tế hơn).
- State: `/GP_Manager/GameInitializer/CampaignPopup:CampaignPopupManager.iapUserData` (reset: `purchased_NonConsumable_Product_Ids Clear`, `SetNoAds [false]`, `SetUnlimitedHearts [false]`, `_unlockUGC false`).
- Christmas Pack: `WorldPack.HasBeenShown`, `IsHomeIconAvailable`, `OwnsPackWorlds`, `GetHomeBlockReason()`, `GetStoreItemId()` (11967 christmaspack, 12102 regular, 12115 sale), `WorldPack.UserData.firstShownUtcSeconds` (0 = chưa thấy).
- Ghi thẳng state vào bộ nhớ không làm UI refresh: muốn kết luận về icon phải đi một lượt Home thật sau khi ghi.
- Counter: `game_user_counters_set {songStart, daysSinceInstall}`.
