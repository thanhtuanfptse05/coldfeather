--!strict
-- Hiện số phiên bản nhỏ ở góc dưới phải, để người chơi báo lỗi kèm số này.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local VersionLabelController = {}

function VersionLabelController:Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "VersionLabel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	-- Chữ đã được dịch qua Text.get; tắt dịch tự động của Roblox để không dịch hai lần.
	gui.AutoLocalize = false

	local label = Instance.new("TextLabel")
	label.Name = "Version"
	label.AnchorPoint = Vector2.new(1, 1)
	label.Position = UDim2.new(1, -8, 1, -6)
	label.Size = UDim2.fromOffset(0, 16)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromName("Montserrat")
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextTransparency = 0.45
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Parent = gui

	local function render()
		label.Text = Text.get("hud.version", { version = GameVersion })
	end
	render()
	Text.onLanguageChanged(render)

	gui.Parent = playerGui
end

return VersionLabelController
