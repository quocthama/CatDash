# Bài học: IAP Christmas Pack (build 2.0.77, 17/12/2026)

Lần chạy suite đầu: 80 Pass / 9 Fail / 43 Not run nhưng sót 7 bug user báo. Double check trên máy cho kết quả dưới đây. Mỗi lần test lại feature IAP / popup Home, kiểm lại cả 7 dòng này như regression.

| # | Bug | Kết quả double check | Vì sao lần đầu sót | Cách bắt (mục ma trận Bước 3b) |
|---|---|---|---|---|
| 1 | Tag timer rỗng khi duration = 0 (Design chốt 18/12: gói không thời hạn, hiện tới khi user mua → Banner 1 không được có timer; thanh đỏ rỗng vẫn là lỗi. Case timer đếm ngược / hết hạn / đổi giờ là N/A) | Tái hiện (popup từ icon Home và Skin Shop) | Đã thấy trên ảnh nhưng không ghi thành bug riêng | Mục 1: chạy giá trị config biên, nhìn từng thành phần UI |
| 2 | Popup info skin thiếu description | Chưa tái hiện (~35 mèo REWARD có mô tả) | Không có case; chưa mở popup phụ | Mục 7: mở mọi popup info ở mọi trạng thái khóa, cả khi gói bật/tắt |
| 3 | Mở pack từ Skin Shop, back ra Home không có entry point | Tái hiện 2/2 trên save chưa từng thấy gói | Chỉ kiểm icon trên save gói đã hiện | Mục 2: mỗi đường vào × save chưa từng thấy |
| 4 | Mua No Ads basic xong vẫn chào No Ads Premium | Tái hiện 1/1: popup đổi ngay sang Premium 299.000đ | Chỉ kiểm lượt Home sau, không nhìn popup ngay sau khi mua | Mục 4: kiểm ngay sau mua và mọi chỗ bán |
| 5 | Replay đủ 3 song_start, về Home không có No Ads và Christmas | Tái hiện 2/2; log `Rejected: Feature:TutorialIncomplete` tới khi xong tutorial Skin Shop/Songs | Dùng cheat song_start + SkipFTUE thay cho Replay thật trên user mới | Mục 5: flow thật, không bỏ onboarding, đọc lý do Rejected |
| 6 | Gói Christmas show vượt limit popup | Chưa tái hiện (6 lượt Home đều ≤ 4, gói bị Trimmed đúng) | Chỉ đọc hàng đợi, không đếm popup thật; có log `Backfilled` không giải thích | Mục 6: đếm popup thật ≥ 3 lượt/loại user, ghi `Backfilled` |
| 7 | G1/G2/G3 (đã mua world6.special / world6 / world6 + noads) không có entry point ngoài Home | Tái hiện: không có icon khi gói chưa từng hiện; icon chỉ có sau khi popup tự hiện | Kết luận "do cheat" khi thấy icon mất | Mục 3 và 8: trạng thái × icon, cờ đã hiện false/true; user update thật |

Nguyên nhân chung bug 3 và 7: icon Home chỉ bật khi gói được ghi nhận "đã hiện" (`WorldPack.HasBeenShown`), mà mở từ Skin Shop không ghi nhận. User cũ update lên mà popup đầu tiên bị cắt do limit sẽ không có icon.

Cần confirm PO: bug 5 (chặn IAP tới khi xong tutorial ở Home là chủ ý hay lỗi), bug 4 (có được upsell Premium ngay sau khi mua Basic không).

## Run full build 2.0.77 (202612172), 18/12/2026: lỗi xác nhận thêm, chạy lại như regression

