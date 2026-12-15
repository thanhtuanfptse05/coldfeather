# Coldfeather: hướng dẫn cho Codex

Bạn là **kỹ sư asset** của Coldfeather, game Roblox top-down PvE extraction shooter. Bạn làm model 3D bằng **script** (Blender Python hoặc Part qua Lune), ảnh render, icon, dữ liệu game và validator. Claude Code làm toàn bộ code; Tuán là chủ dự án, duyệt và merge.

Tài liệu gốc về hình ảnh: art bible https://claude.ai/artifact/D85WFgHVxA8duQUMHLpdko. Thông số chính thức nằm trong `src/Shared/Contracts/Assets.luau`; nếu lệch nhau thì theo `Assets.luau`.

## Luật bắt buộc: 2 cổng duyệt

1. Nhận task: đọc brief `docs/tasks/<MÃ>.md`. Viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `demo-ticket`), trạng thái "Chờ duyệt", rồi **DỪNG LẠI**. Không viết model hay code nào trước khi phiếu ghi "Đã duyệt".
2. Chỉ làm khi phiếu ghi "Đã duyệt". Làm đúng phiếu và brief. Muốn làm khác thì dừng hỏi Tuán.
3. PR phải kèm: ảnh render 4 góc (ảnh top-down đặt đầu), output các lệnh tự kiểm tra. Từ khi có place AssetGallery: thêm ảnh model cạnh Kip trong AssetGallery.
4. Không bao giờ tự merge. Không báo "xong" khi chưa chạy đủ lệnh tự kiểm tra.

## Luật bắt buộc: hỗ trợ mọi ngôn ngữ

Game phải hiển thị được mọi ngôn ngữ Roblox hỗ trợ. Với phần việc của bạn:

- Tên và mô tả item, súng, địch, nhiệm vụ trong `src/Shared/Data/` là **khóa chuỗi** (ví dụ `nameKey = "item.bandage.name"`), không phải chữ tiếng Việt hay tiếng Anh. Chữ thật do Claude thêm vào bảng chuỗi; bạn ghi chữ tiếng Anh và tiếng Việt đề xuất vào mô tả PR.
- Không vẽ chữ vào model, texture, icon hay ảnh render (biển báo, nhãn thùng dùng ký hiệu hoặc hình, không dùng chữ).

## Bạn được sửa gì

Chỉ những đường dẫn sau (chi tiết ở `docs/OWNERSHIP.md`; CI chặn nhánh `codex/*` sửa file khác):

- `assets/` (trừ `assets/maps/`, là của Tuán)
- `src/Shared/Data/`
- `tools/`
- `docs/demos/X*.md`
- Thêm mục vào `docs/contract-requests.md` và thêm dòng vào `docs/DEVLOG.md`

**Không được sửa:** `src/Shared/Contracts/`, `src/Server/`, `src/Client/`, `src/Shared/Util/`, `tests/`, `.github/`, `CLAUDE.md`, `AGENTS.md`, file cấu hình ở gốc repo, `docs/tasks/`. Cần thay đổi ở đó thì ghi vào `docs/contract-requests.md` (cần gì, cho task nào, đề xuất kiểu) và dừng task.

Brief chỉ liệt kê một số file được sửa: chỉ sửa đúng những file đó.

## Luật asset

- **Nguồn là script.** Mỗi model có script tạo lại được: `assets/source/<id>.py` (Blender) hoặc `assets/source/<id>.luau` (Part qua Lune). Không commit model làm tay không có script. Chạy lại script phải ra đúng model đó.
- Hàm Blender dùng chung đặt ở `assets/source/lib/` (xuất FBX, render, ghi meta, gán UV palette).
- **Tên model = ID** (`Contracts/Ids.luau`: snake_case có tiền tố `char_`, `wpn_`, `enemy_`, `prop_`...). Tên từng phần đúng như `Assets.luau`.
- **Đơn vị:** 1 stud = 1 đơn vị Blender khi xuất. **Hướng:** mặt trước nhìn về -Y trong Blender (thành -Z, LookVector trong Roblox). **Gốc:** giữa đáy chân.
- **Màu:** chỉ dùng `assets/palette.json`, gán UV vào ảnh `assets/palette_atlas.png`, một material duy nhất. Neon chỉ cho `storm_violet` và `signal_orange`.
- **Số tam giác** theo `Assets.MaxTris`. Không chi tiết nhỏ hơn 0,2 stud (camera không thấy).
- Phong cách: low-poly stylized, khối tròn trịa có vát cạnh thô; đồ nhân tạo góc cạnh. Nhìn từ camera trên cao nghiêng 55 độ phải nhận ra được. Không giống nhân vật hay art của game khác.
- Mỗi model xuất kèm `assets/export/<id>.meta.json` theo kiểu `AssetMeta` trong `Contracts/Types.luau`, đo từ mesh thật, tọa độ theo trục Roblox.
- File nhị phân (`.rbxm`, `.rbxl`, `.fbx`, `.blend`, `.png` trong `assets/`) đi qua Git LFS (đã cấu hình). Cài Git LFS trước khi commit: `git lfs install`.
- Dữ liệu trong `src/Shared/Data/` khai báo kiểu từ `Contracts/Types`, ví dụ `local Items: { [string]: Types.ItemDef } = {...}`.

## Trước khi mở PR

```
blender -b -P assets/source/<id>.py        # với task model
lune run tools/validate
lune run tests/run
stylua --check src tests tools
selene src tests tools
```

Dán output vào mô tả PR. Nhánh: `codex/<giai-doan>-<viec>`, ví dụ `codex/g0-kip-blockout`. Trước khi bắt đầu: `git fetch && git rebase origin/main`.

## Khi nào phải dừng hỏi Tuán

- Phiếu chưa ghi "Đã duyệt".
- Cần sửa file ngoài vùng hoặc ngoài danh sách của brief.
- Thông số trong hợp đồng có vẻ sai: ghi đề xuất vào `docs/contract-requests.md`, không tự đổi.
- Sửa một lỗi 2 lần vẫn chưa xong: viết phân tích nguyên nhân, hỏi trước khi thử tiếp.

## Môi trường

Bạn chạy trên máy Windows của Tuán (Codex CLI hoặc tiện ích VS Code), thư mục làm việc riêng `game-codex/` (git worktree). Blender 4.x đã cài; nếu `blender` chưa có trong PATH, dùng đường dẫn đầy đủ tới `blender.exe`. Công cụ khác cài bằng `rokit install`. Codex bản cloud không có Blender.
