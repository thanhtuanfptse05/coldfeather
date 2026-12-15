--!strict
-- Quy ước ID cho mọi thứ trong game: snake_case, bắt đầu bằng tiền tố theo loại.
-- Tên model trong Roblox và tên file asset trùng với ID.
-- Ví dụ: wpn_pistol_basic, enemy_seal_merc, prop_loot_crate, char_kip

local Ids = {}

local Prefixes: { [string]: string } = table.freeze({
	char = "char_", -- nhân vật người chơi và NPC ở căn cứ
	wpn = "wpn_", -- súng
	ammo = "ammo_", -- đạn
	med = "med_", -- đồ hồi máu, giữ ấm
	item = "item_", -- đồ nhặt khác (linh kiện, đồ bán)
	gear = "gear_", -- giáp, ba lô, đồ mặc
	enemy = "enemy_", -- địch và boss
	prop = "prop_", -- vật trong map
	build = "build_", -- công trình căn cứ
})
Ids.Prefixes = Prefixes

-- Trả về true nếu id đúng quy ước.
function Ids.isValid(id: string): boolean
	if #id > 48 then
		return false
	end
	if not string.match(id, "^[a-z][a-z0-9]*_[a-z0-9_]+$") then
		return false
	end
	if string.find(id, "__", 1, true) or string.sub(id, -1) == "_" then
		return false
	end
	for _, prefix in Prefixes do
		if string.sub(id, 1, #prefix) == prefix and #id > #prefix then
			return true
		end
	end
	return false
end

-- Trả về tiền tố loại (ví dụ "wpn") hoặc nil nếu id sai quy ước.
function Ids.kindOf(id: string): string?
	if not Ids.isValid(id) then
		return nil
	end
	for kind, prefix in Prefixes do
		if string.sub(id, 1, #prefix) == prefix then
			return kind
		end
	end
	return nil
end

return table.freeze(Ids)
