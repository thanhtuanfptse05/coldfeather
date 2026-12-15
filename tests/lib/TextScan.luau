--!strict
-- Quét mã nguồn tìm chữ hiển thị viết cứng và các khóa chuỗi đang dùng.

local TextScan = {}

-- Thuộc tính hiển thị chữ cho người chơi.
local TEXT_PROPS = { "Text", "PlaceholderText", "ActionText", "ObjectText", "Title", "ToolTip" }

local QUOTES = "[\"'`]"

-- Dòng có gán một chuỗi chứa chữ cái cho thuộc tính prop không?
-- Bắt: obj.Text = "..", { Text = ".." }, Text = ".." ở đầu dòng.
function TextScan.assignsLiteral(line: string, prop: string): boolean
	local prefixes = { "%." .. prop, "[{,]%s*" .. prop, "^" .. prop }
	for _, prefix in prefixes do
		local start = 1
		while true do
			local _, finish = string.find(line, prefix .. "%s*=%s*", start)
			if finish == nil then
				break
			end
			local quote = string.sub(line, finish + 1, finish + 1)
			if string.match(quote, QUOTES) then
				local closing = string.find(line, quote, finish + 2, true)
				local content = string.sub(line, finish + 2, (closing or #line + 1) - 1)
				if string.find(content, "%a") then
					return true
				end
			end
			start = finish + 1
		end
	end
	return false
end

-- Trả về các dòng gán chữ trực tiếp (chuỗi "..", '..', `..` có chữ cái) cho thuộc tính hiển thị.
-- Bỏ qua dòng có chú thích "i18n-ignore" và dòng chú thích.
function TextScan.hardcoded(source: string): { string }
	local found: { string } = {}
	for line in string.gmatch(source .. "\n", "([^\n]*)\n") do
		local trimmed = string.match(line, "^%s*(.-)%s*$") or line
		if string.sub(trimmed, 1, 2) == "--" or string.find(line, "i18n-ignore", 1, true) then
			continue
		end
		for _, prop in TEXT_PROPS do
			if TextScan.assignsLiteral(trimmed, prop) then
				table.insert(found, trimmed)
				break
			end
		end
	end
	return found
end

-- Các khóa trong lời gọi Text.get("khoa").
function TextScan.usedKeys(source: string): { string }
	local keys: { string } = {}
	for key in string.gmatch(source, "Text%.get%(%s*[\"']([^\"']+)[\"']") do
		table.insert(keys, key)
	end
	return keys
end

-- Mọi file .luau dưới thư mục root (đệ quy), đã sắp xếp.
function TextScan.luauFiles(fs: any, root: string): { string }
	local files: { string } = {}
	local function walk(dir: string)
		for _, name in fs.readDir(dir) do
			local path = `{dir}/{name}`
			if fs.isDir(path) then
				walk(path)
			elseif string.match(name, "%.luau$") then
				table.insert(files, path)
			end
		end
	end
	walk(root)
	table.sort(files)
	return files
end

return TextScan
