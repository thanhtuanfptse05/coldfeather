# Coldfeather

Game Roblox top-down PvE extraction shooter, co-op 1-4 người. Kip, vịt biển mặc parka đỏ, đột nhập trạm nghiên cứu vùng cực Trạm Chín: nhặt đồ, giữ ấm, rút về lò sưởi.

## Cài lần đầu (một máy mới)

1. Cài [Roblox Studio](https://create.roblox.com/), Git, [Git LFS](https://git-lfs.com/), VS Code, Blender 4.x.
2. Cài [Rokit](https://github.com/rojo-rbx/rokit): tải bản mới nhất ở trang Releases, giải nén, chạy `rokit self-install`, rồi mở lại terminal.
3. Trong Studio: cài plugin Rojo (cách dễ nhất: sau bước 5 chạy `rojo plugin install`).
4. Trong VS Code: cài các tiện ích được gợi ý khi mở thư mục (Rojo, Luau Language Server, selene, StyLua).
5. Lấy code và công cụ:
   ```
   git lfs install
   git clone https://github.com/thanhtuanfptse05/coldfeather
   cd coldfeather
   rokit install
   wally install
   ```

## Chạy game trong Studio

```
rojo serve
```

Mở Studio, tạo place **Baseplate**, bấm **Rojo › Connect**, rồi bấm **Play**. Output có:

```
[Coldfeather] Server started v0.0.1 (...)
[Coldfeather] Client started v0.0.1 (...)
```

và góc dưới phải màn hình có chữ "Phiên bản 0.0.1" (hoặc "Version 0.0.1" nếu Roblox của bạn để tiếng Anh).

## Kiểm tra trước khi mở PR

```
stylua --check src tests tools
selene src tests tools
lune run tests/run
rojo build default.project.json --output build/Coldfeather.rbxl
```

CI trên GitHub chạy đủ các bước này cùng `luau-lsp analyze` (strict) cho mọi PR.

## Ai làm gì

- `CLAUDE.md`: luật cho Claude Code (toàn bộ code, hợp đồng, brief).
- `AGENTS.md`: luật cho Codex (model 3D, asset, dữ liệu, validator).
- `docs/OWNERSHIP.md`: thư mục nào của ai.
- `docs/demos/`: phiếu demo, duyệt trước khi làm. `docs/tasks/`: brief giao việc cho Codex.
