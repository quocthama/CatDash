# Cat Dash (GCDAA) – Tổng hợp logic tính năng

> Nguồn: 11 trang Confluence space GS (10 trang đọc ngày 26/11/2026; IAP Christmas Pack đọc ngày 15/12/2026, bản v10). Tài liệu tham chiếu nhanh cho QA. Khi spec gốc cập nhật, cần đọc lại trang gốc.
> Các mục "⚠️ Lệch giữa các doc" ở cuối dùng để hỏi lại PO/Dev.

---

## 1. Paw Trail (Build 74a – IN REVIEW)
Owner: Truc Phan Dinh Thanh / Tuệ LC · Dev: Hai Nguyen Dang · QA: Quoc Tang Hai
[Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5709955155/GCDAA+Paw+Trail)

**Config:** `paw_trail_enabled` (false → ẩn mọi entry), `trigger_condition = song_end_2`, `duration` = 7 ngày (tính từ lúc user trigger), `milestone_count = 12`.

**Reward (Balancy):** mốc 1–3 hook [TBD]; 4 [TBD]; 5 Energy ∞ 15'; 6 150 coin; 7 Revive x2; 8 Chest; 9 Energy ∞ 30'; 10 300 coin; 11 Shield x2; 12 `pool_skin_id` (nếu user đã có skin → draw con khác).

**Paw kiếm được / level:** Normal 100 · Demon (SI = Extreme) 150 · Bonus 50 · Practice 0. Áp dụng Main + Song Inventory.
- Chỉ ghi nhận khi **qua main checkpoint** (tổng paw chia theo các mốc % checkpoint). Chưa qua main CP đầu → mất.
- Complete lần đầu levelID: **+50%** paw. Replay complete các lần sau: chỉ **30%** (chia đều theo CP).
- Out of heart / Quit (Practice, Replay, Home): giữ phần đã qua main CP.
- Revive tại main CP: đếm lại từ CP đó. Revive tại mini CP: đếm tiếp.

**Kích hoạt:** enabled AND song_end_2. Tham gia thụ động (không cần bấm vào vẫn tích lũy).

**Progress / Penalty (DDA):**
- Hook: mốc 1/2/3 tại 30/70/120 paw tích lũy. Không phạt, không tính quota. Dư > 120 chuyển sang mốc 4.
- Param: `base_day1=75`, `decay=0.75`, `target_per_day=3`, `paw_cap=600`, `base_min/max=75/150`, `E=3`, `penalty_mult=1.5`.
- Đầu mỗi **ngày active**:
  - Base: ngày 1 = 75; từ ngày 2 = `clamp(0.75 × min(paw hôm trước, 600) ÷ 3, 75, 150)` (paw gốc, không tính multiply) → ≤300 → 75; 300–600 → paw/4; ≥600 → 150.
  - `R = max(1, min(E − số ngày đã active, số ngày còn lại của mùa kể cả hôm nay))`
  - `quota = ceil((12 − max(mốc đã đạt, 3)) ÷ R)`
- Trong ngày: mốc đạt hôm nay < quota → giá = base; đủ quota → giá mốc sau = giá trước × 1.5 (×1.5, ×2.25, ×3.375…). Sang ngày active mới reset phạt.
- Hiển thị: progress mốc hiện tại (%), số mốc x/12. Không hiện paw tuyệt đối.

**UI:** Popup intro chỉ hiện 1 lần/season (X hay GO đều đánh dấu đã show); lần sau tap EP → vào thẳng Milestone UI. Milestone UI: vuốt ngang, tự cuộn tới mốc kế, card 3 trạng thái (đã nhận / mốc kế / chưa tới), tap chest → bubble reward, (i) → How to play 3 bước.
- HUD gameplay: chip đếm paw (chỉ xem), = 0 mỗi song_start, nhảy về số paw của CP khi quay về main CP.
- Popup OOH/Quit: thêm cảnh báo mất paw (số hiện = paw hiện có − paw đã chốt ở CP).
- Result screen: multiply cho cả paw và coin: x1.5 / x2 / x3 (giữa). Coin = 0 → ẩn coin.
- Nhận thưởng: chỉ ở **Home** (không claim trong Milestone UI). Về Home: paw bay vào EP → progress đầy → reward ra giữa màn "Tap to Claim" → rồi mới tới popup khác. Trong lúc anim user bị khóa thao tác. Nhiều mốc → hiện liên tiếp, có scroll.
- Hoàn thành hết hoặc hết giờ → EP biến mất, ngừng ghi nhận paw.

**Edge:** offline → lưu paw local. Hết mùa khi đang chơi → chip ngừng, đã qua main CP thì giữ, phát thưởng khi về Home.

---

## 2. Feature unlock & Home pop-up exposure system (v1.6 – DRAFT)
Owner: Lê Cao Tuệ · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5581308036/GCDAA+Feature+unlock+home+pop-up+exposure+system)

**Bản chất:** layer lọc chung đứng trên điều kiện riêng của từng feature. Feature báo tín hiệu "sẵn sàng" (nhị phân), layer quyết định hiện cái nào, thứ tự, tối đa bao nhiêu. Với category `unlock`, hệ thống quản lý **popup tutorial**, còn việc feature unlock là logic riêng của feature.

