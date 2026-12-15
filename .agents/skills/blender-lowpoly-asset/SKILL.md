---
name: blender-lowpoly-asset
description: Dùng khi dựng, xuất hoặc render một model 3D cho Coldfeather bằng script Blender (assets/source/*.py).
---

# Dựng model low-poly bằng script Blender

## Nguyên tắc

- Model sinh hoàn toàn từ script `assets/source/<id>.py`; chạy `blender -b -P assets/source/<id>.py` (không giao diện). Không chỉnh tay trong Blender rồi lưu.
- Hàm dùng chung đặt trong `assets/source/lib/cf_blender.py` và import bằng cách thêm thư mục `lib` vào `sys.path` ở đầu script.
- Script bắt đầu bằng dọn scene (xóa mọi object, mesh, material thừa) để chạy lại luôn ra cùng kết quả.

## Hình khối

- Low-poly stylized: trụ/cầu ít cạnh (8 cạnh quanh thân là chuẩn), vát cạnh 1 đoạn (bevel segments = 1) cho khối lớn.
- Sinh vật tròn trịa; đồ nhân tạo góc cạnh.
- Không chi tiết nhỏ hơn 0,2 stud.
- Mesh kín, đủ dày (không mặt phẳng một lớp), normal hướng ra ngoài (`bpy.ops.mesh.normals_make_consistent`), không N-gon: tam giác hóa trước khi xuất (modifier Triangulate hoặc `bmesh.ops.triangulate`).
- Áp dụng (apply) mọi transform và modifier trước khi xuất.

## Trục, đơn vị, gốc

- 1 đơn vị Blender = 1 stud.
- Mặt trước nhìn về -Y trong Blender. Bên phải của nhân vật ở -X Blender (= +X Roblox).
- Gốc của model ở giữa đáy (z = 0 là mặt đất).
- Khi ghi meta: đổi sang trục Roblox (x Roblox = -x Blender, y Roblox = z Blender, z Roblox = y Blender), làm tròn 3 chữ số.

## Màu bằng palette atlas

- Một material duy nhất dùng ảnh `assets/palette_atlas.png` (Image Texture, Interpolation = Closest).
- Gán UV của cả mặt vào giữa ô đặc: hàng `row` của màu trong `palette.json`, cột shadow (u 8/256), base (24/256) hoặc light (40/256); v = 1 - (16*row + 8)/256.
- Mảng màu sáng dần: trải UV dọc dải chuyển màu x 64-191 của hàng đó.
- Ghi lại mỗi phần dùng key màu nào để đưa vào meta.

## Xuất FBX cho Roblox

Theo https://create.roblox.com/docs/art/modeling/export-requirements :
- `bpy.ops.export_scene.fbx(filepath=..., use_selection=True, object_types={'MESH'}, apply_scale_options='FBX_SCALE_UNITS', path_mode='COPY', embed_textures=True, mesh_smooth_type='FACE')`
- Mỗi phần là một object riêng, tên đúng hợp đồng (thành tên MeshPart).
- Kiểm tra sau lần xuất đầu: nhập vào Studio cao đúng số stud. Nếu sai, sửa cài đặt trong `cf_blender.py` một lần cho mọi model, không sửa từng model.

## Render

- 1024 x 1024, nền xám nhạt trơn, đèn mặt trời nghiêng có bóng + ánh sáng môi trường. Engine Eevee hoặc Workbench (nhanh, đủ để duyệt dáng).
- 4 góc chuẩn: `front.png`, `side.png` (từ bên phải nhân vật), `back.png` (trực giao, ngang ngực), `topdown.png` (phối cảnh nghiêng 55 độ, cách 35 stud, giống camera trong game). Thêm `scale.png`: đứng cạnh cột 4 stud trên sàn lưới 1 stud.
- Lưu vào `assets/renders/<id>/`.

## Meta

Ghi `assets/export/<id>.meta.json` theo kiểu `AssetMeta` (`src/Shared/Contracts/Types.luau`): đếm tam giác sau khi tam giác hóa, đo bounding box từng phần từ mesh thật. Không chép số từ brief.
