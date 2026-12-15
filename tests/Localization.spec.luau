--!strict
-- Kiểm tra luật "hỗ trợ mọi ngôn ngữ" (CLAUDE.md):
--   * bảng chuỗi đủ en + vi, cùng tham số, khóa đúng quy ước
--   * không có chữ hiển thị viết cứng trong src/Client, src/Server
--   * mọi khóa dùng trong code có trong bảng chuỗi
local fs = require("@lune/fs")

local Format = require("../src/Shared/Localization/Format")
local Strings = require("../src/Shared/Localization/Strings")
local Scan = require("./lib/TextScan")

return function(t)
	t.test("fill thay tham số, giữ nguyên tham số thiếu", function()
		t.eq(Format.fill("Còn {count} viên", { count = 12 }), "Còn 12 viên")
		t.eq(Format.fill("{a} và {b}", { a = "x" }), "x và {b}")
		t.eq(Format.fill("Không tham số", nil), "Không tham số")
	end)

	t.test("placeholders sắp xếp, không trùng", function()
		t.eq(table.concat(Format.placeholders("{b} {a} {b}"), ","), "a,b")
	end)

	t.test("quy ước khóa chuỗi", function()
		for _, key in { "hud.ammo", "loot.take_all", "item.bandage.name" } do
			t.ok(Format.isValidKey(key), `{key} phải hợp lệ`)
		end
		for _, key in { "hud", "Hud.ammo", "hud..ammo", "hud.ammo.", "hud-ammo", "hud.Ammo", "hud.a__b" } do
			t.ok(not Format.isValidKey(key), `{key} phải bị từ chối`)
		end
	end)

	t.test("languageOf và lookup có tiếng Anh dự phòng", function()
		t.eq(Format.languageOf("vi-vn"), "vi")
		t.eq(Format.languageOf("en-us"), "en")
		t.eq(Format.languageOf("de-de"), "de")
		local s = { ["a.b"] = { en = "Hi", vi = "Chào" } }
		t.eq(Format.lookup(s, "a.b", "vi"), "Chào")
		t.eq(Format.lookup(s, "a.b", "de"), "Hi")
		t.eq(Format.lookup(s, "a.c", "vi"), nil)
	end)

	t.test("định dạng số theo ngôn ngữ", function()
		t.eq(Format.number(1234567, "en"), "1,234,567")
		t.eq(Format.number(1234567, "vi"), "1.234.567")
		t.eq(Format.number(999, "en"), "999")
		t.eq(Format.number(-1500, "en"), "-1,500")
		t.eq(Format.number(1234.5, "vi"), "1.234,5")
		t.eq(Format.number(0, "en"), "0")
	end)

	t.test("validate bắt khóa sai, thiếu chữ, lệch tham số", function()
		local errors = Format.validate({
			["Bad"] = { en = "x", vi = "y" },
			["hud.empty"] = { en = "x", vi = " " },
			["hud.args"] = { en = "{count} left", vi = "còn {so}" },
		} :: any)
		t.eq(#errors, 3, table.concat(errors, "; "))
	end)

	t.test("bảng chuỗi của game hợp lệ", function()
		local errors = Format.validate(Strings)
		t.eq(#errors, 0, table.concat(errors, "; "))
	end)

	t.test("bộ quét bắt được chữ viết cứng", function()
		local sample = table.concat({
			'label.Text = "Nhặt"',
			"label.Text = `v{x}`",
			'button.PlaceholderText = "Search"',
			'prompt.ActionText = "Open" .. name',
			'local t = { Text = "Hello" }',
			'label.Text = ""',
			'label.Text = Text.get("hud.ammo")',
			'label.Text = "OK" -- i18n-ignore: thử nghiệm',
			'print("Text = \\"abc\\"")',
		}, "\n")
		local found = Scan.hardcoded(sample)
		t.eq(#found, 5, table.concat(found, " | "))
	end)

	t.test("không có chữ hiển thị viết cứng trong src/Client và src/Server", function()
		local problems = {}
		for _, root in { "src/Client", "src/Server" } do
			for _, path in Scan.luauFiles(fs, root) do
				for _, line in Scan.hardcoded(fs.readFile(path)) do
					table.insert(problems, `{path}: {line}`)
				end
			end
		end
		t.eq(
			#problems,
			0,
			"Dùng Text.get(<khóa>) thay chữ viết cứng:\n      " .. table.concat(problems, "\n      ")
		)
	end)

	t.test("mọi khóa dùng trong code có trong bảng chuỗi", function()
		local missing = {}
		for _, path in Scan.luauFiles(fs, "src") do
			for _, key in Scan.usedKeys(fs.readFile(path)) do
				if Strings[key] == nil then
					table.insert(missing, `{path}: {key}`)
				end
			end
		end
		t.eq(#missing, 0, "Thiếu trong Localization/Strings.luau:\n      " .. table.concat(missing, "\n      "))
	end)
end
