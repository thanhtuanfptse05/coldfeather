--!strict
-- Luật cho mọi model. Codex làm model theo file này; code của Claude chỉ tìm model theo
-- tên phần và Attachment ghi ở đây, nên thay model không phải sửa code.
-- Nguồn: art bible Coldfeather (https://claude.ai/artifact/D85WFgHVxA8duQUMHLpdko).
--
-- Quy ước chung:
--   * 1 stud = 1 đơn vị Blender khi xuất.
--   * Mặt trước nhìn về -Y trong Blender, thành -Z (LookVector) trong Roblox.
--   * Gốc tọa độ ở giữa đáy chân (y = 0 là mặt đất).
--   * Chỉ dùng màu trong assets/palette.json (PaletteKeys bên dưới).
--   * Không chi tiết nhỏ hơn 0,2 stud.

local Types = require("./Types")

type PartRule = Types.PartRule
type PaletteKey = Types.PaletteKey

local Assets = {}

Assets.MIN_DETAIL = 0.2

Assets.PaletteKeys = table.freeze({
	"snow",
	"ice",
	"night",
	"steel",
	"parka_red",
	"signal_orange",
	"kip_feather",
	"fur_cream",
	"beak",
	"boot_black",
	"merc_khaki",
	"machine_yellow",
	"storm_violet",
} :: { PaletteKey })

-- Chỉ những màu này được phát sáng (Material Neon).
Assets.NeonKeys = table.freeze({ "storm_violet", "signal_orange" } :: { PaletteKey })

-- Số tam giác tối đa cho cả model (gồm mọi phụ kiện).
Assets.MaxTris = table.freeze({
	character = 3000,
	enemy = 2000,
	boss = 8000,
	weapon = 600,
	prop_small = 300,
	prop_large = 1500,
} :: { [Types.AssetCategory]: number })

-- Giới hạn cứng của Roblox cho một mesh.
Assets.ROBLOX_MESH_TRIS_LIMIT = 20000

local function part(
	name: string,
	size: { number },
	yRange: { number },
	colors: { PaletteKey },
	extra: { optional: boolean?, note: string?, tolerance: number? }?
): PartRule
	return {
		name = name,
		size = { x = size[1], y = size[2], z = size[3] },
		tolerance = if extra and extra.tolerance then extra.tolerance else 0.1,
		yRange = yRange,
		colors = colors,
		optional = if extra then extra.optional else nil,
		note = if extra then extra.note else nil,
	}
end

-- Kip, nhân vật chính. Mọi nhân vật và địch đều so với Kip cao 4 stud.
Assets.Kip = table.freeze({
	id = "char_kip",
	height = 4,
	rootSize = { x = 2.2, y = 4, z = 2 },
	maxTris = 3000,
	parts = {
		part("LeftFoot", { 0.6, 0.4, 0.8 }, { 0, 0.4 }, { "boot_black" }, { note = "Ủng, mũi hơi nhô ra trước" }),
		part("RightFoot", { 0.6, 0.4, 0.8 }, { 0, 0.4 }, { "boot_black" }),
		part(
			"Torso",
			{ 2.2, 1.8, 1.8 },
			{ 0.4, 2.2 },
			{ "parka_red", "fur_cream", "boot_black" },
			{ note = "Quả trứng vát 8 cạnh, khóa kéo giữa, 2 túi ngực dưới" }
		),
		part("LeftWing", { 0.5, 1.0, 0.9 }, { 1.0, 2.0 }, { "parka_red", "kip_feather" }),
		part("RightWing", { 0.5, 1.0, 0.9 }, { 1.0, 2.0 }, { "parka_red", "kip_feather" }),
		part(
			"Head",
			{ 1.9, 1.8, 2.3 },
			{ 2.2, 4.0 },
			{ "kip_feather", "beak", "night" },
			{ note = "Chiều sâu 2,3 đã gồm mỏ nhô 0,5 (mỏ rộng 0,7, ở độ cao 2,7-3,0)" }
		),
	},
	accessories = {
		part(
			"Hood",
			{ 2.4, 2.0, 2.3 },
			{ 2.1, 4.3 },
			{ "parka_red", "fur_cream" },
			{ tolerance = 0.15, note = "Mũ trùm, viền lông dày 0,25, chóp lông nhỏ trên đỉnh" }
		),
		part(
			"Goggles",
			{ 2.0, 0.4, 2.0 },
			{ 2.9, 3.4 },
			{ "signal_orange", "night", "boot_black" },
			{ optional = true, tolerance = 0.2 }
		),
		part(
			"Scarf",
			{ 2.0, 0.4, 1.9 },
			{ 2.0, 2.5 },
			{ "night" },
			{ optional = true, tolerance = 0.2 }
		),
		part(
			"ScarfTail",
			{ 0.4, 0.9, 0.3 },
			{ 1.3, 2.3 },
			{ "night" },
			{ optional = true, tolerance = 0.3, note = "Thả chéo sau vai phải, tách riêng để đung đưa" }
		),
		part(
			"Backpack",
			{ 1.5, 1.5, 0.8 },
			{ 0.8, 2.4 },
			{ "steel", "parka_red", "fur_cream" },
			{ tolerance = 0.25, note = "Cỡ vừa. Cỡ nhỏ 1,2x1,2x0,6; cỡ lớn 1,8x1,8x1,0" }
		),
	},
	attachments = {
		{ name = "RightGripAttachment", part = "RightWing", note = "Đầu cánh phải, chỗ cầm súng" },
		{ name = "BackAttachment", part = "Torso", note = "Giữa lưng, chỗ gắn ba lô" },
		{ name = "HatAttachment", part = "Head", note = "Đỉnh đầu" },
		{ name = "FaceFrontAttachment", part = "Head", note = "Trước mặt" },
	},
	motors = {
		{ part0 = "HumanoidRootPart", part1 = "Torso" },
		{ part0 = "Torso", part1 = "Head" },
		{ part0 = "Torso", part1 = "LeftWing" },
		{ part0 = "Torso", part1 = "RightWing" },
		{ part0 = "Torso", part1 = "LeftFoot" },
		{ part0 = "Torso", part1 = "RightFoot" },
	},
} :: Types.CharacterRule)

local function contains<T>(list: { T }, value: T): boolean
	return table.find(list, value) ~= nil
end

local function within(actual: number, target: number, tolerance: number): boolean
	return math.abs(actual - target) <= target * tolerance + 1e-6
end

local function fmt(n: number): string
	return string.format("%.2f", n)
end

export type CheckOptions = {
	-- Bản khối thô: chưa cần phụ kiện và Attachment.
	blockout: boolean?,
}

-- Kiểm tra file meta của một nhân vật theo luật. Trả về danh sách lỗi (rỗng = đạt).
function Assets.checkCharacterMeta(
	meta: Types.AssetMeta,
	rule: Types.CharacterRule,
	options: CheckOptions?
): { string }
	local blockout = options ~= nil and options.blockout == true
	local errors: { string } = {}
	local function fail(message: string)
		table.insert(errors, message)
	end

	if meta.id ~= rule.id then
		fail(`id phải là {rule.id}, đang là {meta.id}`)
	end
	if meta.category ~= "character" then
		fail(`category phải là character, đang là {meta.category}`)
	end
	if meta.trisTotal > rule.maxTris then
		fail(`Quá số tam giác: {meta.trisTotal} > {rule.maxTris}`)
	end
	if meta.bounds.y > rule.height * 1.1 or meta.bounds.y < rule.height * 0.9 then
		fail(`Chiều cao {fmt(meta.bounds.y)} lệch quá 10% so với {rule.height}`)
	end

	local byName: { [string]: any } = {}
	for _, p in meta.parts do
		if byName[p.name] then
			fail(`Trùng tên phần {p.name}`)
		end
		byName[p.name] = p
		if p.tris > Assets.ROBLOX_MESH_TRIS_LIMIT then
			fail(`{p.name} vượt giới hạn Roblox {Assets.ROBLOX_MESH_TRIS_LIMIT} tam giác`)
		end
		for _, color in p.colors do
			if not contains(Assets.PaletteKeys, color) then
				fail(`{p.name} dùng màu ngoài palette: {color}`)
			end
		end
	end

	local known: { [string]: boolean } = {}
	local function checkPart(r: PartRule, required: boolean)
		known[r.name] = true
		local p = byName[r.name]
		if not p then
			if required then
				fail(`Thiếu phần {r.name}`)
			end
			return
		end
		for _, axis in { "x", "y", "z" } do
			local target = (r.size :: any)[axis] :: number
			local actual = p.size[axis] :: number
			if not within(actual, target, r.tolerance) then
				fail(`{r.name}.{axis} = {fmt(actual)}, cần {fmt(target)} ±{math.round(r.tolerance * 100)}%`)
			end
		end
		local margin = 0.15
		if p.minY < r.yRange[1] - margin or p.maxY > r.yRange[2] + margin then
			fail(
				`{r.name} nằm ở độ cao {fmt(p.minY)}-{fmt(p.maxY)}, cần {fmt(r.yRange[1])}-{fmt(r.yRange[2])}`
			)
		end
		for _, color in p.colors do
			if not contains(r.colors, color) then
				fail(`{r.name} dùng màu {color}, chỉ được dùng: {table.concat(r.colors, ", ")}`)
			end
		end
	end

	for _, r in rule.parts do
		checkPart(r, true)
	end
	for _, r in rule.accessories do
		checkPart(r, not blockout and r.optional ~= true)
	end

	for name in byName do
		if not known[name] then
			fail(`Phần lạ không có trong hợp đồng: {name}`)
		end
	end

	if not blockout then
		local attachmentNames: { [string]: string } = {}
		for _, a in meta.attachments do
			attachmentNames[a.name] = a.part
		end
		for _, a in rule.attachments do
			local onPart = attachmentNames[a.name]
			if onPart == nil then
				fail(`Thiếu Attachment {a.name}`)
			elseif onPart ~= a.part then
				fail(`{a.name} phải nằm trên {a.part}, đang ở {onPart}`)
			end
		end
	end

	return errors
end

return table.freeze(Assets)