| # | Bug | Kết quả | Cách bắt |
|---|---|---|---|
| 8 | ~~Tap node W6 mở popup trung gian "Cat Winterland"~~: **không phải bug**. PO xác nhận 18/12: tap node W6 phải qua popup trung gian, bấm nút trên đó mới mở Christmas Pack (nút trên máy ghi "Offer"). Expected của US1 H04/H05/H09 hiểu theo flow này | — | Kiểm cả 2 bước: popup trung gian hiện, bấm nút thì ra Christmas Pack |
| 9 | Banner 1: tên mèo thiếu "Cat" (Jolly Tree / Ice Queen / Santa Claus); timer rỗng khi duration = 0 (bug #1 còn) | 2/2 | Đọc text từng label, so với spec |
| 10 | Banner 2: level name cắt chữ "Deck The ...", sai chính tả "Nothern Li..." | 2/2 | Đọc text TMP, không chỉ nhìn ảnh nhỏ |
| 11 | 3 mèo không giữ anim ngồi, xoay vòng 4 anim lệch nhịp | lặp mọi lần mở | Đọc animator state 3 mẫu cách 4s |
| 12 | SKU `.sale` hiện "$2.99" USD (giá gạch "$5.98") khi các SKU khác là VND: store không trả giá | 2/2 | `IAPService.GetPriceByProductID` cho từng SKU |
| 13 | `.regular` sau Day 3 vẫn 119.000đ, không xuống $2.99 (bảng giá v19) | 1/1 | Cheat Day 3 ở trạng thái F |
| 14 | Mua noads.basic: popup No Ads đổi ngay sang Manticore premium 299.000đ (bug #4 còn); log `skin_purchase` Cat_Manticore value 299000 bắn khi mua basic | 1/1 | Đọc log analytics ngay sau mua |
| 15 | Popup .regular: giá gạch "238000đ" thiếu dấu ngăn cách; icon Home vẫn badge "SALE" với gói regular | 2/2 | Đọc OriginPriceText |
| 16 | Popup mở: nhạc W6 phát chồng lên WorldMusic_BaseLayer, không thay hẳn nhạc Home | 1/1, cần PO confirm | Đọc isPlaying của từng AudioSource |

Quan sát cần Dev giải thích: sau khi mua noads.basic, danh sách đã mua có thêm `noads.special`, `leveleditor`, `limitedoffer.basic`; xóa danh sách đã mua thì offer No Ads vẫn `Feature:OfferUnavailable` và W6 vẫn mở (`OwnsPackWorlds` = true), lúc đó popup là `.sale` không có Banner World ngay ở Day 0 (giống G2).

Thứ tự chạy mua giả lập cho lần sau: trên một save sạch đã qua tutorial thật, mua christmaspack (A) → .sale (E) → noads.premium → noads.basic → .regular sau cùng. Xóa danh sách mua không đưa save về A được.

# Bài học: Support Attempts x Revive At Fail Point (build 2.0.77 (202612172), 18/12/2026)

| # | Bug | Kết quả | Cách bắt |
|---|---|---|---|
| 1 | Config SA trên Balancy bị game từ chối: `[SupportAttempt] Invalid Balancy SA config: M_Believer_01: expected 5 cells in grid row 0`, `matrix = null`, SA không chạy ở level nào | Tái hiện 2/2 (Balancy prod, Dev Balancy sau khi kill app), level 2306, user mới. Toàn bộ US1–US4 Blocked | Entry check: vào 1 level Main rồi đọc `game_support_attempt_state` (matrix, reason) trước khi chạy case. Lỗi validate một ma trận làm hỏng cả config |

## Run full lại cùng build 2.0.77 (202612172), 18/12/2026 chiều: config SA đã load (bug #1 hết)

M_Believer_01 dùng cho cả 2306 và 2124; trục fail 3, 6, 10, 15, 20 (không phải 5/8/11 như ví dụ spec). `support_attempt_disable_on_complete` trên máy = false; RAFP chạy V1 (popup "So Close!" chỉ có NOT NOW / CONTINUE); `IsSkipAds` = True nên mọi expected về RW/IS ad là Not run.

| # | Bug / lệch spec | Kết quả | Cách bắt |
|---|---|---|---|
| 2 | ~~Tier trên Balancy khác spec~~: **không phải bug**. QC gửi config Balancy 18/12: T1 Guiding, T2 Strong Start, T3 Time Stopper, T4 "Free Combo Boosters" Gun + Shield, T5 Heart x9 + Time Stopper + Gun (không skin). Suite đã cập nhật theo config này (tab Summary có bảng tier và ma trận) | — | `game_support_attempt_state` (row, column, tier, rewards) ngay sau Select Boosters; đối chiếu tab Summary |
| 3 | ~~Counter pre-trigger khác text spec~~: **không phải bug**. QC xác nhận 18/12: đúng là title "SUPPORT REWARD" + "N more times to open"; US2_H01 đã sửa expected | — | Đọc TMP trong `SupportAttemptGroup` |
| 4 | Shield sau Continue 15s (config RAFP boosterDuration = 15), spec Integration 10s | 5/5 | `Booster_Shield._temporaryShieldDuration` |
| 5 | Guiding (booster pregame) nhận từ SA không có slot/label FREE; Time Stopper, Gun có FREE | 3/3 | Nhìn BoosterGroup sau khi mở quà |
| 6 | Popup Out Of Hearts không có tick "Do not show again" | 2/2 | ui_tree popup OOH |
| 7 | Typo T3 "Freeze the time for precicse jump" | 1/1 | Đọc Description |

| 8 | Trong cùng một run nhận Gun FREE 2 lần (T4 rồi T5): slot Gun mất nhãn FREE, hiện số kho "2"; `freeBoosterIDs` chỉ có 1 Missile | 2/2 | T4 (attempt 14, furthest 20) rồi T5 (attempt 19, furthest 20) cùng run, chụp BoosterGroup |

Ma trận M_Believer_01 (retest US1 18/12 chiều): cột = progress xa nhất từ mốc trở lên, đúng mốc 30/50/75 thuộc cột của mốc đó, dưới 15% vào cột 15. T4 + Continue: không thêm slot Shield FREE, mèo có Shield 2 lớp (Super, theo checkpoint) thay Shield tạm 15s; T4 + Not Now: Gun và Shield đều vào slot FREE. Chọn level trên map: `gm_invoke /Renderer/Woldmap_2D/WM_1/Levels/Level Id - <id>:HomeUX_OneLevel OnLevelClick` (gm_tap lên node không ăn).

Quan sát khác: tutorial booster (Slowmo, Missile) hiện đè lên Select Boosters ở lượt có quà, quà chỉ mở sau khi xong tutorial; popup Rating bật giữa gameplay khi fail; Give Up ở OOH đưa về Home (không tự chơi lại).

Mẹo máy: `game_support_attempt_set` chỉ chạy khi đang playing (không trong recovery) và tính vào loop guard 5 lần/30s; `LivesRuntimeData.SetLivesCount [1]` để ra OOH nhanh; nút Pause bị khóa khi mèo đang chết, gọi `Button Pause:Button.onClick` `Invoke`.

Ghi chú máy: sau khi kill app, game tự tắt Unity log lại, phải bật `gm_unity_log` lần nữa. Lúc khởi động có log `ABTest_SupportAttempt_<level>: Variant Name is empty` cho nhiều level.
