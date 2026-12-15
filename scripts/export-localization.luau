--!strict
-- Xuất bảng chuỗi ra CSV đúng định dạng bảng dịch của Roblox, để tải lên Creator Dashboard.
-- Chạy: lune run scripts/export-localization  ->  build/localization.csv

local fs = require("@lune/fs")
local process = require("@lune/process")

local Format = require("../src/Shared/Localization/Format")
local Strings = require("../src/Shared/Localization/Strings")

local errors = Format.validate(Strings)
if #errors > 0 then
	print("Bảng chuỗi có lỗi, không xuất:\n  " .. table.concat(errors, "\n  "))
	process.exit(1)
end

local function cell(value: string?): string
	local text = value or ""
	if string.find(text, '[",\n]') then
		return '"' .. string.gsub(text, '"', '""') .. '"'
	end
	return text
end

local keys: { string } = {}
for key in Strings do
	table.insert(keys, key)
end
table.sort(keys)

local lines = { "Key,Source,Context,Example,en,vi" }
for _, key in keys do
	local entry = Strings[key]
	table.insert(
		lines,
		table.concat({ cell(key), cell(entry.en), cell(entry.context), "", cell(entry.en), cell(entry.vi) }, ",")
	)
end

if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/localization.csv", table.concat(lines, "\n") .. "\n")
print(`Đã xuất {#keys} khóa vào build/localization.csv`)
