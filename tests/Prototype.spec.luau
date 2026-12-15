--!strict
-- Test logic thuần của bản chơi thử CP1: súng, túi, rơi đồ, não quái, đồng hồ, bố cục map.
local Backpack = require("../src/Shared/Prototype/Backpack")
local Config = require("../src/Shared/Prototype/Config")
local EnemyBrain = require("../src/Shared/Prototype/EnemyBrain")
local Format = require("../src/Shared/Localization/Format")
local Gun = require("../src/Shared/Prototype/Gun")
local Ids = require("../src/Shared/Contracts/Ids")
local Layout = require("../src/Shared/Prototype/Layout")
local LootRoll = require("../src/Shared/Prototype/LootRoll")
local RaidClock = require("../src/Shared/Prototype/RaidClock")
local Strings = require("../src/Shared/Localization/Strings")

local SPEC = { magSize = 12, startReserve = 36, fireInterval = 0.25, reloadSeconds = 1.5 }

local BRAIN = {
	sightRange = 45,
	attackRange = 35,
	reactionSeconds = 0.6,
	shotInterval = 1.2,
	loseSightSeconds = 6,
}

-- Hàm ngẫu nhiên cố định để test lặp lại được.
local function seeded(seed: number)
	local state = seed
	return function(min: number, max: number): number
		state = (state * 1103515245 + 12345) % 2147483648
		return min + state % (max - min + 1)
	end
end

