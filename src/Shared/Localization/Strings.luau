--!strict
-- Bảng chuỗi duy nhất của game. Mỗi khóa có tiếng Anh (en, ngôn ngữ gốc) và tiếng Việt (vi).
-- Ngôn ngữ khác do Roblox dịch tự động từ file CSV (xem docs/localization.md).
--
-- Quy ước:
--   * Khóa: khu_vuc.ten_ngan, chữ thường, snake_case (ví dụ "hud.ammo", "loot.take_all").
--   * Tham số có tên trong ngoặc nhọn: "{count}". en và vi phải có cùng bộ tham số.
--   * Không ghép câu bằng cách nối chuỗi trong code.
--   * Giữ theo thứ tự bảng chữ cái của khóa.

export type Entry = {
	en: string,
	vi: string,
	-- Gợi ý cho người dịch: chữ hiện ở đâu, dài tối đa bao nhiêu.
	context: string?,
}

local Strings: { [string]: Entry } = {
	["controls.bag"] = {
		en = "Tab: backpack",
		vi = "Tab: túi đồ",
		context = "Bảng phím góc trái trên",
	},
	["controls.heal"] = {
		en = "H: use bandage",
		vi = "H: dùng băng gạc",
	},
	["controls.interact"] = {
		en = "Hold E: open",
		vi = "Giữ E: mở",
	},
	["controls.move"] = {
		en = "WASD: move",
		vi = "WASD: di chuyển",
	},
	["controls.reload"] = {
		en = "R: reload",
		vi = "R: nạp đạn",
	},
	["controls.shoot"] = {
		en = "Left click: shoot",
		vi = "Chuột trái: bắn",
	},
	["controls.sprint"] = {
		en = "Shift: sprint",
		vi = "Shift: chạy nhanh",
	},
	["controls.zoom"] = {
		en = "Mouse wheel: zoom",
		vi = "Lăn chuột: phóng to, thu nhỏ",
	},
	["hud.ammo"] = {
		en = "{mag} / {reserve}",
		vi = "{mag} / {reserve}",
		context = "Số đạn trong băng / dự trữ, góc dưới phải",
	},
	["hud.extract_distance"] = {
		en = "Extraction {distance} m",
		vi = "Điểm thoát {distance} m",
		context = "Nhãn cạnh mũi tên chỉ điểm thoát",
	},
	["hud.extracting"] = {
		en = "Extracting... {seconds}",
		vi = "Đang thoát... {seconds}",
		context = "Trên thanh tiến độ thoát; seconds là số giây còn lại, ví dụ 3.2",
	},
	["hud.healing"] = {
		en = "Bandaging...",
		vi = "Đang băng bó...",
	},
	["hud.health"] = {
		en = "{current} / {max}",
		vi = "{current} / {max}",
		context = "Máu hiện tại / tối đa",
	},
	["hud.reloading"] = {
		en = "Reloading",
		vi = "Đang nạp",
		context = "Thay cho số đạn khi đang nạp",
	},
	["hud.timer"] = {
		en = "{minutes}:{seconds}",
		vi = "{minutes}:{seconds}",
		context = "Đồng hồ trận, giữa trên",
	},
	["hud.version"] = {
		en = "Version {version}",
		vi = "Phiên bản {version}",
		context = "Góc dưới phải màn hình, chữ nhỏ",
	},
	["inventory.close_hint"] = {
		en = "Press Tab to close",
		vi = "Bấm Tab để đóng",
	},
	["inventory.empty"] = {
		en = "Your backpack is empty",
		vi = "Túi đang trống",
	},
	["inventory.slots"] = {
		en = "{used} / {capacity} slots",
		vi = "{used} / {capacity} ô",
	},
	["inventory.title"] = {
		en = "Backpack",
		vi = "Túi đồ",
		context = "Tiêu đề cửa sổ túi",
	},
	["inventory.total_value"] = {
		en = "Total value: {value}",
		vi = "Tổng giá trị: {value}",
	},
	["item.ammo_pistol_box.name"] = {
		en = "Pistol ammo box",
		vi = "Hộp đạn súng lục",
	},
	["item.item_circuit_board.name"] = {
		en = "Circuit board",
		vi = "Bo mạch",
	},
	["item.item_copper_wire.name"] = {
		en = "Copper wire",
		vi = "Dây đồng",
	},
	["item.item_old_battery.name"] = {
		en = "Old battery",
		vi = "Pin cũ",
	},
	["item.item_storm_core_shard.name"] = {
		en = "Storm core shard",
		vi = "Mảnh lõi bão",
	},
	["item.med_bandage.name"] = {
		en = "Bandage",
		vi = "Băng gạc",
	},
	["item.value"] = {
		en = "Value {value}",
		vi = "Giá {value}",
		context = "Giá một món, dưới tên trong ô đồ",
	},
	["loot.bag"] = {
		en = "Dropped bag",
		vi = "Túi rơi",
		context = "Tên vật trên nút giữ E",
	},
	["loot.close"] = {
		en = "Close",
		vi = "Đóng",
	},
	["loot.crate"] = {
		en = "Supply crate",
		vi = "Thùng tiếp tế",
		context = "Tên vật trên nút giữ E và tiêu đề cửa sổ",
	},
	["loot.empty"] = {
		en = "Nothing left",
		vi = "Không còn gì",
	},
	["loot.open"] = {
		en = "Open",
		vi = "Mở",
		context = "Chữ trên nút giữ E",
	},
	["loot.take_all"] = {
		en = "Take all",
		vi = "Lấy hết",
	},
	["loot.take_hint"] = {
		en = "Click an item to take it",
		vi = "Bấm vào món đồ để lấy",
	},
	["result.dead.subtitle"] = {
		en = "Everything in your backpack is lost.",
		vi = "Mọi thứ trong túi đã mất.",
	},
	["result.dead.title"] = {
		en = "You went down",
		vi = "Bạn đã gục",
		context = "Tiêu đề lớn màn kết quả",
	},
	["result.extracted.subtitle"] = {
		en = "You made it out with your loot.",
		vi = "Bạn đã mang đồ về an toàn.",
	},
	["result.extracted.title"] = {
		en = "Extracted!",
		vi = "Thoát thành công!",
		context = "Tiêu đề lớn màn kết quả",
	},
	["result.items_kept"] = {
		en = "Brought back",
		vi = "Mang về",
	},
	["result.items_lost"] = {
		en = "Lost",
		vi = "Đã mất",
	},
	["result.kills"] = {
		en = "Enemies down: {count}",
		vi = "Hạ địch: {count}",
	},
	["result.no_items"] = {
		en = "Nothing",
		vi = "Không có gì",
	},
	["result.play_again"] = {
		en = "Play again",
		vi = "Chơi lại",
		context = "Nút lớn",
	},
	["result.time"] = {
		en = "Time: {minutes}:{seconds}",
		vi = "Thời gian: {minutes}:{seconds}",
	},
	["result.timeout.subtitle"] = {
		en = "The storm closed in. Everything in your backpack is lost.",
		vi = "Bão ập tới. Mọi thứ trong túi đã mất.",
	},
	["result.timeout.title"] = {
		en = "Time's up",
		vi = "Hết giờ",
		context = "Tiêu đề lớn màn kết quả",
	},
	["toast.ammo_added"] = {
		en = "+{count} ammo",
		vi = "+{count} viên đạn",
	},
	["toast.bag_full"] = {
		en = "Backpack full",
		vi = "Túi đầy",
	},
	["toast.full_health"] = {
		en = "Health is already full",
		vi = "Máu đang đầy",
	},
	["toast.healed"] = {
		en = "+{amount} health",
		vi = "+{amount} máu",
	},
	["toast.no_bandage"] = {
		en = "No bandage",
		vi = "Không có băng gạc",
	},
	["toast.picked"] = {
		en = "Picked up {item}",
		vi = "Đã nhặt {item}",
	},
}

return table.freeze(Strings)
