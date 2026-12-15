--!strict
-- Hiệu ứng từ server (CP1): phát bắn của người khác và của quái, số sát thương khi trúng,
-- thanh máu nhỏ trên đầu quái khi bị bắn.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Effects = require(script.Parent.Parent.Prototype.Effects)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

local EffectsController = {}

local player = Players.LocalPlayer

local function onShot(event: Remotes.ShotEvent)
	-- Phát của chính mình đã vẽ ngay lúc bấm.
	if event.shooterUserId == player.UserId then
		if event.hit then
			Effects.impact(event.hitPosition, true)
		end
		return
	end
	Effects.flash(event.origin, event.fromEnemy)
	Effects.tracer(event.origin, event.hitPosition, event.fromEnemy)
	Effects.impact(event.hitPosition, event.hit)
end

local function onHitConfirm(confirm: Remotes.HitConfirm)
	Effects.damageNumber(confirm.position, confirm.damage, confirm.killed)
end

-- Thanh máu trên đầu quái, chỉ hiện khi đã mất máu.
local function attachHealthBar(model: Instance)
	if not model:IsA("Model") then
		return
	end
	local humanoid = model:WaitForChild("Humanoid", 5)
	local head = model:WaitForChild("Head", 5)
	if not humanoid or not humanoid:IsA("Humanoid") or not head or not head:IsA("BasePart") then
		return
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "HealthBar"
	gui.AutoLocalize = false
	gui.Size = UDim2.fromOffset(60, 8)
	gui.StudsOffset = Vector3.new(0, 1.6, 0)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Enabled = false

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(20, 29, 41)
	back.BorderSizePixel = 0
	back.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(214, 64, 47)
	fill.BorderSizePixel = 0
	fill.Parent = back
	gui.Parent = head

	local function render()
		local ratio = if humanoid.MaxHealth > 0 then math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1) else 0
		fill.Size = UDim2.fromScale(ratio, 1)
		gui.Enabled = ratio < 1 and ratio > 0
	end
	humanoid.HealthChanged:Connect(render)
	render()
end

function EffectsController:Start()
	Net.event("Shot").OnClientEvent:Connect(onShot)
	Net.event("HitConfirm").OnClientEvent:Connect(onHitConfirm)
	CollectionService:GetInstanceAddedSignal("Enemy"):Connect(function(model)
		task.spawn(attachHealthBar, model)
	end)
	for _, model in CollectionService:GetTagged("Enemy") do
		task.spawn(attachHealthBar, model)
	end
end

return EffectsController