**Lượt về Home** = mở app hoặc quay về từ action phase. Không tính khi quay về từ skin shop, SI list, shop, bracket.
**Ngày:** 00:00 timezone client. **D0 = ngày mở app lần đầu** (không phải ngày cài).

**Vòng đời 1 lượt:** World activities (mèo di chuyển trên map – chạy trước, không tính trần, không bị cắt) → cập nhật counter → lọc pipeline → sắp xếp (có aging) → cắt về trần → hiện → cập nhật state. Popup bị cắt **không tính là đã hiển thị**.

**Counter ngưỡng chung (chỉ tăng):** `song_start`, `song_end`, `star_earned`, `open_app`, `days_from_1st_open` (theo đồng hồ).

**Category & priority mặc định:** `unlock → triggered → askfor → iap`. Trong cùng category theo `order`. `unlock` = force show, không bao giờ show lại.

**Luật show lại** (áp dụng từ lần thứ 2): `every` (mặc định), `once`, `timeCd` N phút, `homeCd` N lượt, `sessionCd` N session. `dayFree` = lần đầu mỗi ngày bỏ qua luật show lại (không bỏ qua ngưỡng chung & cap).
**Cap:** `capLifetime`, `capPerDay`, `capPerSession` – 0 = không giới hạn; chỉ đếm lần hiển thị thật.

**Pipeline (trượt bước nào loại luôn):** 0 cập nhật context → 1 enabled → 2 feature báo sẵn sàng → 3 ngưỡng chung → 4 capLifetime → 5 capPerDay → 6 capPerSession → 7 luật show lại (chưa từng show → qua; unlock → loại; dayFree + ngày mới → qua; còn lại theo luật).

**Sắp xếp:** (1) bậc hiệu dụng = thứ tự category − bậc aging; (2) bậc aging giảm dần; (3) order. **Cắt** từ cuối lên tới `maxPopupsPerHome`; gặp popup được bảo vệ thì bỏ qua và cắt tiếp; hết hàng vẫn vượt → chấp nhận vượt trần.
`protectMode` (mảng): `first` (chưa từng show), `unlock`, `triggered`, `askfor`, `iap`. Mặc định `[first]`.

**Aging:** `waitedTurns` +1 khi bị cắt, về 0 khi được hiện, **giữ nguyên** khi trượt điều kiện. `aging.mode` = all (mặc định) / off / firstOnly; `stepEveryWaits = 1`; `maxSteps = 2`. Aging có thể đẩy IAP lên trên triggered → đây là hành vi đúng, không phải bug.

**Config toàn cục:** `maxPopupsPerHome = 4`, `protectMode = [first]`.

**State cần persist** theo trigger: shownCount, waitedTurns, lastShownAt/HomeIndex/SessionIndex/Day, dayShownCount+Date, sessionShownCount+Index; toàn cục: tổng lượt Home, tổng session, `firstOpenDate` (không bao giờ ghi đè). Reset cap kiểu lazy (so mốc lúc đọc).

**Data mặc định (19 trigger):**
| Cat | Popup | Ngưỡng | Show lại | Cap |
|---|---|---|---|---|
| unlock | Skin shop | song_end ≥1 | không lặp | – |
| unlock | Visual progression | song_end ≥1 | không lặp | – |
| unlock | Song inventory | song_end ≥2 | không lặp | – |
| unlock | Piggy bank | star_earned ≥9 | không lặp | – |
| unlock | Unlock demon | song_end ≥3 | không lặp | – |
| unlock | Battle pass | star_earned ≥10 | không lặp | – |
| unlock | Win streak | song_end ≥4 | không lặp | – |
| unlock | League | star_earned ≥12 | không lặp | – |
| triggered | Daily reward | open_app ≥1 | sessionCd 1 | – |
| triggered | SI suggestion | song_end ≥3 | every | – |
| triggered | Energy offer | (chỉ điều kiện feature) | every + dayFree | 2/ngày |
| triggered | Dash duels | song_end ≥5 | every | – |
| askfor | Notification / Rating | song_start ≥4 | every | – |
| iap | Subscription / No ads / Rolling offer / Skin bundle | song_start ≥3 | every | – |
| iap | Limited skin deal | song_end ≥1 | every | – |

**Logging bắt buộc:** danh sách đủ điều kiện theo thứ tự, popup được hiện/bị cắt + waitedTurns, lý do trượt (tầng feature hay layer), cờ vượt trần do protect.

---

## 3. Nova Rush (Build 71i – IN PROGRESS)
Owner: Truc PDT · Dev: Hai Nguyen Dang · QA: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5524127953/GCDAA+Nova+Rush)

**Config:** `enabled`, `trigger = song_end_4`, `cohort_size = 50`, `node = 5`, `prize_pool_coin` (10.000), `cooldown_min_after_fail = 30`, `max_completion_per_day = 1`, `event_duration = 24h`, `win_size` (range a–b, mặc định 4–10, random số người về đích), `songStartPerSpam = 4`, `energyOfferMinutes = 30`.

