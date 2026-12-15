---
name: demo-ticket
description: Dùng khi bắt đầu bất kỳ task nào của Coldfeather (code hoặc asset), và khi chuẩn bị PR để Tuán duyệt demo. Viết phiếu demo, dừng chờ duyệt, rồi làm bằng chứng demo.
---

# Phiếu demo và bằng chứng demo

Mọi task qua 2 cổng của Tuán. Không có ngoại lệ, kể cả việc nhỏ.

## Cổng 1: viết phiếu, dừng chờ duyệt

1. Đọc brief (`docs/tasks/<MÃ>.md`) hoặc dòng task trong `docs/TASKS.md` và tài liệu liên quan.
2. Chép `docs/demos/_TEMPLATE.md` thành `docs/demos/<MÃ>.md`. Điền đủ các mục:
   - **Sẽ làm**: cụ thể, có số đo (stud, tam giác, giây, số viên đạn). Không dùng tính từ mơ hồ như "đẹp", "nhẹ", "nhanh".
   - **Không làm**: những thứ Tuán có thể tưởng là có.
   - **File sẽ sửa**: đúng từng file, tất cả nằm trong vùng của mình (`docs/OWNERSHIP.md`).
   - **Cách xem**: từng bước đánh số bắt đầu từ `git checkout <nhánh>`, mỗi bước ghi sẽ thấy gì. Tuán không phải lập trình viên chuyên nghiệp: ghi rõ bấm nút nào trong Studio.
   - **Tiêu chí đạt**: checkbox đo được, Tuán tự đánh dấu được bằng mắt. Luôn có "Output không có dòng đỏ" (với code) và "CI xanh".
   - Với asset: kèm phác khối hoặc ảnh tham khảo, và kích thước so với Kip (cao 4 stud).
3. Trạng thái "Chờ duyệt". Commit phiếu, báo Tuán, rồi **dừng**. Không viết code hay model.

## Khi đang làm

- Làm đúng phiếu. Phát hiện cần làm khác (thêm file, đổi thông số, đổi cách làm): dừng, hỏi Tuán, cập nhật phiếu sau khi được đồng ý.

## Cổng 2: bằng chứng demo trong PR

- Code: ảnh hoặc GIF chơi trong Studio (qua Studio MCP nếu có), output test và lint.
- Asset: 4 ảnh render (top-down đặt đầu), ảnh cạnh Kip trong AssetGallery khi đã có, output validator.
- Chép mục "Tiêu chí đạt" của phiếu vào mô tả PR để Tuán đánh dấu.
- Không bao giờ tự merge.
