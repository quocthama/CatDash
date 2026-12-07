---
name: "cat-dash-tracking-review"
description: "Review sheet event tracking của một tính năng Cat Dash (Google Sheets) so với spec để tìm mâu thuẫn, thiếu event/param và trigger logic chưa rõ."
---

# Cat Dash – Review sheet event tracking

## Đầu vào
- Link Google Sheet (ví dụ sheet tracking có tab `Paw_Trail`, `Monetize_Ad`).
- Spec: Project doc `claude/cat_dash_feature_logic.md`. Nếu feature chưa có trong doc hoặc doc cũ, dùng skill cat-dash-spec-digest để cập nhật trước, hoặc đọc trang Confluence gốc.

## Quy trình
1. Dùng Google Sheets connector: `get_spreadsheet` để lấy danh sách tab, rồi `get_values` cho tab của feature và các tab liên quan (Monetize_Ad cho placement/location của RW ad, tab user attributes).
2. Lập danh sách event: tên, trigger logic, param, note.
3. Đối chiếu với spec theo 6 nhóm kiểm tra. Nhóm 1, 2, 3, 5, 6: phát hiện gì thì **report thành WARNING** (không tự kết luận là lỗi, không hỏi lại user từng điểm).
   1. **Mâu thuẫn trong sheet** → WARNING: cùng một chỉ số được track ở hai event (ví dụ multiply/first clear vừa ở `currency_earn` vừa ở `*_paw_earn`); param tính khác cơ sở (gốc vs đã multiply).
   2. **Thiếu param để phân tích** → WARNING: first play vs replay (tỷ lệ nhận khác nhau), `level_type` (main/bonus/SI), `end_reason` (completed/timeout), `multiplier` và nguồn (ad/free), `claim_type` (manual/auto), chỉ số ngày (`active_day_index`), đơn vị của `reward_amount`.
   3. **Thiếu event** → WARNING: mỗi popup/UI trong spec cần có show + action (go/close/stay/quit/refill); màn hình có nhiều nguồn mở thì cần `source`; popup cảnh báo mất tiến trình.
   4. **Trigger logic: dùng các luật đã chốt bên dưới** để kiểm tra sheet. Sheet làm khác luật → WARNING kèm luật đúng. Không hỏi lại những điểm này.
      - **Event result:** chỉ bắn khi (a) complete màn chơi, hoặc (b) hết heart và hiện popup Level Failed. Quit / Pause về Home / thoát giữa chừng **không** bắn result.
      - **Revive main CP vs mini CP:** revive tại main checkpoint thì user chơi lại từ vị trí xa hơn so với revive tại mini checkpoint. Kiểm tra param revive/checkpoint phân biệt được hai loại này.
      - **Hoàn thành / hết mùa:** các event thuộc tính năng đó ngừng bắn; event của tính năng khác vẫn bắn bình thường.
      - **Một lần chơi đạt nhiều mốc:** mỗi milestone đạt được bắn **một event riêng**, không gộp nhiều mốc vào một event.
      - **Bỏ qua, không review, không nêu trong báo cáo:** qua 00:00 khi app đang mở / định nghĩa "ngày active"; DDA đổi levelid thì event dùng levelid nào; offline queue event với timestamp gốc.
   5. **Lệch so với spec** → WARNING: logic có trong sheet mà spec không có (hoặc ngược lại), ghi rõ nguồn cần đối chiếu Confluence bản mới.
   6. **Lỗi nhỏ** → WARNING: chính tả, thiếu mô tả ở cột Trigger Logic.

## Đầu ra
- Danh sách WARNING theo các nhóm trên, xếp theo ưu tiên (mâu thuẫn trước). Mỗi WARNING gồm: nhóm · tab/dòng · event/param cụ thể · vấn đề · đề xuất sửa (với nhóm 4 thì dẫn luật đã chốt).
- Cuối cùng hỏi: thêm cột "QA Review" ngay trong tab gốc hay tạo tab riêng. **Không sửa nội dung gốc** khi chưa được đồng ý. Trước khi ghi vào Google Sheet, đọc skill google-workspace.