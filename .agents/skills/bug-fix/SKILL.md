---
name: bug-fix
description: Dùng khi sửa bất kỳ lỗi nào trong Coldfeather (code, dữ liệu hay asset). Tái hiện, viết test đỏ, sửa, test xanh, ghi nguyên nhân gốc.
---

# Sửa bug

## Mức độ và thời hạn

| Mức | Ví dụ | Thời hạn |
|---|---|---|
| P0 | Mất/nhân đôi đồ, server sập, gian lận được, không vào được game | Dừng mọi task mới, sửa trong ngày |
| P1 | Tính năng chính hỏng (không thoát được, không mua được) | Trước task mới, 1-2 buổi |
| P2 | Lỗi nhỏ có cách né (địch kẹt tường, UI lệch) | Trước demo giai đoạn |
| P3 | Hình ảnh, chữ, cảm giác | Gom cuối giai đoạn |

## Các bước

1. Bug phải có GitHub Issue theo mẫu (bước tái hiện, mong đợi, thực tế, log/ảnh, mức độ, phiên bản game). Chưa có thì tạo.
2. Tái hiện được lỗi. Không tái hiện được thì ghi lại đã thử gì và hỏi thêm thông tin, không đoán mò.
3. Viết test tái hiện lỗi, chạy thấy **đỏ**:
   - Logic thuần: `tests/<Tên>.spec.luau` (Lune).
   - Dữ liệu/asset: thêm file mẫu hỏng vào `tools/fixtures/` hoặc thêm luật vào validator.
   - Code cần engine: kịch bản smoke test qua Studio MCP, ghi các bước.
4. Sửa nguyên nhân gốc, không vá triệu chứng.
5. Chạy lại test, thấy **xanh**. Chạy toàn bộ `lune run tests/run`.
6. PR ghi một dòng "Nguyên nhân gốc: ...", link Issue.

## Cấm

- Xóa, tắt, nới lỏng test để CI xanh.
- Sửa 2 lần chưa xong vẫn thử tiếp: dừng, viết phân tích nguyên nhân, hỏi Tuán.
- Bug ở vùng người khác: báo người đó (asset/dữ liệu là Codex, code là Claude), không tự sửa.