**Luật:** hoàn thành **5 bài mới liên tiếp** không thua. Về đích → chia đều pool cho số người về đích (làm tròn xuống). Thua 1 bài → mất chuỗi, cooldown 30'.
- Event daily mở **12:30pm** (local). Thắng → đợi hôm sau. Thua → mở lại sau 30', dùng thời gian còn lại của ngày.
- Start: +30' energy unlimited (chỉ lần đầu trong ngày) → matchmaking → đường đua 6 chặng (5 bậc + chặng 6 nhận thưởng tự động).
- Nhóm chỉ giảm, giảm theo tiến độ của user (không theo thời gian thực).
- **Bài mới Main** (`has_cleared_flag = false`, kể cả từng thua): hoàn thành → lên bậc; thua → mất chuỗi. **Bài cũ, Bonus, SI, Daily Challenge:** không tính.
- Revive giữa bài vẫn là cùng một lần. Chơi lại từ đầu / Practice / Về Home từ Pause = thua.
- Thưởng chỉ hợp lệ nếu hoàn thành trong thời hạn.

**Thứ tự sau khi complete:** 2 mèo về đích → result star/coin → RW progression → League → màn Nova Rush (mở ở bậc cũ rồi diễn kết quả). Chưa tới bậc 5 → Tap to Continue → Home. Bậc 5 → nối thẳng sang reward (đĩa bay dừng ở 0:03 → màn chia thưởng + confetti ~2s → Tap to Claim → Home). Thua → cutscene rơi, xong mới chuyển cooldown.

**EP (khu Live Events), 4 trạng thái:** START (timer đã đếm ngầm), ĐANG THAM GIA (HH:MM còn lại), FAILED (tap → popup fail + cooldown), FINISHED (tap → popup đã complete). Xuất hiện lần đầu sau song_end_4; có Battle Pass thì hiện BP trước → Nova Rush.
- **Spam popup:** sau Dash Duel, mỗi 3 song_start (config) về Home, tính từ lúc reset 12:30 nếu user chưa join. Ưu tiên: Feature Unlock → IAP → Event trigger. Ngưng khi đang tham gia / đang cooldown fail / đã finish chưa tới giờ reset.
- Matchmaking: reward → đĩa bay → avatar xuất hiện + đếm 1–50 trong ~1s → Tap to Continue. Không thoát được; kill app → bắt đầu lại từ màn Start (không tính lượt, energy 30' tính từ khi vào Nova Screen).
- Dock screen: x/5, Grand Prize, số mèo còn lại (avatar dày 20–25, ≤10 thì hiện đúng số), timer cạnh X. Tutorial 2 bubble (tap hoặc tự chạy mỗi 1s).

**Trong gameplay (3 thời điểm):**
- OOH: Refill → bình thường. X → popup "You will lose your Meow booster & Nova Rush" (không có Meow booster thì chỉ hiện NR) → Level Failed → anim Fail Dock (kể cả flow Try Again → Out Of Energy → Claim).
- Pause → Practice/World/Replay → popup confirm (có icon NR) → Fail Dock.
- Win nhưng hết giờ → anim fail dock + text.

**Hết giờ / popup:** Fail popup "You didn't make it this time. Come back later to try again!" + cooldown MM:SS (nếu cooldown vượt quá giờ reset thì chỉ hiện thời gian còn lại tới reset), Start xám. Win popup "Challenge complete! Come back tomorrow at 12:30 PM", Start xám. Đã finish / fail → không vào được Nova Screen từ EP.

**Edge:** reset 12:30 lúc đang chơi → tính theo ngày bắt đầu (thua ngày cũ), lượt mới vào được ngay không cooldown. Đổi giờ → theo local time như Dash Duel. Offline/kill app → timer vẫn chạy. User còn < 3 level chưa hoàn thành → không hiện feature. Energy 30' đang chạy → dùng hết; IAP energy thì cộng dồn. Kill app trước khi Fail Dock diễn → không diễn lại, chỉ báo FAILED ở EP/banner. Kill app giữa confetti → tự add thưởng.

---

## 4. Dash Duels (Build 70i – COMPLETED)
Owner: Truc PDT · Dev: Minh Ho Ngoc, Hai Nguyen Dang · QA: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5452595236/GCDAA+Dash+Duels)

**Config:** `enable`, `songEnd = 3`, `SlotPerDay = 2`, `ResetHour = 12:00pm`, `DurationBracket = 10'/vòng × 3`, `coinPoint = 1`, `starPoint` (1★ = 5, 2★ cùng lượt = 20, 3★ cùng lượt = 60), `energyOffer = 30'`.

