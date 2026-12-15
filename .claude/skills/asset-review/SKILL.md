---
name: asset-review
description: Dùng khi review hoặc tự kiểm tra một model/asset của Coldfeather (PR codex/*, ảnh render, file meta) trước khi Tuán duyệt.
---

# Review asset

Đối chiếu với phiếu demo đã duyệt, brief, `src/Shared/Contracts/Assets.luau` và art bible.

## Checklist

1. **Phạm vi:** PR chỉ sửa file có trong brief; CI "Vùng sở hữu file" xanh.
2. **Tái tạo được:** có script nguồn trong `assets/source/`; chạy lại ra đúng model.
3. **Validator xanh:** `lune run tools/validate` đạt; số tam giác dưới `Assets.MaxTris`.
4. **Tỉ lệ:** ảnh `scale.png` hoặc ảnh AssetGallery cạnh Kip (cao 4 stud) đúng tỉ lệ; kích thước khớp hợp đồng.
5. **Pivot và hướng:** gốc ở giữa đáy; mặt trước về LookVector (-Z Roblox). Súng: Muzzle ở đầu nòng, Grip ở báng. Phần bên phải của nhân vật ở +X Roblox.
6. **Tên:** model = ID; tên phần và Attachment đúng `Assets.luau`.
7. **Màu:** chỉ palette; một material atlas; Neon chỉ storm_violet/signal_orange; cam chỉ cho thứ tương tác được hoặc nguồn nhiệt; parka_red chỉ của Kip.
8. **Đọc được từ trên cao:** ảnh `topdown.png` (nghiêng 55 độ, cách 35 stud) vẫn nhận ra là gì, thuộc phe nào.
9. **Phong cách:** low-poly vát cạnh thô, khối tròn cho sinh vật, góc cạnh cho đồ nhân tạo, không chi tiết dưới 0,2 stud.
10. **Không giống** nhân vật hay art của game khác.
11. **Bằng chứng:** PR có đủ ảnh và output lệnh tự kiểm tra.

Ghi góp ý gộp một lần, đánh số, có số đo ("nòng dài thêm 0,2 stud"), không chung chung ("làm đẹp hơn").