return function(t)
	t.test("súng: bắn trừ đạn, chặn bắn quá nhanh", function()
		local g = Gun.new(SPEC)
		t.eq(Gun.tryFire(g, SPEC, 10), "ok")
		t.eq(g.mag, 11)
		t.eq(Gun.tryFire(g, SPEC, 10.05), "too_fast")
		t.eq(Gun.tryFire(g, SPEC, 10.21), "ok", "trong sai số độ trễ mạng")
		t.eq(g.mag, 10)
	end)

	t.test("súng: hết đạn thì từ chối, nạp lấy từ dự trữ sau đúng thời gian", function()
		local g = Gun.new(SPEC)
		local now = 0
		for _ = 1, 12 do
			now += 0.3
			t.eq(Gun.tryFire(g, SPEC, now), "ok")
		end
		t.eq(Gun.tryFire(g, SPEC, now + 0.3), "empty")
		t.ok(Gun.startReload(g, SPEC, now + 0.3))
		t.eq(Gun.tryFire(g, SPEC, now + 1), "reloading")
		Gun.update(g, SPEC, now + 0.3 + 1.5)
		t.eq(g.mag, 12)
		t.eq(g.reserve, 24)
		t.ok(not Gun.isReloading(g))
	end)

	t.test("súng: dự trữ ít hơn chỗ trống thì nạp vừa đủ, đầy băng không nạp", function()
		local g = Gun.new(SPEC)
		t.ok(not Gun.startReload(g, SPEC, 0), "băng đầy không nạp")
		g.mag = 2
		g.reserve = 5
		t.ok(Gun.startReload(g, SPEC, 0))
		Gun.update(g, SPEC, 2)
		t.eq(g.mag, 7)
		t.eq(g.reserve, 0)
		g.mag = 0
		t.ok(not Gun.startReload(g, SPEC, 3), "hết dự trữ không nạp")
		Gun.addReserve(g, 24)
		t.eq(g.reserve, 24)
	end)

	t.test("túi: đầy thì không nhận, bỏ một món, tổng giá trị", function()
		local b = Backpack.new(2)
		t.ok(Backpack.add(b, "item_copper_wire"))
		t.ok(Backpack.add(b, "med_bandage"))
		t.ok(not Backpack.add(b, "item_old_battery"), "túi đầy")
		t.eq(Backpack.count(b, "med_bandage"), 1)
		t.ok(Backpack.removeOne(b, "med_bandage"))
		t.ok(not Backpack.removeOne(b, "med_bandage"))
		local value = Backpack.totalValue({ "item_copper_wire", "item_old_battery" }, function(id)
			return Config.Items[id].value
		end)
		t.eq(value, 120)
		local items = Backpack.takeAll(b)
		t.eq(#items, 1)
		t.eq(#b.items, 0)
	end)

	t.test("rơi đồ: số món trong khoảng, chỉ ra đồ có trong bảng", function()
		local rand = seeded(42)
		for name, lootTable in Config.LootTables do
			local allowed: { [string]: boolean } = {}
			for _, entry in lootTable.entries do
				allowed[entry.itemId] = true
			end
			for _ = 1, 200 do
				local items = LootRoll.roll(lootTable, rand)
				t.ok(#items >= lootTable.minItems and #items <= lootTable.maxItems, `{name}: số món {#items}`)
				for _, id in items do
					t.ok(allowed[id], `{name}: {id} không có trong bảng`)
				end
			end
		end
	end)

	t.test("rơi đồ: trọng số được tôn trọng", function()
		local lootTable = {
			minItems = 1,
			maxItems = 1,
			entries = { { itemId = "a", weight = 1 }, { itemId = "b", weight = 0 } },
		}
		local rand = seeded(7)
		for _ = 1, 50 do
			t.eq(LootRoll.pick(lootTable, rand), "a")
		end
		t.eq(LootRoll.pick({ minItems = 1, maxItems = 1, entries = {} }, rand), nil)
	end)

	t.test("quái: tuần tra, thấy thì đuổi, gần thì tấn công sau thời gian phản xạ", function()
		local m = EnemyBrain.new()
		local d = EnemyBrain.decide(m, { sees = false, distance = 100, heard = false }, BRAIN, 0)
		t.eq(d.move, "patrol")
		t.ok(EnemyBrain.usesFieldOfView(m))

		d = EnemyBrain.decide(m, { sees = true, distance = 40, heard = false }, BRAIN, 1)
		t.eq(m.state, "chase")
		t.eq(d.move, "target")
		t.ok(not EnemyBrain.usesFieldOfView(m), "đã cảnh giác thì nhìn mọi hướng")

		d = EnemyBrain.decide(m, { sees = true, distance = 30, heard = false }, BRAIN, 2)
		t.eq(m.state, "attack")
		t.ok(not d.shoot, "chưa hết thời gian phản xạ")
		d = EnemyBrain.decide(m, { sees = true, distance = 30, heard = false }, BRAIN, 2.7)
		t.ok(d.shoot, "bắn sau 0,6 giây")
		d = EnemyBrain.decide(m, { sees = true, distance = 30, heard = false }, BRAIN, 3.0)
		t.ok(not d.shoot, "chờ giữa hai phát")
		d = EnemyBrain.decide(m, { sees = true, distance = 30, heard = false }, BRAIN, 3.95)
		t.ok(d.shoot, "phát thứ hai sau 1,2 giây")
	end)

	t.test("quái: thấy ngoài tầm nhìn thì bỏ qua", function()
		local m = EnemyBrain.new()
		local d = EnemyBrain.decide(m, { sees = true, distance = 60, heard = false }, BRAIN, 0)
		t.eq(d.move, "patrol")
	end)

	t.test("quái: mất dấu thì tới chỗ cuối, sau 6 giây quay về tuần tra", function()
		local m = EnemyBrain.new()
		EnemyBrain.decide(m, { sees = true, distance = 20, heard = false }, BRAIN, 10)
		local d = EnemyBrain.decide(m, { sees = false, distance = 50, heard = false }, BRAIN, 13)
		t.eq(d.move, "last_known")
		t.eq(m.state, "chase")
		d = EnemyBrain.decide(m, { sees = false, distance = 50, heard = false }, BRAIN, 16.1)
		t.eq(d.move, "patrol")
		t.eq(m.state, "patrol")
	end)

	t.test("quái: nghe tiếng súng thì tới xem, phản xạ lại từ đầu khi gặp", function()
		local m = EnemyBrain.new()
		local d = EnemyBrain.decide(m, { sees = false, distance = 50, heard = true }, BRAIN, 0)
		t.eq(d.move, "last_known")
		d = EnemyBrain.decide(m, { sees = true, distance = 20, heard = false }, BRAIN, 1)
		t.ok(not d.shoot, "phải có thời gian phản xạ")
	end)

	t.test("đồng hồ: còn lại, tách phút giây", function()
		t.eq(RaidClock.remaining(100, 30), 70)
		t.eq(RaidClock.remaining(100, 130), 0)
		local m, s = RaidClock.split(480)
		t.eq(m .. ":" .. s, "8:00")
		m, s = RaidClock.split(462.3)
		t.eq(m .. ":" .. s, "7:43")
		m, s = RaidClock.split(0.2)
		t.eq(m .. ":" .. s, "0:01")
		m, s = RaidClock.split(0)
		t.eq(m .. ":" .. s, "0:00")
		m, s = RaidClock.split(-5)
		t.eq(m .. ":" .. s, "0:00")
	end)

	t.test("điểm thoát: cần đứng liên tục, ra khỏi vòng về 0", function()
		local p, done = 0, false
		for _ = 1, 4 do
			p, done = RaidClock.stepExtract(p, true, 1, 5)
		end
		t.eq(p, 4)
		t.ok(not done)
		p, done = RaidClock.stepExtract(p, false, 0.1, 5)
		t.eq(p, 0)
		for _ = 1, 50 do
			p, done = RaidClock.stepExtract(p, true, 0.1, 5)
		end
		t.ok(done)
		t.ok(RaidClock.insideCircle(3, 3, 4, 0, 0, 0, 8, 6))
		t.ok(not RaidClock.insideCircle(6, 3, 6, 0, 0, 0, 8, 6), "ngoài bán kính")
		t.ok(not RaidClock.insideCircle(0, 10, 0, 0, 0, 0, 8, 6), "quá cao")
	end)

	t.test(
		"cấu hình: ID đồ đúng quy ước, có tên trong bảng chuỗi, bảng rơi đồ trỏ đúng",
		function()
			for id, item in Config.Items do
				t.eq(item.id, id)
				t.ok(Ids.isValid(id), `ID sai quy ước: {id}`)
				t.ok(Strings[item.nameKey] ~= nil, `thiếu chuỗi {item.nameKey}`)
			end
			for name, lootTable in Config.LootTables do
				t.ok(LootRoll.totalWeight(lootTable) > 0, `{name} không có trọng số`)
				t.ok(lootTable.minItems >= 1 and lootTable.minItems <= lootTable.maxItems, name)
				for _, entry in lootTable.entries do
					t.ok(Config.Items[entry.itemId] ~= nil, `{name}: không có đồ {entry.itemId}`)
				end
			end
		end
	)

	t.test(
		"bố cục: điểm tuần tra, thùng, điểm xuất phát, điểm thoát không nằm trong khối",
		function()
			local function check(label: string, x: number, z: number)
				t.ok(Layout.insideMap(x, z, 4), `{label} ({x}, {z}) ra ngoài map`)
				t.ok(Layout.blockAt(x, z, 3) == nil, `{label} ({x}, {z}) nằm trong hoặc sát khối`)
			end
			check("xuất phát", Layout.Spawn.x, Layout.Spawn.z)
			for i, e in Layout.Extracts do
				t.ok(Layout.insideMap(e.x, e.z, Config.ExtractRadius + 1), `điểm thoát {i} sát tường`)
				check(`điểm thoát {i}`, e.x, e.z)
			end
			local totalEnemies, totalCrates = 0, 0
			for _, zone in Layout.Zones do
				t.ok(Config.LootTables[zone.lootTable] ~= nil, `{zone.id}: không có bảng rơi đồ`)
				t.ok(#zone.patrol >= 2, `{zone.id}: cần ít nhất 2 điểm tuần tra`)
				for i, p in zone.patrol do
					check(`{zone.id} tuần tra {i}`, p.x, p.z)
				end
				for i, c in zone.crates do
					check(`{zone.id} thùng {i}`, c.x, c.z)
				end
				totalEnemies += zone.enemies
				totalCrates += #zone.crates
			end
			-- Quái không được thấy người chơi ngay ở điểm xuất phát (lỗi tìm ra khi chạy thử trong Studio).
			for _, zone in Layout.Zones do
				for i, p in zone.patrol do
					local dx, dz = p.x - Layout.Spawn.x, p.z - Layout.Spawn.z
					local distance = math.sqrt(dx * dx + dz * dz)
					t.ok(
						distance > Config.Enemy.sightRange + 10,
						`{zone.id} tuần tra {i} chỉ cách điểm xuất phát {math.floor(distance)} stud`
					)
				end
			end
			t.eq(#Layout.Zones, 3)
			t.eq(totalEnemies, 8)
			t.eq(totalCrates, 6)
			t.eq(#Layout.Extracts, 2)
		end
	)

	t.test("màn kết quả: mỗi kết cục có tiêu đề và mô tả trong bảng chuỗi", function()
		for _, outcome in { "extracted", "dead", "timeout" } do
			t.ok(Strings[`result.{outcome}.title`] ~= nil, `thiếu result.{outcome}.title`)
			t.ok(Strings[`result.{outcome}.subtitle`] ~= nil, `thiếu result.{outcome}.subtitle`)
		end
	end)

	t.test("chữ dài giả: dài hơn ít nhất 40%, giữ chữ số", function()
		local source = "Take all 12"
		local pseudo = Format.pseudo(source)
		t.ok((utf8.len(pseudo) or 0) >= math.ceil(#source * 1.4), pseudo)
		t.ok(string.find(pseudo, "12", 1, true) ~= nil, pseudo)
		t.eq(string.sub(pseudo, 1, 1), "[")
		t.eq(string.sub(pseudo, -1), "]")
	end)
end