**Thể thức:** bracket 8 (1 user + 7 bot), 3 vòng QF → SF → GF, mỗi vòng 1v1 với round clock riêng (thời gian dư không cộng dồn). Trận bot-vs-bot vẫn có kết quả trên cây.
- Điểm tại cutoff **lớn hơn** đối thủ → thắng (không ngắt gameplay, swap đối thủ ngay). Nhỏ hơn → loại thẳng, không vớt. Không có forfeit (quit / hết energy chỉ làm điểm thấp).
- **Star Point = Coin + Star** chỉ từ Main Levels. Không tính coin ngoài Main, multiply cuối màn; coin tiêu (revive, booster) không trừ điểm. Star/coin tính khi thu thập kể cả không hoàn thành. Star/coin **không respawn**; star đã ăn ở mode thường không tính. Điểm reset về 0 mỗi vòng; thua thì đóng băng để hiển thị. Không reset ở mốc nào khác.
- Daily Challenge, SI, Practice chơi được nhưng không tính điểm.
- Cutoff chốt trên server, không chặn gameplay đang chơi.
- Bị loại: thanh tug-of-war biến mất, giữ phần energy unlimited còn lại, giữ star.

**EP** (thay vị trí Free Coin trên nút Play; Free Coin chuyển sang Shop: free lần đầu mỗi ngày, 2000 → 1000, 3 lần/ngày): 3 trạng thái: Start + số entry N / Active (HH:MM + slot còn) / Hết entry (ẩn số, hiện countdown). Slot không cộng dồn qua ngày. Xuất hiện ở song_end_3 (thứ tự Unlock demon → Dash Duel; Rolling Offer dời sang song_end_4 / star_earned = 11).
- Banner: "Reset at 12:00 pm everyday", Start = −1 entry, 0 entry thì Start bị dim. Energy unlimited chỉ có ở lần join đầu trong ngày; reset 12pm.
- Spam popup: mỗi ~4 song_start về Home (thứ tự Feature Unlock → IAP → Event). Ngưng khi đang join / hết entry chưa tới reset.
- Matchmaking: 8 avatar 2×4, xuất hiện tuần tự, "Finding players…" → "Starting now!", luôn đủ 8, không thoát được, kill app → bắt đầu lại từ Start. Sau đó tự sang Bracket.
- Bracket: tutorial 2 bước (tap để qua, kill app → mất tutorial). Sau khi đã Start, vào EP → thẳng Bracket. Bubble reward hiện 1.5s mỗi lần vào. Phải về Home để chơi.

**Gameplay HUD:** thay coin bằng 2 avatar (xanh = user, đỏ = đối thủ) swap vị trí khi đổi người dẫn, badge vàng ±chênh lệch; chỉ hiện điểm của user. Coin chỉ hiện ở Revive / Select Booster / mua booster / Skip to CP. Track: ranh giới ở giữa 0-0, nhích theo hiệu số (~10 điểm), chừa ~8% mỗi đầu, timeout → đóng băng, vòng mới → về giữa. Tutorial lần đầu: onboarding booster → "Collect more coins to take the lead!".

**Kết quả khi timeout:**
| Vị trí | Thắng nhánh | Thắng final | Thua |
|---|---|---|---|
| Đang chơi | Swap đối thủ | Dừng ghi điểm | Dừng ghi điểm |
| Kết thúc game | Swap đối thủ | – | – |
| Ở Home | Popup queue → Result (đối thủ mới) → Home | Popup queue → Result (Reward + Bracket) → Home | Popup queue → Result (Bracket) → Home |
| Khu vực khác | Chờ về Home | Chờ về Home | Chờ về Home |
- Result screen tự chuyển sau 5s; anim mèo cười/khóc, mèo thua bị kéo xuống, roulette tên vòng.
- Thua: "Quarter/Semi/Grand: ELIMINATED", node xám + X đỏ, các vòng sau phủ tối; nhắc user vẫn giữ star và energy.
- Nút **Play Again** trên Bracket: chỉ khi đã có kết quả (thắng hết 3 vòng hoặc thua) và còn slot → vào thẳng Matchmaking. Hết entry: "You ran out of entries today. Comeback at 12:00 pm tomorrow!"

---

## 5. DLC – Download Content World Map
[Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5355044916/GCDAA+Download+Content+World+Map)
- Tải map/level mới chạy nền, không chặn gameplay. Điều kiện: đang trong game + internet ổn định.
- Lần đầu: map mới bị mây che. **Thành công** (progress 100%) → map mới ở trạng thái "broken" (nếu có visual progression), level hiện trên map nhưng **vẫn locked theo tiến trình tuyến tính** → tự tải map tiếp theo.
- **Timeout > 10s:** hiện default map, level embedded vẫn chơi được → internet ổn lại thì tự retry → **snap transition** (đổi ngay, không có animation dài) sang map mới.
- **Offline từ đầu:** mây không load, thao tác ở đó không hiện popup → retry khi có mạng.
- Hết dung lượng: báo "You're out of memory. Clean your space" (dấu ! trên map hoặc popup giống No Internet).

---

