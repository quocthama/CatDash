# Bài học: IAP Christmas Pack (build 2.0.77, 17/12/2026)

Lần chạy suite đầu: 80 Pass / 9 Fail / 43 Not run nhưng sót 7 bug user báo. Double check trên máy cho kết quả dưới đây. Mỗi lần test lại feature IAP / popup Home, kiểm lại cả 7 dòng này như regression.

| # | Bug | Kết quả double check | Vì sao lần đầu sót | Cách bắt (mục ma trận Bước 3b) |
|---|---|---|---|---|
| 1 | Tag timer rỗng khi duration = 0 | Tái hiện (popup từ icon Home và Skin Shop) | Đã thấy trên ảnh nhưng không ghi thành bug riêng | Mục 1: chạy giá trị config biên, nhìn từng thành phần UI |
| 2 | Popup info skin thiếu description | Chưa tái hiện (~35 mèo REWARD có mô tả) | Không có case; chưa mở popup phụ | Mục 7: mở mọi popup info ở mọi trạng thái khóa, cả khi gói bật/tắt |
| 3 | Mở pack từ Skin Shop, back ra Home không có entry point | Tái hiện 2/2 trên save chưa từng thấy gói | Chỉ kiểm icon trên save gói đã hiện | Mục 2: mỗi đường vào × save chưa từng thấy |
| 4 | Mua No Ads basic xong vẫn chào No Ads Premium | Tái hiện 1/1: popup đổi ngay sang Premium 299.000đ | Chỉ kiểm lượt Home sau, không nhìn popup ngay sau khi mua | Mục 4: kiểm ngay sau mua và mọi chỗ bán |
| 5 | Replay đủ 3 song_start, về Home không có No Ads và Christmas | Tái hiện 2/2; log `Rejected: Feature:TutorialIncomplete` tới khi xong tutorial Skin Shop/Songs | Dùng cheat song_start + SkipFTUE thay cho Replay thật trên user mới | Mục 5: flow thật, không bỏ onboarding, đọc lý do Rejected |
| 6 | Gói Christmas show vượt limit popup | Chưa tái hiện (6 lượt Home đều ≤ 4, gói bị Trimmed đúng) | Chỉ đọc hàng đợi, không đếm popup thật; có log `Backfilled` không giải thích | Mục 6: đếm popup thật ≥ 3 lượt/loại user, ghi `Backfilled` |
| 7 | G1/G2/G3 (đã mua world6.special / world6 / world6 + noads) không có entry point ngoài Home | Tái hiện: không có icon khi gói chưa từng hiện; icon chỉ có sau khi popup tự hiện | Kết luận "do cheat" khi thấy icon mất | Mục 3 và 8: trạng thái × icon, cờ đã hiện false/true; user update thật |

Nguyên nhân chung bug 3 và 7: icon Home chỉ bật khi gói được ghi nhận "đã hiện" (`WorldPack.HasBeenShown`), mà mở từ Skin Shop không ghi nhận. User cũ update lên mà popup đầu tiên bị cắt do limit sẽ không có icon.

Cần confirm PO: bug 5 (chặn IAP tới khi xong tutorial ở Home là chủ ý hay lỗi), bug 4 (có được upsell Premium ngay sau khi mua Basic không).
