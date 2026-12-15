# Phiếu demo S0: Dựng khung dự án Coldfeather

- **Mã task:** S0 (bước chuẩn bị, trước giai đoạn 0)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-e0bj2r`
- **Trạng thái:** Đã duyệt (Tuán, 2026-12-15)

## Mục tiêu

Repo `coldfeather` có đủ khung để Claude và Codex làm song song mà không đụng nhau: mở được trong Studio qua Rojo, có công cụ ghim phiên bản, có luật chung (hợp đồng), có hướng dẫn cho từng AI, và CI tự kiểm tra mọi PR. Chưa có gameplay.

## Sẽ làm

1. **Công cụ (Rokit):** `rokit.toml` ghim bản ổn định mới nhất của rojo, wally, selene, stylua, lune, luau-lsp. Cấu hình `selene.toml`, `stylua.toml`, `.luaurc` (bật `--!strict`), `.vscode/` gợi ý tiện ích.
2. **Rojo:** `default.project.json` nối `src/Server`, `src/Client`, `src/Shared` vào ServerScriptService, StarterPlayerScripts, ReplicatedStorage. Lighting đặt sẵn theo art bible (Future, Atmosphere, Bloom, ColorCorrection).
3. **Khung code chạy được:**
   - Server tự quét thư mục `Services/` để nạp, in `[Coldfeather] Server started v0.0.1`.
   - Client tự quét `Controllers/`, in `[Coldfeather] Client started v0.0.1`, và hiện số phiên bản nhỏ ở góc dưới phải màn hình.
   - Thêm Service, Controller, màn UI mới chỉ cần đặt file vào đúng thư mục, không sửa file "tổng" nào.
4. **Hợp đồng v0** (`src/Shared/Contracts/`): `Version.luau`, `Ids.luau` (quy ước tên), `Types.luau` (khung), `Assets.luau` có luật cho nhân vật Kip (tên các phần, Motor6D, Attachment, kích thước 4 stud, tối đa 3.000 tris) và cho palette, vì Codex cần nó ngay cho model Kip. Luật súng, địch, Remote để sang C0.1 như kế hoạch.
5. **Thư mục và vùng sở hữu:** `assets/` (source, export, renders, models, maps), `src/Shared/Data/`, `tools/`, `tests/`, `docs/`. `docs/OWNERSHIP.md` ghi rõ ai sửa thư mục nào. Git LFS cho `.rbxm`, `.fbx`, `.blend`, `.png` trong `assets/`.
6. **Hướng dẫn cho AI:** `CLAUDE.md` (Claude đọc) và `AGENTS.md` (Codex đọc), viết tiếng Việt, gồm quy trình 2 cổng duyệt, luật code, luật asset, lệnh tự kiểm tra trước khi mở PR, khi nào phải dừng hỏi.
7. **Skill cho AI** (`.claude/skills/` và `.agents/skills/`): `demo-ticket`, `bug-fix`, `luau-style`, `asset-review`, và riêng Codex là `blender-lowpoly-asset`. Các skill còn lại (remote-security, profilestore-data, studio-mcp-playtest, part-model-lune) viết khi tới việc cần chúng.
8. **Mẫu tài liệu:** mẫu phiếu demo `docs/demos/_TEMPLATE.md`, mẫu brief `docs/tasks/_TEMPLATE.md`, mẫu báo bug (GitHub Issue), mẫu PR, `docs/contract-requests.md`, `docs/CHANGELOG-contracts.md`, `docs/DEVLOG.md`.
9. **Brief đầu tiên cho Codex**, theo thứ tự trong art bible:
   - `docs/tasks/X0.1.md`: `assets/palette.json` (13 màu x 3 sắc độ) + validator màu và số tris.
   - `docs/tasks/X0.2.md`: Kip bản khối thô (blockout) bằng script Blender, đúng kích thước từng phần, render 4 góc.
10. **CI (GitHub Actions)** cho mọi PR và nhánh main: `stylua --check`, `selene`, `luau-lsp analyze` (strict), test Lune, `rojo build` ra file place. Thêm bước kiểm tra vùng sở hữu: nhánh `codex/*` sửa file ngoài vùng Codex thì CI đỏ (vì Claude và Codex cùng dùng tài khoản GitHub của bạn nên CODEOWNERS không phân biệt được hai AI).
11. **README.md**: cách cài và chạy lần đầu cho máy mới.

## Không làm trong task này

Gameplay (camera, bắn, địch), UI thật, ProfileStore (thêm ở giai đoạn 2 khi cần lưu dữ liệu), map, model. Không tạo game Dev và game chính trên Roblox (bạn bấm tạo khi tới lúc publish).

## Cách xem (bạn tự làm, khoảng 10 phút)

1. Trên GitHub, mở PR: 6 dấu tích CI đều xanh (5 bước kiểm tra + vùng sở hữu file).
2. Trên máy bạn:
   ```
   git clone https://github.com/thanhtuanfptse05/coldfeather
   cd coldfeather
   git checkout claude/project-thread-e0bj2r
   rokit install
   wally install
   rojo serve
   ```
3. Mở Studio, tạo Baseplate, bấm **Connect** trong plugin Rojo, rồi bấm **Play**.
4. Trong Output thấy 2 dòng `Server started v0.0.1` và `Client started v0.0.1`, không có dòng đỏ. Góc dưới phải màn hình có chữ `v0.0.1`.
5. Đọc lướt `CLAUDE.md`, `AGENTS.md`, `docs/tasks/X0.2.md` (brief Kip).

Claude không mở được Studio từ máy chủ đám mây, nên bằng chứng Claude đính trong PR là CI xanh và kết quả `rojo build`. Phần Play trong Studio do bạn tự xem ở bước 3-4 (hoặc qua Studio MCP khi bạn đã bật).

## Tiêu chí đạt

- [ ] CI xanh cả 6 bước trên PR
- [ ] Máy bạn chạy được `rokit install`, `wally install`, `rojo serve` không lỗi
- [ ] Play trong Studio thấy 2 dòng "started" và số phiên bản, Output không có dòng đỏ
- [ ] `AGENTS.md` và brief X0.1, X0.2 đủ rõ để bạn dán cho Codex mà không cần giải thích thêm
- [ ] Mỗi thư mục có đúng một chủ trong `docs/OWNERSHIP.md`

## Cần bạn trả lời khi duyệt

1. Repo đang để **công khai** (ai cũng xem được code). Kế hoạch giả định repo riêng tư. Bạn có muốn chuyển sang Private không? (Settings › General › Danger Zone › Change visibility.) Private vẫn chạy CI miễn phí trong hạn mức hằng tháng.
