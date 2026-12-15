# Phiếu demo CP1: Bản chơi thử một trận trên map xám

- **Mã task:** CP1 (bản chơi thử khối xám, gộp phần code của giai đoạn 0 và 1 ở mức tối thiểu)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-mree4m` (dựa trên nhánh của PR 1, sẽ rebase lên `main` khi PR 1 merge)
- **Trạng thái:** Đã duyệt (Tuán, 2026-12-15)

## Mục tiêu

Chơi được **một trận từ đầu đến cuối** bằng khối xám: vào trận, đi lại dưới camera nhìn từ trên xuống, bắn hạ quái biết tuần tra và đuổi theo, mở thùng nhặt đồ, chạy tới điểm thoát trước khi hết giờ, xem màn kết quả, chơi lại. Mục đích là để bạn **cảm được nhịp chơi** (bắn có sướng tay không, quái có đáng sợ không, chạy ra điểm thoát có hồi hộp không) trước khi Codex làm model thật và trước khi mình làm các hệ thống đầy đủ (túi lưới ô, lưu dữ liệu, căn cứ).

Mọi thứ trong bản này là **tạm**: hình là khối màu, số liệu nằm trong một file cấu hình để chỉnh nhanh. Phần nào giữ lại sẽ được làm lại cho chuẩn ở các task C0.x, C1.x theo kế hoạch.

## Sẽ làm

### 1. Map xám (tạo bằng code, không đụng `assets/maps/`)

- Server dựng map lúc khởi động, trong thư mục `Workspace.GreyboxMap`. Nếu Workspace đã có thư mục `Map` (map thật của bạn sau này) thì không dựng.
- Nền 200 x 200 stud màu tuyết, tường bao cao 12 stud.
- 1 điểm xuất phát ở góc nam.
- **3 khu**, mỗi khu khoảng 50 x 50 stud, có tường thấp (cao 4 stud, che được người khi núp) và khối cao (cao 10 stud, chắn tầm nhìn):
  - Khu A "Kho container" gần điểm xuất phát: 2 quái, 2 thùng.
  - Khu B "Sân trạm" giữa map: 3 quái, 2 thùng.
  - Khu C "Tháp ăng-ten" xa nhất: 3 quái, 2 thùng (thùng ở đây có đồ giá trị cao hơn).
- **2 điểm thoát** ở hai góc bắc: cột đèn màu cam `signal_orange` phát sáng cao 14 stud, vòng tròn cam bán kính 8 stud dưới đất.
- Màu theo bảng màu art bible: nền `snow`, tường `steel`, quái `merc_khaki`, thứ tương tác được `signal_orange`.

### 2. Camera và điều khiển (PC)

- Camera nhìn từ trên xuống, nghiêng 55 độ, cách nhân vật 50 stud, đi theo nhân vật mượt (trễ khoảng 0,1 giây). Hướng camera cố định (bắc ở phía trên màn hình).
- Lăn chuột: phóng to thu nhỏ trong khoảng 35 đến 70 stud.
- **WASD** đi theo hướng màn hình (W luôn là lên trên màn hình), tốc độ 16 stud/giây. **Shift** giữ để chạy nhanh 24 stud/giây. Tắt nhảy.
- Nhân vật luôn quay mặt về phía con trỏ chuột. Con trỏ là tâm ngắm.
- Nhân vật là nhân vật Roblox mặc định (chưa có Kip), cầm một khối tạm làm súng.

### 3. Bắn (một khẩu súng lục tạm)

- Chuột trái để bắn, giữ chuột không tự bắn liên tục (súng lục bán tự động).
- Băng đạn 12 viên, vào trận có sẵn 12 + 36 dự trữ. Tốc độ tối đa 4 phát/giây. Sát thương 25. Tầm 120 stud. Độ lệch 1,5 độ khi đứng, 4 độ khi chạy nhanh.
- **R** nạp đạn, mất 1,5 giây. Hết đạn trong băng thì bấm bắn tự nạp.
- Có vệt đạn, chớp lửa đầu nòng, tia lửa chỗ trúng; người khác trong server cũng thấy.
- **Server quyết định trúng hay trượt** (bắn tia từ vị trí nhân vật trên server, kiểm tra tốc độ bắn, số đạn, khoảng cách). Bắn nhanh hơn giới hạn bị chặn và ghi log.
- Dấu trúng đích ở tâm ngắm khi trúng, số sát thương bay lên ở chỗ trúng.

### 4. Quái AI đơn giản ("Hải Cẩu Thuê", khối tạm)

- Khối màu kaki cao 5 stud, có thanh máu nhỏ trên đầu khi bị bắn. 100 máu (4 phát).
- 3 trạng thái:
  - **Tuần tra:** đi lại giữa 2 đến 4 điểm trong khu của nó, tốc độ 8 stud/giây, dừng 1 đến 3 giây ở mỗi điểm.
  - **Đuổi:** thấy người chơi trong vòng 45 stud, trong góc nhìn 120 độ phía trước, không bị tường chắn. Nghe tiếng súng trong vòng 60 stud thì quay về phía đó. Tốc độ đuổi 14 stud/giây. Mất dấu 6 giây thì quay lại tuần tra.
  - **Tấn công:** trong vòng 35 stud và nhìn thấy: đứng lại, sau 0,6 giây phản xạ thì bắn, 1 phát mỗi 1,2 giây, sát thương 10, trúng khoảng 55%. Có vệt đạn màu khác súng người chơi để dễ nhìn.
- Đi tìm đường bằng `PathfindingService` để vòng qua tường.
- Chết: khối đổ xuống, sau 1 giây biến mất, để lại **túi đồ** (1 đến 2 món) mở được như thùng.
- Logic quyết định trạng thái tách riêng thành module thuần để test bằng Lune.

### 5. Thùng và nhặt đồ

- 6 thùng khối màu cam. Đứng gần (6 stud) hiện nút **giữ E 1 giây** (ProximityPrompt, chữ đi qua hệ thống dịch).
- Mở ra cửa sổ nhỏ liệt kê 2 đến 4 món ngẫu nhiên theo bảng rơi đồ của khu. Bấm từng món để lấy, hoặc nút **Lấy hết**. Cửa sổ tự đóng khi đi xa hơn 10 stud.
- Server giữ đồ trong thùng: đã lấy là mất khỏi thùng, 2 người mở cùng thùng không nhân đôi được đồ.
- **6 loại đồ tạm** (chưa có model, hiện bằng ô màu và tên):
  - Băng gạc: dùng bằng phím **H**, hồi 35 máu sau 2 giây đứng yên tương đối (bị bắn vẫn hồi).
  - Hộp đạn: tự cộng 24 viên dự trữ khi nhặt.
  - Đồ bán: dây đồng (giá 40), pin cũ (giá 80), bo mạch (giá 150), lõi bão nhỏ (giá 400, chỉ ở khu C).
- **Túi tạm dạng danh sách** 12 ô (chưa phải túi lưới ô kéo thả, đó là C1.2 và C1.6). Bấm **Tab** mở xem túi, có tổng giá trị. Túi đầy thì không nhặt được và hiện thông báo.

### 6. Trận, điểm thoát, kết quả

- Vào game là vào trận ngay. Đồng hồ trận **8 phút** (kế hoạch là 12 phút cho map thật; map xám nhỏ nên để 8, chỉnh được trong file cấu hình).
- Đứng trong vòng tròn điểm thoát **5 giây liên tục** để thoát; hiện thanh tiến độ; ra khỏi vòng thì thanh về 0. Bị bắn không làm mất tiến độ.
- 3 kết cục, mỗi kết cục một màn kết quả:
  - **Thoát thành công:** danh sách đồ mang về, tổng giá trị, thời gian, số quái hạ.
  - **Gục:** máu về 0. Hiện đồ đã mất.
  - **Hết giờ:** như gục (mất đồ), ghi "Hết giờ".
- Nút **Chơi lại**: về điểm xuất phát với túi rỗng, đầy máu, đạn như đầu trận, đồng hồ mới; quái và thùng được làm mới.
- Bản này không lưu gì giữa các lần chơi (lưu dữ liệu là việc sau).
- Tính cho 1 người chơi. Nếu 2 người cùng vào (thử trong Studio) thì không lỗi: mỗi người túi đồ và đồng hồ riêng, thùng dùng chung; map chỉ làm mới khi mọi người trong server đều đã kết thúc trận.

### 7. HUD và màn hình (mọi chữ qua hệ thống dịch, có cả en và vi)

- Góc dưới trái: thanh máu có số (ví dụ `85 / 100`).
- Góc dưới phải: đạn `9 / 36`, chữ "Đang nạp" khi nạp.
- Giữa trên: đồng hồ trận `7:42`, chuyển đỏ khi còn dưới 60 giây.
- Tâm ngắm theo chuột, dấu trúng đích, chữ báo ngắn (túi đầy, đã dùng băng gạc...).
- Hướng dẫn phím nhỏ ở góc (WASD, chuột, R, E, H, Tab) để bạn không phải nhớ.
- Mũi tên mờ ở rìa màn hình chỉ về điểm thoát gần nhất.
- Cửa sổ thùng, túi đồ, màn kết quả như mục 5 và 6.
- UI co giãn theo độ dài chữ (`AutomaticSize`), chữ dài kiểu tiếng Đức không bị cắt. Thêm chế độ thử **chữ dài giả**: bật thuộc tính `PseudoLongText` trên Workspace thì `Text.get` kéo dài mọi chữ thêm khoảng 40%, chỉ có tác dụng trong Studio. Hình thức đơn giản (khung tối bán trong suốt, chữ trắng); giao diện đẹp theo mẫu thiết kế là C0.5 và C1.6.

### 8. Kỹ thuật

- Tên Remote và kiểu tham số khai báo trong `src/Shared/Contracts/Remotes.luau`. Mọi Remote từ client đều được server kiểm tra kiểu, tần suất, khoảng cách, trạng thái.
- Số liệu tạm (súng, quái, đồ, bảng rơi, thời gian trận) nằm trong **một file** `src/Shared/Prototype/Config.luau`, có ghi chú. Khi Codex làm `Data/Weapons`, `Data/Enemies`, `Data/Items` (X0.5, X1.4) thì file này được thay thế. Không đụng `src/Shared/Data/` của Codex.
- Logic thuần (đạn và nạp, túi đồ, rơi đồ, trạng thái quái, đồng hồ và điểm thoát) tách module riêng, có test Lune.
- Không đụng `assets/`, `tools/`, `src/Shared/Data/` (Codex đang làm Kip X0.1, X0.2 ở đó).

## Không làm trong task này

- Model thật (Kip, súng, quái, thùng): vẫn là khối. Codex làm song song, nối vào ở C0.6, C1.7.
- Túi lưới ô kéo thả, xoay đồ, tooltip; ô an toàn; trang bị giáp, ba lô.
- Lưu dữ liệu (ProfileStore), căn cứ, bán đồ, chế tạo, thanh giữ ấm.
- Nhiều loại súng, nhiều loại quái, boss, robot.
- Điều khiển điện thoại và tay cầm (chỉ PC chuột phím).
- Âm thanh (chưa có, để sau; bản này im lặng trừ âm mặc định của Roblox).
- Giao diện đẹp theo mẫu: bản này UI đơn giản để thử nhịp chơi.
- Map thật của bạn (T1.1).

## File sẽ sửa

Tạo mới (vùng của Claude):

- `src/Shared/Contracts/Remotes.luau`, thêm kiểu vào `src/Shared/Contracts/Types.luau` (chỉ thêm, không đổi kiểu cũ nên không tăng version)
- `src/Shared/Prototype/Config.luau` và các module logic thuần trong `src/Shared/Prototype/` (`Gun.luau`, `Backpack.luau`, `LootRoll.luau`, `EnemyBrain.luau`, `RaidClock.luau`)
- `src/Server/Services/`: `RaidService`, `CombatService`, `EnemyService`, `LootService`; dựng map ở `src/Server/Prototype/GreyboxMap.luau`; Remote tạo qua `src/Shared/Util/Net.luau` (khi làm gộp lại cho gọn so với danh sách 6 service ban đầu)
- `src/Client/Controllers/`: `CameraController`, `CharacterController`, `WeaponController`, `EffectsController`, `HudController`, `InventoryController`, `LootController`, `RaidResultController`; dùng chung `src/Client/Prototype/` (`ClientState`, `Effects`) và `src/Client/UI/` (`Kit`, `ItemRow`)
- `src/Shared/Localization/Strings.luau` (thêm khoảng 40 khóa en + vi), `src/Shared/Util/Text.luau` và `src/Shared/Localization/Format.luau` (chế độ chữ dài giả)
- `tests/`: spec cho từng module logic thuần
- `docs/OWNERSHIP.md` (thêm dòng `src/Shared/Prototype/` thuộc Claude), `docs/DEVLOG.md` (thêm dòng)

## Cách xem (bạn tự làm, khoảng 15 phút)

1. Trong thư mục repo: `git fetch` rồi `git checkout claude/project-thread-mree4m`, `git pull`.
2. Chạy `rojo serve`, mở Studio, mở place trống, bấm **Connect** trong tiện ích Rojo.
3. Bấm **Play** (F5). Thấy: map xám trắng có tường xám, nhân vật đứng ở góc nam, camera nhìn từ trên xuống. HUD có máu `100 / 100`, đạn `12 / 36`, đồng hồ `8:00` đang đếm ngược, mũi tên chỉ điểm thoát.
4. Đi bằng WASD, giữ Shift chạy, rê chuột: nhân vật quay theo chuột, lăn chuột phóng to thu nhỏ.
5. Đi lên khu A. Quái kaki đang đi tuần; lại gần thì nó quay lại đuổi và bắn. Bắn nó bằng chuột trái: thấy dấu trúng, số sát thương, 4 phát thì nó gục và rơi túi đồ. Bấm R nạp đạn.
6. Tới thùng cam, giữ E: cửa sổ đồ hiện ra. Bấm **Lấy hết**. Bấm Tab xem túi và tổng giá trị.
7. Để bị bắn mất máu rồi bấm H dùng băng gạc: máu tăng 35.
8. Đi qua khu B, C, rồi chạy vào vòng cam ở góc bắc, đứng 5 giây: màn **Thoát thành công** liệt kê đồ và tổng giá trị.
9. Bấm **Chơi lại**, lần này cố tình để quái bắn gục: màn **Gục** hiện đồ đã mất.
10. Kiểm tra hết giờ: trong `src/Shared/Prototype/Config.luau` đổi `RaidSeconds` thành `30`, lưu (Rojo tự đồng bộ), Play lại, đứng chờ: màn **Hết giờ**. Đổi lại `480` sau khi xem.
11. Kiểm tra ngôn ngữ: Studio, tab **Test** › **Language** chọn English, Play: mọi chữ thành tiếng Anh.
12. Kiểm tra chữ dài: trong cửa sổ Explorer bấm **Workspace**, ở Properties thêm thuộc tính (Attribute) kiểu boolean tên `PseudoLongText`, đánh dấu bật, Play: mọi chữ dài thêm khoảng 40% kèm dấu lạ (giả lập tiếng Đức, tiếng Nga). Chữ vẫn nằm gọn trong khung, không bị cắt. (Studio chưa có bản dịch tự động thật nên phải giả lập như vậy.)
13. Trong Output không có dòng đỏ.

Nếu bạn muốn, mình có thể tự chạy bước 3 đến 9 trên máy bạn qua Studio MCP và quay GIF, bạn chỉ cần mở Studio.

## Bằng chứng đính trong PR

- Output `lune run tests/run`, `stylua --check`, `selene`, `luau-lsp analyze`, `rojo build`.
- Ảnh hoặc GIF trong Studio: đi lại, bắn hạ quái, mở thùng, thoát thành công, gục (nếu chạy được Studio MCP trên máy bạn; nếu không, bạn xem theo các bước trên).
- Ảnh HUD ở tiếng Việt và tiếng Anh.

## Tiêu chí đạt

- [ ] Chơi trọn một trận: vào trận, hạ ít nhất 3 quái, mở ít nhất 4 thùng, thoát thành công trước khi hết giờ
- [ ] Đủ 3 kết cục: thoát, gục, hết giờ; nút Chơi lại hoạt động, quái và thùng được làm mới
- [ ] Quái tuần tra, phát hiện, đuổi vòng qua tường, bắn lại; mất dấu thì quay về tuần tra
- [ ] Mở thùng lấy đồ, túi hiện đúng đồ và tổng giá trị; băng gạc hồi máu, hộp đạn cộng đạn
- [ ] Bắn có cảm giác phản hồi rõ (vệt đạn, dấu trúng, số sát thương)
- [ ] Đổi ngôn ngữ sang English: mọi chữ đổi theo, chữ không tràn, không còn chữ tiếng Việt viết cứng
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán

1. Đồng hồ 8 phút cho map xám được không, hay muốn đúng 12 phút như kế hoạch?
2. Quái có 100 máu (4 phát súng lục), bắn trúng khoảng 55%, mỗi phát 10 máu: thử mức này trước rồi chỉnh sau khi chơi, được không?