## 6. Golden Shot (2025)
[Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/4084138065/E+Golden+Shot)
- Flow: Lucky Shot (free, 1 lần/ngày) → Golden Shot free 1 lần → trả tiền chơi 3 shot Golden Shot.
- Trigger: `song_unlock`. Mỗi lượt random 1 challenge từ pool; với Cat Dash: điều kiện thắng = % xa nhất đạt được mà không chết / hết tim (Group 1: hết tim → max_song_progress; Group 2: hết màn → attempt/item/time; Group 3: hết giờ → max_song_progress).
- Lucky Shot: màn dễ 10–15s. Reward 4 mốc: 1–2 soft currency, 3 Chest, mốc cao nhất IAP exclusive.
- Kết quả: không đạt mốc → "Better Luck next time"; đạt mốc → highlight → Claim → anim currency, mốc đó bị disable, random challenge mới.
- Golden Shot: lần đầu free (free_pool), sau đó paid (paid_pool, CTA kích hoạt payment). Hết lượt: còn mốc → hiện lại màn Reward mời mua; hết mốc → khóa tới hôm sau.

---

## 7. Song Inventory (SI / "Meow List") – Build 2.0.58
Owner: Minh Huynh Tran Bao · Dev: Minh Ho Ngoc · QC: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5022908538/E2+GCDAA+Song+Inventory)
- Mục tiêu: tăng RW imp (xem ad để unlock bài).
- Config pool (Balancy): levelID (thông tin khác lấy từ LevelManager), Schedule theo day_diff (các user cùng day_diff có lịch bài giống nhau), Requirement ADS/FREE, Reward 2–3 loại (energy/coin/booster).
- No internet: vẫn hiện card; chặn Play-by-ads và lần chơi đầu sau unlock (popup "No internet connection"); Replay được phép.
- **Action phase SI:** không heart, booster, tutorial mech, star, support mechanic, booster tip, revive popup, Practice (nút dim), coin; IS ad theo config (`adConfigByDayDiff`). Chỉ có thanh %. Fail → về CP nếu level có CP. Cuối game: không có RW progression, League, xN; result UI mới. Replay: không tốn energy, không Skip to CP, restart ngay, attempt đếm lại.
- EP: bên phải DC (nếu xuất hiện trước DC thì nằm bên phải Shop). Trigger song_start_2 (config song_start/song_unlock), sau Skin Shop; trùng onboard Shop → lùi 1 song_start. Anim đĩa xoay + bubble "New Hit!" / "Extreme Levels" (bubble hiện ~1.5s, lặp mỗi 10s nếu user không tương tác; tắt khi đã tương tác trong ngày).
- Onboarding: chỉ vào icon → Play ("Finish the song and claim gifts!") → Timer ("Come back later for more tracks!"). Ưu tiên: sau visual progression, free coin, notification; trước skin shop, daily challenge.
- Popup: title "Meow List", timer "New song in…" tới 12:00am. Card: thumbnail, độ khó, tên, reward list, Play (xanh lá) / Play by ads (xanh dương, xem ad xong vào thẳng gameplay; đã unlock thì lần sau chơi thẳng). Tag NEW mất khi tương tác. Bài mới đẩy lên đầu.
- Trạng thái card: chưa chơi (NEW) / chơi dở (mất NEW) / Complete (reward → "Completed", thứ tự không đổi).
- Result: claim lần đầu → hộp quà, nút Claim vàng (như Daily Challenge) → anim mở → OK → về Home, reward bay vào currency (tap bất kỳ → mở popup, không bắt xem hết anim). Replay → "Reward Claimed", Tap to Continue → về popup.

---

## 8. Dynamic Difficulty (DDA level)
[Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/4445274113/E2+Dynamic+Difficulty)
- Mục tiêu: tăng R3/R1, R7/R3 bằng cách cho user level hợp skill. Base case: Super Low/Low, World 1–2.
- Config (Firebase): `Enable`, `average_song_start_count` (N), `divided_number` (6 hoặc 12).
- **User score / song_start** = completion_bonus × (1/0) + max_progression × (% xa nhất, dạng <1) + (1 − hs_completion − hs_maxprog) × [1 − attempt/divided_number]. Tổng 3 hệ số = 1; attempt > divided_number thì lấy = divided_number. Attempt = số attempt nhiều nhất trong song_start đó; restart / replay không revive = song_start mới.
- Lưu score khi trừ 1 energy: exit level, replay, chuyển sang practice, hết tim không mua.
- Rank = trung bình score N level gần nhất (chưa đủ N thì lấy trung bình số bài đã có) → map vào rank (config Rank / Score / Level_diff). Thứ tự độ khó: easy-easy, easy-hard, hard-easy, hard-hard.
- Hệ số theo levelid (Balancy): SongName, pct_change, completion_bonus, max_progression, attempts, pool levelid.
- **Đổi levelid:** khi bấm Play ở Level Detail; hoặc nếu chưa qua ngưỡng `pct_change` và quay lại chơi / Replay từ Pause (đã qua ngưỡng thì giữ nguyên). Mỗi bài chỉ đổi **1 lần**. Không áp dụng ngoài Main/Bonus. Practice dùng levelid hiện tại, không tính điểm, quay về Main giữ levelid.
- QC cheat: hiện user score/rank và levelid đang chơi.

---

