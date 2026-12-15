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

## Luật bắt buộc: hỗ trợ mọi ngôn ngữ

Tuán yêu cầu game hỗ trợ được mọi ngôn ngữ mà Roblox hỗ trợ. Từ dòng code đầu tiên:

- **Không viết cứng chữ hiển thị cho người chơi** trong code hay UI (`.Text = "Nhặt"` là sai). Mọi chữ đi qua khóa chuỗi, ví dụ `hud.ammo`, `loot.take_all`, tra bằng module dịch dùng chung `Shared/Util/Text` (`Text.get`, `Text.number`, `Text.onLanguageChanged`). Chi tiết: `docs/localization.md`.
- Nguồn chuỗi là một bảng duy nhất: tiếng Anh (`en`, ngôn ngữ gốc) và tiếng Việt (`vi`) viết tay. Bảng được nạp vào `LocalizationService` dưới dạng `LocalizationTable`, nên các ngôn ngữ khác dùng dịch tự động của Roblox và chỉnh tay dần trên Creator Dashboard. Mỗi người chơi thấy chữ theo ngôn ngữ họ chọn trong Roblox.
- Khóa chuỗi: `khu_vực.tên_ngắn`, chữ thường, snake_case. Không ghép câu bằng cách nối chuỗi; dùng tham số có tên: `"Còn {count} viên"`, vì thứ tự từ khác nhau giữa các ngôn ngữ. Số nhiều, ngày giờ, số và tiền định dạng qua module dịch, không tự ghép.
- **UI co giãn theo độ dài chữ:** chừa ít nhất 40% chiều dài cho chữ dịch (tiếng Đức, tiếng Nga dài hơn tiếng Anh nhiều), dùng `AutomaticSize`, `UITextSizeConstraint`, không cắt chữ. Icon thay chữ ở chỗ chật.
- Font phải có đủ ký tự cho tiếng Việt và để Roblox tự thay font cho chữ Trung, Nhật, Hàn, Ả Rập, Thái. Không vẽ chữ vào ảnh hay texture.
- Tên item, súng, địch trong `Data/` là khóa chuỗi (`item.bandage.name`), không phải chữ hiển thị.
- ScreenGui do code tạo đặt `AutoLocalize = false` (chữ đã dịch qua `Text.get`, tránh Roblox dịch lần hai).
- Chuỗi chỉ dành cho log, lỗi nội bộ, Output không cần dịch. Trường hợp hiếm phải gán chữ trực tiếp: ghi chú `-- i18n-ignore: <lý do>` trên cùng dòng.
- Mỗi phiếu demo có UI phải có tiêu chí "chuyển ngôn ngữ sang English và một ngôn ngữ khác, chữ không tràn, không còn chữ tiếng Việt viết cứng".

## Vùng được sửa

Xem `docs/OWNERSHIP.md`. Tóm tắt: Claude sửa `src/Server`, `src/Client`, `src/Shared/Contracts`, `src/Shared/Util`, `src/Shared/Localization`, `scripts/`, `tests/`, `docs/tasks/`, file cấu hình, `.github/`, `.claude/`, `.agents/`, `CLAUDE.md`, `AGENTS.md`.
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
src/Shared/Util/                   Loader, Log, Text (module dịch), tiện ích
src/Shared/Localization/           bảng chuỗi en/vi (Strings) và logic thuần (Format)
scripts/                           script Lune của Claude (xuất CSV dịch...)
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
