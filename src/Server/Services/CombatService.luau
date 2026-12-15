--!strict
-- Bắn, nạp đạn, dùng băng gạc (CP1). Server quyết định trúng hay trượt:
-- client chỉ gửi điểm ngắm; server tự bắn tia từ vị trí nhân vật trên server,
-- kiểm tra tốc độ bắn, số đạn, trạng thái trận.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Backpack = require(ReplicatedStorage.Shared.Prototype.Backpack)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local EnemyService = require(ServerScriptService.Server.Services.EnemyService)
local Gun = require(ReplicatedStorage.Shared.Prototype.Gun)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidService = require(ServerScriptService.Server.Services.RaidService)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

local PISTOL = Config.Pistol
local MUZZLE_HEIGHT = 0.3 -- trên tâm HumanoidRootPart
local SPRINT_THRESHOLD = (Config.WalkSpeed + Config.SprintSpeed) / 2

local CombatService = {}

local rng = Random.new()
local rejected: { [Player]: number } = {}
local lastAction: { [Player]: number } = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

local function rootOf(player: Player): (Model?, BasePart?, Humanoid?)
	local character = player.Character
	if not character then
		return nil, nil, nil
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	return character, hrp, humanoid
end

local function isFiniteVector(v: Vector3): boolean
	for _, n in { v.X, v.Y, v.Z } do
		if n ~= n or math.abs(n) > 1e5 then
			return false
		end
	end
	return true
end

-- Ghi log khi một người bị từ chối nhiều (dấu hiệu bắn bằng công cụ gian lận), tối đa 1 dòng mỗi 5 giây.
local function noteRejected(player: Player, reason: string)
	local t = os.clock()
	if t - (rejected[player] or 0) > 5 then
		rejected[player] = t
		Log.warn(`Từ chối phát bắn của {player.Name}: {reason}`)
	end
end

-- Chống spam các yêu cầu không phải bắn (nạp, băng gạc): tối đa 5 lần/giây.
local function throttled(player: Player): boolean
	local t = os.clock()
	if t - (lastAction[player] or 0) < 0.2 then
		return true
	end
	lastAction[player] = t
	return false
end

-- Bắt đầu nạp và hẹn gửi lại trạng thái khi nạp xong để HUD cập nhật số đạn.
local function beginReload(player: Player, session: RaidService.Session): boolean
	if not Gun.startReload(session.gun, PISTOL, now()) then
		return false
	end
	task.delay(PISTOL.reloadSeconds + 0.05, function()
		if RaidService.get(player) == session then
			RaidService.sendSnapshot(player)
		end
	end)
	return true
end

local function onFire(player: Player, aimPoint: unknown)
	if typeof(aimPoint) ~= "Vector3" or not isFiniteVector(aimPoint) then
		return
	end
	local session = RaidService.get(player)
	if not session or session.phase ~= "active" then
		return
	end
	local character, hrp = rootOf(player)
	if not character or not hrp then
		return
	end

	local t = now()
	local result = Gun.tryFire(session.gun, PISTOL, t)
	if result ~= "ok" then
		if result == "too_fast" then
			noteRejected(player, "bắn nhanh hơn giới hạn")
		elseif result == "empty" then
			beginReload(player, session)
		end
		RaidService.sendSnapshot(player)
		return
	end

	-- Bắn ngang tầm súng; điểm ngắm chỉ dùng để lấy hướng trên mặt phẳng.
	local origin = hrp.Position + Vector3.new(0, MUZZLE_HEIGHT, 0)
	local flatDir = Vector3.new(aimPoint.X - origin.X, 0, aimPoint.Z - origin.Z)
	if flatDir.Magnitude < 0.01 then
		flatDir = hrp.CFrame.LookVector
	end
	local sprinting = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
		> SPRINT_THRESHOLD
	local spread = if sprinting then PISTOL.sprintSpreadDegrees else PISTOL.spreadDegrees
	local yaw = math.rad(rng:NextNumber(-spread, spread))
	local direction = (CFrame.Angles(0, yaw, 0) * flatDir.Unit) * PISTOL.range
	origin += flatDir.Unit * 1.2

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { character }
	local loot = workspace:FindFirstChild("Loot")
	if loot then
		table.insert(exclude, loot)
	end
	params.FilterDescendantsInstances = exclude
	local hit = workspace:Raycast(origin, direction, params)
	local endPoint = if hit then hit.Position else origin + direction

	local hitEnemy = false
	if hit then
		local enemy = EnemyService.fromPart(hit.Instance)
		if enemy then
			hitEnemy = true
			local killed = EnemyService.damage(enemy, PISTOL.damage, origin)
			if killed then
				RaidService.addKill(player)
			end
			local confirm: Remotes.HitConfirm = { position = endPoint, damage = PISTOL.damage, killed = killed }
			Net.event("HitConfirm"):FireClient(player, confirm)
		end
	end
	EnemyService.onGunshot(origin)

	local event: Remotes.ShotEvent = {
		shooterUserId = player.UserId,
		origin = origin,
		hitPosition = endPoint,
		hit = hitEnemy,
		fromEnemy = false,
	}
	Net.event("Shot"):FireAllClients(event)

	-- Bắn viên cuối thì tự nạp.
	if session.gun.mag == 0 then
		beginReload(player, session)
	end
	RaidService.sendSnapshot(player)
end

local function onReload(player: Player)
	if throttled(player) then
		return
	end
	local session = RaidService.get(player)
	if not session or session.phase ~= "active" then
		return
	end
	if beginReload(player, session) then
		RaidService.sendSnapshot(player)
	end
end

local function onUseBandage(player: Player)
	if throttled(player) then
		return
	end
	local session = RaidService.get(player)
	if not session or session.phase ~= "active" or session.healEndsAt ~= 0 then
		return
	end
	local _, _, humanoid = rootOf(player)
	if not humanoid then
		return
	end
	if humanoid.Health >= humanoid.MaxHealth then
		RaidService.toast(player, { key = "toast.full_health" })
		return
	end
	if not Backpack.removeOne(session.backpack, "med_bandage") then
		RaidService.toast(player, { key = "toast.no_bandage" })
		return
	end
	local amount = Config.Items.med_bandage.amount or 0
	session.healEndsAt = now() + Config.BandageSeconds
	RaidService.sendSnapshot(player)
	task.delay(Config.BandageSeconds, function()
		if RaidService.get(player) ~= session or session.phase ~= "active" then
			return
		end
		session.healEndsAt = 0
		local _, _, h = rootOf(player)
		if h then
			h.Health = math.min(h.MaxHealth, h.Health + amount)
			RaidService.toast(
				player,
				{ key = "toast.healed", args = { amount = amount } :: { [string]: string | number } }
			)
		end
		RaidService.sendSnapshot(player)
	end)
end

function CombatService:Start()
	Net.event("Fire").OnServerEvent:Connect(onFire)
	Net.event("Reload").OnServerEvent:Connect(onReload)
	Net.event("UseBandage").OnServerEvent:Connect(onUseBandage)
	Players.PlayerRemoving:Connect(function(player)
		rejected[player] = nil
		lastAction[player] = nil
	end)
end

return CombatService
