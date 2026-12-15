--!strict
-- Bố cục map xám của bản chơi thử CP1 (dữ liệu thuần, đơn vị stud).
-- Trục: x đông-tây, z bắc-nam, bắc là -z (phía trên màn hình). Mặt đất ở y = 0.
-- Map thật của Tuán (T1.1) sẽ thay file này.

export type Vec = { x: number, y: number, z: number }

export type Block = {
	-- Tâm khối trên mặt đất (y là chiều cao khối, tâm thật ở y/2).
	x: number,
	z: number,
	size: Vec,
	kind: "low" | "high" | "wall",
}

export type Zone = {
	id: string,
	lootTable: string,
	patrol: { Vec },
	enemies: number,
	crates: { Vec },
}

local Layout = {}

Layout.Size = 200
Layout.WallHeight = 12
-- Điểm xuất phát ở góc nam, cách mọi điểm tuần tra xa hơn tầm nhìn của quái (test kiểm tra),
-- để người chơi tự chọn lúc đi vào khu có quái.
Layout.Spawn = table.freeze({ x = 35, y = 0, z = 88 } :: Vec)

Layout.Extracts = table.freeze({
	{ x = -80, y = 0, z = -85 } :: Vec,
	{ x = 80, y = 0, z = -85 } :: Vec,
})

local function v(x: number, z: number): Vec
	return { x = x, y = 0, z = z }
end

local function block(kind: "low" | "high", x: number, z: number, sx: number, sy: number, sz: number): Block
	return { kind = kind, x = x, z = z, size = { x = sx, y = sy, z = sz } }
end

-- Tường thấp cao 4 (núp được), khối cao 10 trở lên (chắn tầm nhìn).
Layout.Blocks = table.freeze({
	-- Khu A "Kho container" (tây nam, gần điểm xuất phát)
	block("high", -60, 50, 8, 10, 18),
	block("high", -40, 32, 18, 10, 8),
	block("low", -30, 50, 10, 4, 2),
	block("low", -52, 66, 2, 4, 8),
	-- Khu B "Sân trạm" (giữa, lệch đông)
	block("high", 55, -15, 16, 12, 16),
	block("high", 35, -25, 6, 10, 6),
	block("low", 30, 5, 12, 4, 2),
	block("low", 20, -5, 2, 4, 10),
	block("low", 45, 15, 2, 4, 8),
	-- Khu C "Tháp ăng-ten" (tây bắc, xa nhất)
	block("high", -30, -60, 6, 30, 6),
	block("high", -50, -45, 12, 10, 10),
	block("low", -15, -60, 2, 4, 12),
	block("low", -35, -40, 10, 4, 2),
	-- Chỗ núp rải rác trên đường đi
	block("low", 0, 45, 14, 4, 2),
	block("low", -5, -20, 2, 4, 14),
	block("low", 70, -55, 10, 4, 2),
	block("low", -75, -45, 12, 4, 2),
	block("low", 15, 65, 2, 4, 10),
	block("high", 75, 40, 10, 10, 10),
})

Layout.Zones = table.freeze({
	{
		id = "zone_a",
		lootTable = "zone_a",
		patrol = { v(-50, 45), v(-30, 42), v(-28, 60), v(-45, 58) },
		enemies = 2,
		crates = { v(-55, 35), v(-35, 58) },
	} :: Zone,
	{
		id = "zone_b",
		lootTable = "zone_b",
		patrol = { v(25, 12), v(42, 0), v(42, -32), v(22, -20) },
		enemies = 3,
		crates = { v(25, -10), v(50, 4) },
	} :: Zone,
	{
		id = "zone_c",
		lootTable = "zone_c",
		patrol = { v(-40, -70), v(-20, -70), v(-22, -46), v(-42, -58) },
		enemies = 3,
		crates = { v(-40, -64), v(-18, -48) },
	} :: Zone,
})

-- Điểm (x, z) có nằm trong khối nào không, cộng thêm khoảng đệm margin.
function Layout.blockAt(x: number, z: number, margin: number): Block?
	for _, b in Layout.Blocks do
		if math.abs(x - b.x) <= b.size.x / 2 + margin and math.abs(z - b.z) <= b.size.z / 2 + margin then
			return b
		end
	end
	return nil
end

function Layout.insideMap(x: number, z: number, margin: number): boolean
	local half = Layout.Size / 2 - margin
	return math.abs(x) <= half and math.abs(z) <= half
end

return table.freeze(Layout)
