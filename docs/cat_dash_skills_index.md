# Cat Dash – Danh mục skill (tạo ngày 07/12/2026)

Các yêu cầu lặp lại trong project CAT DASH_KAPU đã được đóng gói thành skill. Nguồn sự thật chung: `claude/cat_dash_feature_logic.md`.

| Skill | Dùng khi | Đầu vào | Đầu ra |
|---|---|---|---|
| `cat-dash-spec-digest` | Tổng hợp / cập nhật logic tính năng từ Confluence space GS | Link trang GCDAA hoặc tên feature | Cập nhật `cat_dash_feature_logic.md` + danh sách ⚠️ lệch giữa các doc |
| `cat-dash-tracking-review` | Review sheet event tracking của một feature | Link Google Sheet | Danh sách mâu thuẫn, thiếu event/param, trigger chưa rõ; tuỳ chọn cột "QA Review" |
| `cat-dash-build-test` | Test build qua MCP GMTool3, lập checklist test | Build, thiết bị, feature | Hướng dẫn kết nối (nếu chưa có tool) / bảng Pass-Fail-Cần confirm |
| `cat-dash-git-sync` | Push thư mục CAT DASH lên GitHub `quocthama/CatDash` | Phạm vi push | Commit tài liệu + ảnh; bỏ video, `Tool/`, secret |

## Quy ước chung
- Viết tiếng Việt; giữ nguyên tên config key và text UI tiếng Anh.
- Không ghi token / API key (GMTool3 Bearer, `google-services-desktop.json`) vào file hay repo.
- Không sửa nội dung gốc (sheet, spec) khi chưa được đồng ý.

## Việc còn treo (từ các chat trước)
- Push GitHub: chờ cấp quyền push (Claude GitHub App) và chốt phạm vi.
- GMTool3: chưa kết nối được; cần chạy trong Claude Desktop trên LAN/VPN.
- Sheet Paw Trail: chờ chọn ghi "QA Review" vào tab gốc hay tab riêng.
