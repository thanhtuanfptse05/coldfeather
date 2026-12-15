--!strict
-- Logic thuần cho chuỗi dịch: thay tham số, kiểm tra bảng chuỗi, định dạng số.
-- Không chạm game/script để test được bằng Lune.

local Format = {}

export type Entry = {
	en: string,
	vi: string,
	context: string?,
}

Format.LANGUAGES = table.freeze({ "en", "vi" })
Format.FALLBACK = "en"

-- Thay {name} bằng args[name]. Tham số thiếu thì giữ nguyên {name} để dễ thấy lỗi.
function Format.fill(template: string, args: { [string]: any }?): string
	if args == nil then
		return template
	end
	local filled = string.gsub(template, "{([%w_]+)}", function(name: string): string
		local value = args[name]
		if value == nil then
			return `\{{name}\}`
		end
		return tostring(value)
	end)
	return filled
end

-- Danh sách tên tham số trong chuỗi, đã sắp xếp, không trùng.
function Format.placeholders(template: string): { string }
	local seen: { [string]: boolean } = {}
	local names: { string } = {}
	for name in string.gmatch(template, "{([%w_]+)}") do
		if not seen[name] then
			seen[name] = true
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

function Format.isValidKey(key: string): boolean
	if #key > 64 then
		return false
	end
	-- Ít nhất 2 đoạn, mỗi đoạn snake_case chữ thường.
	return string.match(key, "^[a-z][a-z0-9_]*%.[a-z0-9_%.]*[a-z0-9]$") ~= nil
		and string.find(key, "..", 1, true) == nil
		and string.find(key, "__", 1, true) == nil
end

-- Mã ngôn ngữ ngắn từ LocaleId của Roblox ("vi-vn" -> "vi", "en-us" -> "en").
function Format.languageOf(localeId: string): string
	local lang = string.match(string.lower(localeId), "^(%a+)")
	return lang or Format.FALLBACK
end

-- Chữ theo ngôn ngữ từ bảng chuỗi; ngôn ngữ chưa có bản viết tay thì dùng tiếng Anh.
function Format.lookup(strings: { [string]: Entry }, key: string, language: string): string?
	local entry = strings[key]
	if entry == nil then
		return nil
	end
	if language == "vi" then
		return entry.vi
	end
	return entry.en
end

-- Nhóm chữ số hàng nghìn: 1234567 -> "1,234,567" (en) hoặc "1.234.567" (vi).
function Format.number(n: number, language: string): string
	local thousands = if language == "vi" then "." else ","
	local decimal = if language == "vi" then "," else "."
	local negative = n < 0
	local abs = math.abs(n)
	local whole = math.floor(abs)
	local fraction = abs - whole
	local digits = tostring(whole)
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1" .. thousands)))
	if string.sub(grouped, 1, 1) == thousands then
		grouped = string.sub(grouped, 2)
	end
	local result = grouped
	if fraction > 1e-9 then
		local fractionText = string.gsub(string.format("%.2f", fraction), "^0%.", "")
		fractionText = string.gsub(fractionText, "0+$", "")
		result ..= decimal .. fractionText
	end
	return if negative then "-" .. result else result
end

-- Chữ dài giả để thử UI (chế độ PseudoLongText trong Studio): đổi chữ cái sang dạng có dấu
-- và kéo dài khoảng 40%, bọc trong [ ] để thấy ngay chữ nào bị cắt ở hai đầu.
local ACCENTS: { [string]: string } = {
	a = "á",
	e = "ë",
	i = "ï",
	o = "ö",
	u = "ü",
	y = "ÿ",
	A = "Å",
	E = "É",
	I = "Ï",
	O = "Ø",
	U = "Ü",
	n = "ñ",
	c = "ç",
}
function Format.pseudo(text: string): string
	local accented = string.gsub(text, "%a", function(ch: string): string
		return ACCENTS[ch] or ch
	end)
	local letters = utf8.len(text) or #text
	local extra = math.max(2, math.ceil(letters * 0.4))
	return "[" .. accented .. " " .. string.rep("~", extra - 1) .. "]"
end

-- Kiểm tra cả bảng chuỗi. Trả về danh sách lỗi (rỗng = đạt).
function Format.validate(strings: { [string]: Entry }): { string }
	local errors: { string } = {}
	local keys: { string } = {}
	for key in strings do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		local entry = strings[key]
		if not Format.isValidKey(key) then
			table.insert(errors, `Khóa sai quy ước: {key}`)
		end
		for _, language in Format.LANGUAGES do
			local text = (entry :: any)[language]
			if type(text) ~= "string" or string.match(text, "^%s*$") then
				table.insert(errors, `{key}: thiếu chữ {language}`)
			end
		end
		if type(entry.en) == "string" and type(entry.vi) == "string" then
			local en = table.concat(Format.placeholders(entry.en), ",")
			local vi = table.concat(Format.placeholders(entry.vi), ",")
			if en ~= vi then
				table.insert(errors, `{key}: tham số khác nhau giữa en [{en}] và vi [{vi}]`)
			end
		end
	end
	return errors
end

return table.freeze(Format)
