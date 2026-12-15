# Đa ngôn ngữ trong Coldfeather

Luật: game hỗ trợ mọi ngôn ngữ Roblox hỗ trợ. Không viết cứng chữ hiển thị (xem `CLAUDE.md`, `AGENTS.md`).

## Cách hoạt động

1. Mọi chữ hiển thị nằm trong `src/Shared/Localization/Strings.luau`, mỗi khóa có tiếng Anh (`en`) và tiếng Việt (`vi`) viết tay.
2. Code gọi `Text.get("khoa", { tham_so = ... })` (`src/Shared/Util/Text.luau`). Module này:
   - dùng bảng dịch của game trên Roblox nếu có (gồm bản dịch tự động mọi ngôn ngữ),
   - nếu chưa có (Studio, place chưa publish, khóa mới thêm) thì dùng bảng trong repo: tiếng Việt cho người chơi tiếng Việt, tiếng Anh cho mọi người khác,
   - khóa không tồn tại thì hiện chính khóa và cảnh báo vàng trong Output.
3. Màn hình UI gọi `Text.onLanguageChanged(vẽ_lại)` để đổi chữ khi người chơi đổi ngôn ngữ, và đặt `AutoLocalize = false` cho ScreenGui để Roblox không dịch chữ lần hai.
4. CI (job Test) chặn: chữ viết cứng trong `src/Client`, `src/Server`; khóa thiếu `en` hoặc `vi`; tham số lệch giữa hai ngôn ngữ; khóa dùng trong code mà chưa có trong bảng.

## Bật dịch tự động cho mọi ngôn ngữ (Tuán làm khi publish game)

1. Chạy `lune run scripts/export-localization` (hoặc tải file `localization.csv` trong mục Artifacts của job "Build place" trên GitHub).
2. Vào Creator Dashboard › game › **Localization**: tải file CSV lên bảng dịch của game, chọn các ngôn ngữ muốn hỗ trợ và bật dịch tự động (automatic translation).
3. Mỗi lần thêm hoặc sửa chuỗi, tải lại CSV mới.

Tên menu trên Creator Dashboard có thể đổi theo thời gian; hướng dẫn chính thức: https://create.roblox.com/docs/production/localization

## Thử trong Studio

Dùng **Test › Player Emulator** (hoặc mục Language trong cài đặt Studio, tùy phiên bản) để đổi ngôn ngữ người chơi, rồi Play lại.
