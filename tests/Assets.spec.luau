--!strict
local Assets = require("../src/Shared/Contracts/Assets")
local Ids = require("../src/Shared/Contracts/Ids")

local Kip = Assets.Kip

-- Tạo một file meta khớp đúng luật Kip, để từng test làm hỏng một chỗ.
local function goodMeta(): any
	local parts = {}
	for _, list in { Kip.parts, Kip.accessories } do
		for _, r in list do
			table.insert(parts, {
				name = r.name,
				tris = 200,
				size = { x = r.size.x, y = r.size.y, z = r.size.z },
				minY = r.yRange[1],
				maxY = r.yRange[2],
				colors = { r.colors[1] },
			})
		end
	end
	local attachments = {}
	for _, a in Kip.attachments do
		table.insert(attachments, { name = a.name, part = a.part, position = { x = 0, y = 0, z = 0 } })
	end
	return {
		id = "char_kip",
		category = "character",
		contractVersion = 0,
		generator = "assets/source/char_kip.py",
		trisTotal = 2200,
		bounds = { x = 2.4, y = 4.2, z = 2.3 },
		parts = parts,
		attachments = attachments,
	}
end

local function hasError(errors: { string }, needle: string): boolean
	for _, e in errors do
		if string.find(e, needle, 1, true) then
			return true
		end
	end
	return false
end

return function(t)
	t.test("palette có đủ 13 màu, không trùng", function()
		t.eq(#Assets.PaletteKeys, 13)
		local seen = {}
		for _, key in Assets.PaletteKeys do
			t.ok(not seen[key], `trùng màu {key}`)
			seen[key] = true
		end
	end)

	t.test("luật Kip tự nhất quán", function()
		t.ok(Ids.isValid(Kip.id), "id Kip phải đúng quy ước")
		t.eq(Kip.height, 4)
		for _, list in { Kip.parts, Kip.accessories } do
			for _, r in list do
				t.ok(r.yRange[1] < r.yRange[2], `{r.name}: yRange ngược`)
				t.ok(r.yRange[2] <= Kip.height * 1.1, `{r.name} cao quá Kip`)
				for _, c in r.colors do
					t.ok(table.find(Assets.PaletteKeys, c) ~= nil, `{r.name}: màu {c} không có trong palette`)
				end
				for _, v in { r.size.x, r.size.y, r.size.z } do
					t.ok(v >= Assets.MIN_DETAIL, `{r.name}: chi tiết nhỏ hơn {Assets.MIN_DETAIL}`)
				end
			end
		end
		for _, a in Kip.attachments do
			local found = false
			for _, r in Kip.parts do
				found = found or r.name == a.part
			end
			t.ok(found, `{a.name} gắn vào phần không tồn tại {a.part}`)
		end
	end)

	t.test("meta đúng luật thì không có lỗi", function()
		local errors = Assets.checkCharacterMeta(goodMeta(), Kip)
		t.eq(#errors, 0, table.concat(errors, "; "))
	end)

	t.test("bắt lỗi quá số tam giác", function()
		local meta = goodMeta()
		meta.trisTotal = 3500
		t.ok(hasError(Assets.checkCharacterMeta(meta, Kip), "Quá số tam giác"))
	end)

	t.test("bắt lỗi sai kích thước và sai độ cao", function()
		local meta = goodMeta()
		meta.parts[1].size.x = 1.2
		meta.parts[1].maxY = 1.0
		local errors = Assets.checkCharacterMeta(meta, Kip)
		t.ok(hasError(errors, "LeftFoot.x"), "phải báo sai kích thước")
		t.ok(hasError(errors, "LeftFoot nằm ở độ cao"), "phải báo sai độ cao")
	end)

	t.test("bắt lỗi màu ngoài palette và màu sai chỗ", function()
		local meta = goodMeta()
		meta.parts[3].colors = { "hot_pink" }
		meta.parts[1].colors = { "parka_red" }
		local errors = Assets.checkCharacterMeta(meta, Kip)
		t.ok(hasError(errors, "ngoài palette: hot_pink"))
		t.ok(hasError(errors, "LeftFoot dùng màu parka_red"))
	end)

	t.test("bắt lỗi thiếu phần, phần lạ, thiếu Attachment", function()
		local meta = goodMeta()
		table.remove(meta.parts, 1)
		table.insert(meta.parts, {
			name = "Tail",
			tris = 10,
			size = { x = 1, y = 1, z = 1 },
			minY = 1,
			maxY = 2,
			colors = { "kip_feather" },
		})
		meta.attachments = {}
		local errors = Assets.checkCharacterMeta(meta, Kip)
		t.ok(hasError(errors, "Thiếu phần LeftFoot"))
		t.ok(hasError(errors, "Phần lạ không có trong hợp đồng: Tail"))
		t.ok(hasError(errors, "Thiếu Attachment RightGripAttachment"))
	end)

	t.test("bản khối thô không bắt buộc phụ kiện và Attachment", function()
		local meta = goodMeta()
		local kept = {}
		for _, p in meta.parts do
			for _, r in Kip.parts do
				if r.name == p.name then
					table.insert(kept, p)
				end
			end
		end
		meta.parts = kept
		meta.attachments = {}
		local errors = Assets.checkCharacterMeta(meta, Kip, { blockout = true })
		t.eq(#errors, 0, table.concat(errors, "; "))
	end)
end
