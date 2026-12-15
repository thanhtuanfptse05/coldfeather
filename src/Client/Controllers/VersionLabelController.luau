--!strict
-- Hiện số phiên bản nhỏ ở góc dưới phải, để người chơi báo lỗi kèm số này.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameVersion = require(ReplicatedStorage.Shared.GameVersion)

local VersionLabelController = {}

function VersionLabelController:Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "VersionLabel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000

	local label = Instance.new("TextLabel")
	label.Name = "Version"
	label.AnchorPoint = Vector2.new(1, 1)
	label.Position = UDim2.new(1, -8, 1, -6)
	label.Size = UDim2.fromOffset(120, 16)
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromName("Montserrat")
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextTransparency = 0.45
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Text = `v{GameVersion}`
	label.Parent = gui

	gui.Parent = playerGui
end

return VersionLabelController