## 9. League Event
Owner: Minh Huynh Tran Bao · Dev: Minh Ho Ngoc, Sy Do · QA: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/4170219682/E2+League+Event)
- 100 người (fake), 7 ngày: bắt đầu 0h thứ Hai, kết thúc 23:59 Chủ nhật. Star → leo hạng. Top được thưởng / lên hạng.
- Firebase `LeagueConfig`: enable, song_end X (điều kiện giới thiệu), `multiplierIndex`, `multiplierDuration`.
- Balancy: 6 rank Bronze → Silver → Gold → Platinum → Diamond → Master; mỗi rank: totalPlayer, playerPromote, playerGetReward, reward theo position (có thể gom nhóm vị trí, nhiều item), star của bot theo nhóm position (range starFinalRangeStart–End).
- Pool 1000 tên, luôn khác nhau.
- **Star của bot:** chọn 99 tên + vị trí final → random star final trong range → star max mỗi ngày = random index ngày / tổng index × star final (6 ngày đầu; ngày cuối = phần còn lại, nếu <0 thì 0), cập nhật lúc 0h → mỗi lần user xem leaderboard: mỗi bot có 30% cơ hội +1–3 star (không vượt max của ngày).
- UI: user luôn ở giữa; hòa điểm thì user xếp trên bot. Rankup Zone xanh lam, Demotion Zone đỏ, card user xanh lá, còn lại trắng. **Bronze không có Demotion Zone**.
- Onboarding: đủ song_end → về Home → dim + highlight + "Welcome to League!" → vào màn League: tự cuộn từ top xuống vị trí user → 2s sau hiện tutorial.
- Win: sau result → màn rank up (star bay vào, card user nổi lên/di chuyển) → Reward Progression. Không complete nhưng có star → khi về World Map vẫn hiện màn League.
- Kết thúc: popup End League: Rankup + reward / Rankup / Giữ hạng / Demote (mũi tên đỏ).
- Multiplier: x2 trophy trong 10' (button ở Level Detail, popup ở Home trước các level x2/x4); sau khi claim button bị dim + countdown; result có thêm bước icon x2.

---

## 10. Visual Progression
Owner: Minh Huynh Tran Bao, Truc PDT · Dev: Minh Ho Ngoc · QA: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/4210917427/E2+Visual+Progression)
- Dùng star làm task sửa world (bị Evil Cat phá), giải cứu mèo. Không chặn tiến trình content.
- Config: Firebase `visualProgressionConfig.enable`; Balancy TaskConfig (star/item mỗi world, 1 task có thể nhiều item), RewardConfig (2 mốc: giữa ~50% task + cuối; hoặc 1 mốc cuối).
- Task board: progress + mốc quà, % world, thumbnail, task card (cover, mô tả, progress bar nếu task ≥2 lần, nút "Do it ★N").
- Onboarding (không skip được): xong tutorial → Evil Cat chạy qua làm map hoang tàn. Star đầu tiên + về Home → ưu tiên: VFX currency → onboarding VP → các onboarding khác. Mũi tên chỉ nút task cạnh Play ("Complete the task to rescue your friends and rebuild your Cat world!") → popup Task → tay chỉ Do it → anim/VFX sửa đồ → trả quyền cho user.
- Trong world: đủ star → red dot + số task. Do it → star bay → đóng popup → camera đến item, zoom → VFX → tia sáng bay về nút → progress fill → popup tự mở lại, tick Done, hiện card mới. Task cứu mèo → "You found a cat!" → claim → mèo bay vào Skin Shop.
- Hoàn thành world: chest ra giữa → mở → reward bay (coin → currency bar, booster → nút Play, skin → Skin Shop) → "World Completed!" + pháo hoa → camera về vị trí mèo → nút hiển thị 0/X của world kế tiếp.

---

