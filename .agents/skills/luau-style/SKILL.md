---
name: luau-style
description: Dùng khi viết hoặc sửa bất kỳ file Luau nào trong Coldfeather (src/, tests/, tools/). Quy ước kiểu, đặt tên, cấu trúc module.
---

# Quy ước Luau

- Dòng đầu mọi file: `--!strict`. Không để cảnh báo kiểu của luau-lsp.
- Định dạng bằng StyLua (`stylua.toml`: tab, 120 cột, ngoặc kép). Không tự căn tay.
- Đặt tên: `PascalCase` cho module, kiểu, Service/Controller; `camelCase` cho biến và hàm; `UPPER_SNAKE` cho hằng số; ID dữ liệu `snake_case` có tiền tố (`Contracts/Ids.luau`).
- Một module trả về một bảng. Service/Controller có thể có `Init(self)` (chuẩn bị, không gọi module khác) và `Start(self)` (chạy sau khi mọi Init xong).
- API mới: `task.wait`, `task.spawn`, `task.delay`, `task.defer`. Không dùng `wait`, `spawn`, `delay`, `:connect`.
- Kiểu: khai báo `export type` cho dữ liệu đi qua ranh giới module. Tránh `any`; nếu bắt buộc thì cast tại một chỗ và ghi lý do.
- Module dùng chung Studio + Lune (Contracts, logic thuần): require bằng chuỗi tương đối `require("./Types")`, không chạm `game`, `script`, `workspace`.
- Code chạy trong Studio require module khác qua instance: `require(ReplicatedStorage.Shared.Util.Log)`.
- Chữ hiển thị cho người chơi luôn qua khóa chuỗi và module dịch (xem mục "hỗ trợ mọi ngôn ngữ" trong CLAUDE.md). Log và lỗi nội bộ viết tiếng Việt được.
- Log qua `Shared/Util/Log`. Không để `print` gỡ lỗi trong PR.
- Không tạo instance mỗi frame trong vòng lặp nóng; tái sử dụng.
