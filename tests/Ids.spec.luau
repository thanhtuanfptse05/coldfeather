--!strict
local Ids = require("../src/Shared/Contracts/Ids")

return function(t)
	t.test("ID đúng quy ước được chấp nhận", function()
		for _, id in { "char_kip", "wpn_pistol_basic", "enemy_seal_merc", "prop_loot_crate", "ammo_9mm" } do
			t.ok(Ids.isValid(id), `{id} phải hợp lệ`)
		end
	end)

	t.test("ID sai quy ước bị từ chối", function()
		for _, id in
			{
				"",
				"kip",
				"Char_kip",
				"char-kip",
				"char_",
				"char__kip",
				"char_kip_",
				"pistol_basic",
				"wpn_Pistol",
				"wpn pistol",
				string.rep("a", 50),
			}
		do
			t.ok(not Ids.isValid(id), `{id} phải bị từ chối`)
		end
	end)

	t.test("kindOf trả đúng loại", function()
		t.eq(Ids.kindOf("wpn_smg"), "wpn")
		t.eq(Ids.kindOf("enemy_drone_guard"), "enemy")
		t.eq(Ids.kindOf("sai"), nil)
	end)
end
