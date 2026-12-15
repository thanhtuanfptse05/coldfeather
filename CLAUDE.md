# Coldfeather: hướng dẫn cho Claude Code

Coldfeather là game Roblox top-down PvE extraction shooter, co-op 1-4 người. Người chơi là Kip, vịt biển mặc parka đỏ, đột nhập trạm nghiên cứu vùng cực Trạm Chín, nhặt đồ, giữ ấm và rút về lò sưởi. Thiết kế hoàn toàn riêng: không dùng tên, nhân vật, art, map của game khác.

- Chủ dự án và người duyệt: **Tuán** (viết tiếng Việt; trả lời bằng tiếng Việt).
- Claude: kỹ sư chính, làm **toàn bộ code** (server, mạng, combat, AI địch, lưu dữ liệu, UI), giữ hợp đồng chung, viết brief cho Codex, review PR của Codex.
- Codex: kỹ sư asset (model 3D bằng script Blender/Lune, render, icon, dữ liệu game, validator). Codex đọc `AGENTS.md`.
- Tài liệu gốc: kế hoạch Claude + Codex https://claude.ai/artifact/1YideebFW8Vogic4WyskiJ, phân tích + lộ trình MVP https://claude.ai/artifact/VYD4SnJvAwMkD3HQEiEUMf, art bible https://claude.ai/artifact/D85WFgHVxA8duQUMHLpdko

## Luật bắt buộc: 2 cổng duyệt

1. **Trước khi làm:** viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `demo-ticket`), để "Chờ duyệt", **dừng lại**. Chỉ làm khi Tuán ghi "Đã duyệt".
2. **Làm đúng phiếu.** Muốn làm khác phiếu thì dừng hỏi Tuán, không tự quyết.
3. **Trước khi merge:** PR kèm bằng chứng demo (ảnh/GIF Studio, output test). Tuán xem theo mục "Cách xem" của phiếu và tự merge. Claude không bao giờ tự merge.

## Vùng được sửa

Xem `docs/OWNERSHIP.md`. Tóm tắt: Claude sửa `src/Server`, `src/Client`, `src/Shared/Contracts`, `src/Shared/Util`, `tests/`, `docs/tasks/`, file cấu hình, `.github/`, `.claude/`, `.agents/`, `CLAUDE.md`, `AGENTS.md`.
**Không sửa** `assets/`, `tools/`, `src/Shared/Data/` (của Codex), trừ PR đổi hợp đồng có tăng `Contracts/Version.luau`. Không bao giờ đụng `assets/maps/` (của Tuán).

## Cấu trúc

```
src/Server/Main.server.luau        điểm vào server, tự nạp Services/
src/Server/Services/               mỗi Service một file, trả về bảng có Init/Start
src/Client/Main.client.luau        điểm vào client, tự nạp Controllers/
src/Client/Controllers/            mỗi Controller một file
src/Client/UI/                     màn hình UI
src/Shared/Contracts/              hợp đồng chung với Codex (Types, Assets, Ids, Version, sau này Remotes, UIActions)
src/Shared/Data/                   dữ liệu game (Codex), khai báo kiểu từ Contracts/Types
src/Shared/Util/                   Loader, Log, tiện ích
tests/                             test Lune: tests/*.spec.luau
```

Thêm Service/Controller/màn UI: chỉ tạo file mới trong đúng thư mục, không sửa file "tổng".

## Luật code

- Mọi file Luau bắt đầu bằng `--!strict`. Không để cảnh báo kiểu.
- API mới: `task.wait/spawn/delay`, không `wait/spawn/delay`. Không dùng `:connect` cũ.
- Server không bao giờ tin client: mọi Remote client→server kiểm tra kiểu, giới hạn tần suất, quyền, khoảng cách, trạng thái (skill `remote-security` khi tới việc mạng).
- Module dùng chung giữa Studio và Lune (Contracts, logic thuần) require bằng chuỗi tương đối `require("./Types")`, không dùng `game`/`script`.
- Logic thuần (túi đồ, loot, sát thương, kinh tế) tách khỏi code cần engine để test được bằng Lune.
- Log qua `Shared/Util/Log` (tiền tố `[Coldfeather]`).
- Tên Remote, kiểu tham số chỉ khai báo trong `Contracts/Remotes.luau`.
- Sửa bug: theo skill `bug-fix` (test đỏ, sửa, test xanh, ghi nguyên nhân gốc). Không xóa hay tắt test để CI xanh.

## Hợp đồng

- Chỉ thêm trường tùy chọn: không tăng version.
- Đổi tên, xóa, đổi kiểu: tăng `Contracts/Version.luau`, ghi `docs/CHANGELOG-contracts.md`, sửa luôn các file `Data/` bị ảnh hưởng trong cùng PR.
- Xử lý `docs/contract-requests.md` của Codex trong PR riêng, vào main trước task của Codex.

## Brief cho Codex

Viết `docs/tasks/<MÃ>.md` theo `docs/tasks/_TEMPLATE.md`: mục tiêu, file được sửa, thông số bằng số đo, lệnh tự kiểm tra, khi nào dừng hỏi. Mỗi brief 1-2 giờ việc.

## Trước khi mở PR

```
stylua src tests
selene src tests tools
lune run tests/run
lune run tools/validate   # khi đã có
rojo build default.project.json --output build/Coldfeather.rbxl
```

- Nhánh: `claude/<giai-doan>-<viec>`, ví dụ `claude/g1-raid-service`. Mỗi nhánh một task.
- Mô tả PR theo `.github/pull_request_template.md`.

## Studio MCP

- Mỗi AI một cửa sổ Studio: Claude mở place game, Codex mở place AssetGallery. Ghi rõ studio_id.
- Code chỉ sửa trong repo rồi đồng bộ qua Rojo, không sửa script trực tiếp trong Studio.
- Lưu qua MCP không publish. Publish luôn do Tuán bấm.
