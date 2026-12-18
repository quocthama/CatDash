# Kết quả gốc: 2.0.76 (16/12/2026: build 202612161 trên iPhone12,1 và build 202612162 trên iPhone14,5, kết quả giống nhau)

Dùng để so sánh với build mới. Luôn kiểm chứng lại trên build đang test.

72 ô, 70 level có nội dung: 68 thắng ngay, 2 fail bằng AutoPlay nhưng qua được, 2 ô trống.

| Hiện tượng | Nơi gặp | Tần suất |
|---|---|---|
| Fail 9% hangCactus với Plan; tutorial Slowmo bật ở 8%. Predict qua được | Fire (2145) | Plan fail 7/7 |
| Fail 91% bigCactus với Plan; `NO ROUTE FOUND, BUDGET-EXHAUSTED` sau form Spider. Predict qua được | The Ghost (2147) | Plan fail 8/8 |
| levelId rỗng, node bị ẩn trên map | Cat House, ô 2 và 4 | cố định |
| 5 lồng mèo nhưng config có 4 slot | 2 Phut Hon (2176), Duck Face (2178) | warning |
| 5 lồng mèo nhưng config có 3 slot | MATAFAKA (2185) | warning |
| Mảng tím trơn #DD82FC ở hai bên khi qua cổng gương: camera xoay để lật hình (`GP_CameraController._isFlipping`) làm lộ màu nền camera. Chưa rõ có chủ ý không | LUNA BALA (2264), Lost pt. II (2265) | mọi cổng đo được; ảnh cách quãng dễ bỏ sót |
| Error `Cannot generate 9 slice` (192.256 vertices) | Deck The Halls (2150) | 2/2 |

Log nhiễu ở nhiều level, chưa thấy ảnh hưởng trên hình:
- `MapItemConfigDataSkin … DeactivateTarget`
- `Could not find skin: …` (29 skin, dùng Cat_Girl thay thế)
- `skinName/animationName cannot be null`

Tên form: chong chóng = Flying. "Coca" được hiểu là Jetpack nhưng QA chưa xác nhận.