## 11. IAP Christmas Pack (v2.0.75 – IN REVIEW)
Owner: Truc Phan Dinh Thanh, tue.lc · Artist: phuc.ph · Dev: Hai Nguyen Dang · QC: Quoc Tang Hai · [Link](https://amanotesjsc.atlassian.net/wiki/spaces/GS/pages/5777883153/E3+GCDAA+IAP+Christmas+Pack) (đọc bản v10, 15/12/2026; mockup ảnh và artifact link không đọc được qua API)

**Mục tiêu:** bán gói skin mèo seasonal + mở world W6 Winterland cho user chưa mua gói Winter cũ. Lead: CVR popup → purchase. Key: UV IAP D7. Guardrail: Revenue No Ads, Pay Rate D7. (v10 đã bỏ bảng Context "Trước/Sau": NA hết expire, W kèm Unlimited Hearts, thứ tự W > NA.)

**Gói và quyền lợi:**
| Thay thế | Gói Christmas | Quyền lợi |
|---|---|---|
| `com.gcdaa.world6.special` | `com.gcdaa.christmaspack` | 3 mèo (Jolly Tree Cat, Ice Queen Cat, Santa Clause Cat), mở World 6, No Ads, Unlimited Hearts mọi level, UGC Tool, Community Levels |
| `com.gcdaa.world6` | `com.gcdaa.christmaspack.regular` | 3 mèo, mở World 6 |
- So với gói bị thay thế chỉ khác UI popup và skin (Iceberg Cat → 3 mèo Giáng sinh); quyền lợi còn lại map 1-1.
- `noads.basic` / `noads.premium` giữ nguyên trigger, thời hạn, quyền lợi, giá. Ngoại lệ: user đã mua `christmaspack` thì không được mời `noads.*`.
- **Giá:** `christmaspack` $10.99 khi đợt `noads.*` còn hạn, $2.99 khi đã hết hạn. `.regular` luôn $3.99 (không sale).

**Config (Firebase, tên key dev chốt):** `enable = true`, `close_delay = 1`, `duration = [TBD]` (0 = tồn tại vĩnh viễn). v10 đã bỏ `title`, `description`, `trigger_song_end`. Phải A/B test được và rollback về setup cũ. Balancy: như cũ Name | Price | Reward | Icon; thêm Skin IDs (3) | World ID | Discount tag | Title 1 | Title 2 | Level name.

**Entry point (US1):**
- **Home popup (tự bật) → sau đó hiện icon:** từ **song_start 3**, cùng thời điểm với `noads.*`; theo Home pop-up exposure, `noads.*` hiện trước, gói W6 hiện sau.
- **Map W6 (tap node)** và **Skin Shop (tap 1 trong 3 mèo):** bất kỳ lúc nào, kể cả trước song_start 3.

**Popup (US2):** nhạc W6; hiện cả **3 banner** cùng lúc; 3 mèo anim ngồi (anim chạy chỉ khi đã có trail); W6 nhấp nhô theo interval sau 2s; CTA nhấp nhô liên tục.
- Banner 1 – Skin: "CHRISTMAS PACK", Duration [TBD] (đếm theo user), tên 3 mèo, tag -50%.
- Banner 2 – World: "UNLOCK WORLD", map "Winterland", Level name [TBD], tag Bonus Content. CTA: giá từ Balancy.
- Banner 3 (mới): 3 quyền lợi Unlimited hearts for all levels / Remove Ads / Level Editor & UGC. Triệt tiêu benefit user đã có → UI rút gọn, item còn lại căn giữa.
- Behavior: khóa tắt trong 1s đầu mỗi lần hiện; chỉ tap đúng CTA mới thanh toán; tap vùng khác không phản hồi; tap to close → thu thành icon ở Home. Đề xuất: Piggy Bank xuất hiện ở khu vực "mũi tên break down".

**Hiển thị theo trạng thái user (US2.1, mới):**
| TT | Đã sở hữu | Gói Christmas | `noads.basic` / `premium` | Icon Home / tap W6 / icon No Ads |
|---|---|---|---|---|
| A | chưa có gì | `christmaspack` (đủ quyền lợi) | Bán / Bán | Icon → `christmaspack`; W6 mở `christmaspack`; No Ads hiện |
| A2 | chưa có gì, đã bỏ qua offer cũ (No Ads hết giờ ở version cũ, Winterland Special hiện mà không mua) | `.regular` (sale off, "đủ quyền lợi kể cả No Ads, LE/UGC") | Không bán | Icon → `.regular`; No Ads ẩn |
| B1 | `noads.basic` | `.regular` (bỏ No Ads, giữ LE/UGC) | Đã mua / Không bán | Icon → `.regular`; No Ads ẩn |
| B2 | `noads.premium` | `.regular` (bỏ No Ads và LE/UGC) | Không bán / Đã mua | như B1 |
| C | `christmaspack` | Đã mua | Không bán | Icon ẩn; tap W6 vào chơi; No Ads ẩn |
| D1 / D2 | `noads.*` + `.regular` | Đã mua | như B | như C |
| E1 | `world6.special` | Bundle 3 mèo (sale off), ẩn tab W6 | Không bán | Icon → bundle; W6 vào chơi; No Ads ẩn |
| E2 | `world6` | Bundle 3 mèo (sale off) | Bán giá gốc | Icon → bundle; W6 vào chơi; No Ads hiện (giá gốc) |
| E3 / E4 | `world6` + `noads.basic` / `premium` | Bundle 3 mèo | Đã mua / Không bán (hoặc ngược lại) | Icon → bundle; No Ads ẩn |
- `.regular` chỉ dành cho user ĐÃ MUA `noads.*` nhưng CHƯA MUA `christmaspack`; user chưa mua `noads.*` luôn thấy `christmaspack`, không bao giờ thấy `.regular` (mâu thuẫn với A2, xem điểm lệch).
- **Chuyển trạng thái:** A → mua `noads.*`: từ lần hiển thị kế, W6 đổi sang `.regular` (B). A → mua `christmaspack`: ẩn W6 và `noads.*` (C). B → mua `.regular`: ẩn W6 (D). Đợt `noads.*` hết hạn: `christmaspack` $10.99 → $2.99, `.regular` không đổi.

**Mua thành công (US3.1):** đang ở Home → camera dịch qua W6 + anim unlock; icon Home biến mất; 3 skin vào Skin Shop. Đề xuất toast cho từng skin. *(không đổi so với v6)*
**Hết giờ (US3.2):** 3 mèo về bán bằng coin (setup IAP bundle skin cũ); icon biến mất; **Piggy Bank lúc này mới xuất hiện lần đầu**. *(không đổi so với v6)*
**US3 (không mua – hiện lại D0/D1+):** v10 đã **xoá** toàn bộ mục này.

**Edge (đều TBD, không đổi so với v6):** 1. Mua khi không ở Home → anim unlock W6 ở lần về Home kế (đang ở map W6 thì diễn tại chỗ). 2. User đã mua gói Winter cũ (mèo băng) → show 3 mèo, ẩn tab W6. 4. Thanh toán fail/pending/restore → giữ popup, không unlock; restore trả 3 skin + W6. 5. Trùng popup khác ở Home → "Christmas Pack đứng trước No Ads". 6. Dòng trống.

**Open question (doc):** 1. Revenue No Ads giảm khi Christmas Pack chiếm vị trí No Ads từ D1 → guardrail + giữ nhóm A/B thứ tự cũ. 2. **SKU theo giá:** mỗi product ID chỉ có 1 giá trên store → đề xuất 3 SKU: `christmaspack` ($10.99), `christmaspack.sale` ($2.99), `christmaspack.regular` ($3.99); cần xác nhận `christmaspack` đã submit với giá nào.

---

## ⚠️ Lệch giữa các doc (cần confirm khi test)
1. **Dash Duel trigger:** doc DD = song_end_3; Popup system C5 = `song_end ≥ 5`.
2. **Spam popup Nova Rush:** config `songStartPerSpam = 4` nhưng US1 ghi "mỗi 3 song_start". Dash Duel ghi ~4.
3. **Thứ tự spam popup** trong DD/NR (Feature Unlock → IAP → Event) khác priority mặc định của popup system (unlock → triggered → askfor → iap: triggered đứng trước IAP).
4. **Giờ reset:** Dash Duel 12:00pm, Nova Rush 12:30pm, SI timer tới 12:00am.
5. **Paw Trail:** Next milestone UI ghi "Milestones x / 25", config = 12 mốc. Ô quà ghi "4 dạng" nhưng liệt kê 5.
6. **Song Inventory unlock:** doc SI = song_start_2; popup system = `song_end ≥ 2`.
7. **League:** popup system = `star_earned ≥ 12`; doc League = song_end X.
8. **Visual Progression:** doc VP = sau khi có star đầu tiên; popup system = `song_end ≥ 1`.
9. **Rolling Offer:** doc DD dời về song_end_4 / star_earned = 11; popup system = `song_start ≥ 3`.
10. **Nova Rush ≥ 3 level chưa hoàn thành** mới hiện (Edge 4) và Paw Trail lấy paw từ cả SI: cần check tương tác với SI và DDA (level đổi levelid có còn tính là "bài mới" không).
11. **Thứ tự với No Ads:** US1 v10 ghi `noads.*` hiện trước, gói W6 sau; nhưng Edge 5 vẫn ghi "Christmas Pack đứng trước No Ads" và Open question 1 vẫn nói gói "chiếm vị trí No Ads từ D1" dù US3 đã bị xoá.
12. **Trigger:** v10 đổi thành song_start 3 (khớp nhóm IAP trong popup system `song_start ≥ 3`) và bỏ `trigger_song_end`. Chưa rõ Christmas Pack là trigger mới trong bảng 19 trigger hay dùng chung slot `noads.*`; thứ tự "cùng thời điểm" cần `order` cụ thể; chưa nói Christmas Pack có trong `protectMode` không (dễ bị cắt khi vượt `maxPopupsPerHome = 4`).
13. **Trạng thái A2 mâu thuẫn với định nghĩa `.regular`:** doc ghi `.regular` chỉ dành cho user đã mua `noads.*` và user chưa mua không bao giờ thấy `.regular`, nhưng A2 (chưa mua gì) thấy `.regular` "đủ quyền lợi, kể cả No Ads và LE/UGC". Giá của A2 không nêu.
14. **Quyền lợi `.regular` không thống nhất:** bảng gói ghi chỉ 3 mèo + World 6; B1 ghi "giữ LE/UGC", B2 "bỏ LE/UGC", D2 "không có No Ads, LE/UGC". Chưa rõ có Unlimited Hearts không.
15. **"Đợt `noads.*`" chưa định nghĩa:** giá `christmaspack` đổi theo đợt còn hạn/hết hạn, nhưng v6 từng ghi NA không còn expire (bảng đó đã bị xoá); `noads.*` giờ "giữ nguyên thời hạn".
16. **SKU:** `christmaspack.sale` ($2.99) có trong đề xuất nhưng không xuất hiện trong bảng trạng thái; chưa biết `christmaspack` đã submit với giá nào; chưa rõ app chọn SKU nào theo trạng thái nào.
17. **Phần còn tồn tại nhưng không còn quy tắc đi kèm:** `duration` [TBD] và US3.2 "hết giờ" còn, nhưng US3 (tần suất hiện lại D0/D1+) bị xoá; Edge 2 còn nói "gói Winter cũ (mèo băng)" trong khi US2.1 dùng E1 `world6.special`/E2 `world6`; Piggy Bank còn 2 chỗ ghi khác nhau (khu vực mũi tên break down vs chỉ khi gói hết giờ); Banner 3 chưa nêu rõ khi nào hiện cho B/E/`.regular`.
