--!strict
-- Số liệu TẠM của bản chơi thử CP1 (map xám). Chỉnh ở đây để thử nhịp chơi.
-- Sẽ được thay bằng Data/Weapons, Data/Enemies, Data/Items, Data/LootTables của Codex (X0.5, X1.4).
-- Tên hiển thị là khóa chuỗi (Localization/Strings), không phải chữ.

export type ItemKind = "heal" | "ammo" | "valuable"

export type ItemDef = {
	id: string,
	nameKey: string,
	kind: ItemKind,
	-- Giá bán (đơn vị tiền tạm), dùng để tính tổng giá trị túi.
	value: number,
	-- Màu ô đồ trong UI, theo bảng màu art bible.
	color: { number },
	-- Hồi máu (băng gạc) hoặc số viên đạn (hộp đạn).
	amount: number?,
}

export type LootEntry = { itemId: string, weight: number }

export type LootTable = {
	-- Số món mỗi lần mở (ngẫu nhiên trong khoảng, gồm cả hai đầu).
	minItems: number,
	maxItems: number,
	entries: { LootEntry },
}

local Config = {}

-- Trận
Config.RaidSeconds = 480 -- 8 phút
Config.ExtractSeconds = 5 -- đứng trong vòng thoát liên tục
Config.ExtractRadius = 8
Config.SpawnProtectionSeconds = 3 -- quái chưa bắn trong mấy giây đầu trận

-- Nhân vật
Config.WalkSpeed = 16
Config.SprintSpeed = 24
Config.MaxHealth = 100

-- Camera
Config.CameraPitchDegrees = 55
Config.CameraDistance = 50
Config.CameraMinDistance = 35
Config.CameraMaxDistance = 70
Config.CameraFollowSeconds = 0.1

-- Súng lục tạm
Config.Pistol = table.freeze({
	magSize = 12,
	startReserve = 36,
	fireInterval = 0.25, -- 4 phát/giây
	damage = 25,
	range = 120,
	spreadDegrees = 1.5,
	sprintSpreadDegrees = 4,
	reloadSeconds = 1.5,
})

-- Quái tạm "Hải Cẩu Thuê"
Config.Enemy = table.freeze({
	maxHealth = 100,
	patrolSpeed = 8,
	chaseSpeed = 14,
	patrolWaitMin = 1,
	patrolWaitMax = 3,
	sightRange = 45,
	sightFovDegrees = 120,
	hearingRange = 60,
	attackRange = 35,
	reactionSeconds = 0.6,
	shotInterval = 1.2,
	damage = 10,
	hitChance = 0.55,
	loseSightSeconds = 6,
	thinkInterval = 0.2,
	height = 5,
})

Config.BackpackCapacity = 12
Config.LootOpenDistance = 6
Config.LootKeepOpenDistance = 10
Config.BandageSeconds = 2

local function rgb(hex: string): { number }
	return {
		tonumber(string.sub(hex, 2, 3), 16) :: number,
		tonumber(string.sub(hex, 4, 5), 16) :: number,
		tonumber(string.sub(hex, 6, 7), 16) :: number,
	}
end
Config.rgb = rgb

-- Màu theo bảng màu art bible (base).
Config.Colors = table.freeze({
	snow = rgb("#EEF3F6"),
	snowShadow = rgb("#C9D9E3"),
	ice = rgb("#8FC3DC"),
	night = rgb("#1E2B3C"),
	steel = rgb("#6E7B86"),
	steelShadow = rgb("#525D67"),
	parkaRed = rgb("#D6402F"),
	signalOrange = rgb("#F28A1E"),
	signalOrangeShadow = rgb("#C96E10"),
	bootBlack = rgb("#1C1F24"),
	mercKhaki = rgb("#7D7A4E"),
	machineYellow = rgb("#E0B12A"),
	stormViolet = rgb("#7B5CD6"),
	furCream = rgb("#E9DCC3"),
})

local Items: { [string]: ItemDef } = {
	med_bandage = {
		id = "med_bandage",
		nameKey = "item.med_bandage.name",
		kind = "heal",
		value = 30,
		color = rgb("#E9DCC3"),
		amount = 35,
	},
	ammo_pistol_box = {
		id = "ammo_pistol_box",
		nameKey = "item.ammo_pistol_box.name",
		kind = "ammo",
		value = 20,
		color = rgb("#E0B12A"),
		amount = 24,
	},
	item_copper_wire = {
		id = "item_copper_wire",
		nameKey = "item.item_copper_wire.name",
		kind = "valuable",
		value = 40,
		color = rgb("#C96E10"),
	},
	item_old_battery = {
		id = "item_old_battery",
		nameKey = "item.item_old_battery.name",
		kind = "valuable",
		value = 80,
		color = rgb("#6E7B86"),
	},
	item_circuit_board = {
		id = "item_circuit_board",
		nameKey = "item.item_circuit_board.name",
		kind = "valuable",
		value = 150,
		color = rgb("#5E9DBB"),
	},
	item_storm_core_shard = {
		id = "item_storm_core_shard",
		nameKey = "item.item_storm_core_shard.name",
		kind = "valuable",
		value = 400,
		color = rgb("#7B5CD6"),
	},
}
Config.Items = table.freeze(Items)

local LootTables: { [string]: LootTable } = {
	-- Khu A "Kho container": đồ thường.
	zone_a = {
		minItems = 2,
		maxItems = 3,
		entries = {
			{ itemId = "med_bandage", weight = 30 },
			{ itemId = "ammo_pistol_box", weight = 30 },
			{ itemId = "item_copper_wire", weight = 30 },
			{ itemId = "item_old_battery", weight = 10 },
		},
	},
	-- Khu B "Sân trạm": khá hơn.
	zone_b = {
		minItems = 2,
		maxItems = 4,
		entries = {
			{ itemId = "med_bandage", weight = 25 },
			{ itemId = "ammo_pistol_box", weight = 20 },
			{ itemId = "item_copper_wire", weight = 20 },
			{ itemId = "item_old_battery", weight = 20 },
			{ itemId = "item_circuit_board", weight = 15 },
		},
	},
	-- Khu C "Tháp ăng-ten": xa nhất, có lõi bão.
	zone_c = {
		minItems = 3,
		maxItems = 4,
		entries = {
			{ itemId = "med_bandage", weight = 20 },
			{ itemId = "ammo_pistol_box", weight = 15 },
			{ itemId = "item_old_battery", weight = 20 },
			{ itemId = "item_circuit_board", weight = 25 },
			{ itemId = "item_storm_core_shard", weight = 20 },
		},
	},
	-- Túi rơi khi hạ quái.
	enemy_drop = {
		minItems = 1,
		maxItems = 2,
		entries = {
			{ itemId = "ammo_pistol_box", weight = 40 },
			{ itemId = "med_bandage", weight = 30 },
			{ itemId = "item_copper_wire", weight = 20 },
			{ itemId = "item_old_battery", weight = 10 },
		},
	},
}
Config.LootTables = table.freeze(LootTables)

return table.freeze(Config)
