--!strict
-- Module dịch dùng chung. Mọi chữ hiển thị cho người chơi đi qua đây:
--   label.Text = Text.get("hud.version", { version = GameVersion })
--
-- Cách tra:
--   1. Bảng dịch trên Roblox (LocalizationService, gồm bản dịch tự động mọi ngôn ngữ sau khi
--      tải CSV lên Creator Dashboard, xem docs/localization.md).
--   2. Nếu chưa có (Studio, place chưa publish, khóa mới): bảng chuỗi trong repo (en, vi).
--   3. Khóa không tồn tại: hiện chính khóa và cảnh báo trong Output, không làm sập game.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Format = require(script.Parent.Parent.Localization.Format)
local Strings = require(script.Parent.Parent.Localization.Strings)
local Log = require(script.Parent.Log)

local Text = {}

local translator: Translator? = nil
local warned: { [string]: boolean } = {}
local listeners: { () -> () } = {}

local function currentLocale(): string
	if translator then
		return translator.LocaleId
	end
	local player = Players.LocalPlayer
	if player then
		return player.LocaleId
	end
	return LocalizationService.RobloxLocaleId
end

-- Ngôn ngữ đang dùng ("vi", "en", "de", ...).
function Text.language(): string
	return Format.languageOf(currentLocale())
end

local function translate(key: string, args: { [string]: any }?): string
	local t = translator
	if t then
		local ok, result = pcall(function()
			return t:FormatByKey(key, args or {})
		end)
		if ok and type(result) == "string" then
			return result
		end
	end

	local template = Format.lookup(Strings, key, Text.language())
	if template == nil then
		if not warned[key] then
			warned[key] = true
			Log.warn(`Thiếu khóa chuỗi "{key}" trong Localization/Strings.luau`)
		end
		return key
	end
	return Format.fill(template, args)
end

-- Chế độ chữ dài giả (chỉ trong Studio): bật thuộc tính PseudoLongText trên Workspace để thử UI
-- với chữ dài hơn khoảng 40%, như tiếng Đức hay tiếng Nga.
local PSEUDO_ATTRIBUTE = "PseudoLongText"
local function pseudoEnabled(): boolean
	return RunService:IsStudio() and workspace:GetAttribute(PSEUDO_ATTRIBUTE) == true
end

-- Chữ đã dịch của một khóa, thay sẵn tham số.
function Text.get(key: string, args: { [string]: any }?): string
	local text = translate(key, args)
	if pseudoEnabled() then
		return Format.pseudo(text)
	end
	return text
end

-- Định dạng số theo ngôn ngữ đang dùng.
function Text.number(n: number): string
	return Format.number(n, Text.language())
end

-- Gọi callback khi người chơi đổi ngôn ngữ, để màn hình vẽ lại chữ. Trả về hàm hủy đăng ký.
function Text.onLanguageChanged(callback: () -> ()): () -> ()
	table.insert(listeners, callback)
	return function()
		local index = table.find(listeners, callback)
		if index then
			table.remove(listeners, index)
		end
	end
end

local function notify()
	for _, callback in table.clone(listeners) do
		task.spawn(callback)
	end
end

-- Chỉ client có ngôn ngữ của người chơi. Lấy Translator ở nền để không chặn lúc nạp.
if RunService:IsClient() then
	local player = Players.LocalPlayer :: Player
	task.spawn(function()
		local ok, result = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(player)
		end)
		if ok then
			translator = result
			notify()
		else
			Log.warn(`Không lấy được Translator, dùng bảng chuỗi trong repo: {result}`)
		end
	end)
	workspace:GetAttributeChangedSignal(PSEUDO_ATTRIBUTE):Connect(notify)
	player:GetPropertyChangedSignal("LocaleId"):Connect(function()
		local ok, result = pcall(function()
			return LocalizationService:GetTranslatorForPlayerAsync(player)
		end)
		if ok then
			translator = result
		end
		notify()
	end)
end

return Text
