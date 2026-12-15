--!strict
-- Kiểu dữ liệu dùng chung. Claude giữ file này; Codex chỉ đọc.
-- v0: kiểu cho luật asset và file meta. Kiểu gameplay (WeaponDef, EnemyDef, ...) thêm ở C0.1.

-- Tên một màu trong assets/palette.json.
export type PaletteKey =
	"snow"
	| "ice"
	| "night"
	| "steel"
	| "parka_red"
	| "signal_orange"
	| "kip_feather"
	| "fur_cream"
	| "beak"
	| "boot_black"
	| "merc_khaki"
	| "machine_yellow"
	| "storm_violet"

-- Mỗi màu có 3 sắc độ.
export type PaletteShade = "base" | "shadow" | "light"

-- Kích thước theo stud, trục Roblox: x ngang, y cao, z sâu.
export type Size3 = { x: number, y: number, z: number }

export type AssetCategory =
	"character" -- Kip và NPC
	| "enemy"
	| "boss"
	| "weapon"
	| "prop_small"
	| "prop_large"

-- Luật cho một phần (MeshPart) của model.
export type PartRule = {
	name: string,
	-- Kích thước mục tiêu và sai số cho phép (0.1 = ±10%).
	size: Size3,
	tolerance: number,
	-- Khoảng chiều cao tính từ đáy chân (y thấp nhất, y cao nhất).
	yRange: { number },
	colors: { PaletteKey },
	optional: boolean?,
	note: string?,
}

export type AttachmentRule = {
	name: string,
	part: string,
	note: string,
}

export type Motor6DRule = {
	part0: string,
	part1: string,
}

export type CharacterRule = {
	id: string,
	height: number,
	rootSize: Size3,
	maxTris: number,
	parts: { PartRule },
	accessories: { PartRule },
	attachments: { AttachmentRule },
	motors: { Motor6DRule },
}

-- File meta Codex xuất kèm mỗi model: assets/export/<id>.meta.json.
-- Validator đọc file này để kiểm tra mà không cần mở Blender hay Studio.
export type AssetMeta = {
	id: string,
	category: AssetCategory,
	contractVersion: number,
	-- "blockout" = bản khối thô (chưa cần phụ kiện, Attachment); "final" = bản hoàn chỉnh. Mặc định "final".
	stage: ("blockout" | "final")?,
	-- Script tạo ra model, ví dụ "assets/source/char_kip.py".
	generator: string,
	trisTotal: number,
	bounds: Size3,
	parts: {
		{
			name: string,
			tris: number,
			size: Size3,
			minY: number,
			maxY: number,
			colors: { PaletteKey },
		}
	},
	attachments: {
		{
			name: string,
			part: string,
			-- Vị trí theo stud, trục Roblox, gốc ở giữa đáy chân.
			position: Size3,
		}
	},
}

return {}
