--!strict
-- Bắn, nạp đạn, dùng băng gạc (CP1). Client gửi điểm ngắm, server quyết định trúng.
-- Vệt đạn của chính mình vẽ ngay (không chờ mạng) để cảm giác bắn nhạy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Effects = require(script.Parent.Parent.Prototype.Effects)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local WeaponController = {}

local player = Players.LocalPlayer
local lastShot = 0

local function isReloading(): boolean
	local snapshot = ClientState.snapshot
	return snapshot ~= nil and snapshot.reloadEndsAt ~= 0 and workspace:GetServerTimeNow() < snapshot.reloadEndsAt
end

local function fire()
	if not ClientState.isActive() or ClientState.anyWindowOpen() then
		return
	end
	local aim = ClientState.aimPoint
	local character = player.Character
	if not aim or not character then
		return
	end
	local t = os.clock()
	if t - lastShot < Config.Pistol.fireInterval then
		return
	end
	lastShot = t

	local snapshot = ClientState.snapshot
	if snapshot and snapshot.mag > 0 and not isReloading() then
		ClientState.predictShot()
		local muzzle = Effects.muzzleOf(character)
		if muzzle then
			local flatDir = Vector3.new(aim.X - muzzle.X, 0, aim.Z - muzzle.Z)
			if flatDir.Magnitude > 0.01 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local exclude: { Instance } = { character }
				local loot = workspace:FindFirstChild("Loot")
				if loot then
					table.insert(exclude, loot)
				end
				params.FilterDescendantsInstances = exclude
				local dir = flatDir.Unit * Config.Pistol.range
				local hit = workspace:Raycast(muzzle, dir, params)
				Effects.flash(muzzle, false)
				Effects.tracer(muzzle, if hit then hit.Position else muzzle + dir, false)
			end
		end
	end
	-- Hết đạn thì server tự nạp.
	Net.event("Fire"):FireServer(aim)
end

function WeaponController:Start()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			fire()
		elseif input.KeyCode == Enum.KeyCode.R then
			if ClientState.isActive() then
				Net.event("Reload"):FireServer()
			end
		elseif input.KeyCode == Enum.KeyCode.H then
			if ClientState.isActive() then
				Net.event("UseBandage"):FireServer()
			end
		end
	end)
end

return WeaponController
