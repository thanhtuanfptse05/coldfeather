--!strict
-- Trận của từng người chơi (CP1): vào trận, đồng hồ, điểm thoát, 3 kết cục, chơi lại.
-- Giữ "phiên" của mỗi người: súng, túi, số quái hạ. Các Service khác đọc phiên qua RaidService.get.
-- Thế giới (quái, thùng) dùng chung cả server: làm mới khi có người vào trận mà không ai đang chơi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Backpack = require(ReplicatedStorage.Shared.Prototype.Backpack)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local GreyboxMap = require(ServerScriptService.Server.Prototype.GreyboxMap)
local Gun = require(ReplicatedStorage.Shared.Prototype.Gun)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidClock = require(ReplicatedStorage.Shared.Prototype.RaidClock)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

export type Session = {
	player: Player,
	phase: Remotes.RaidPhase,
	startedAt: number,
	endsAt: number,
	endedAt: number,
	gun: Gun.State,
	backpack: Backpack.State,
	kills: number,
	extractProgress: number,
	healEndsAt: number,
	character: Model?,
}

local RaidService = {}

local sessions: { [Player]: Session } = {}
local resetListeners: { () -> () } = {}
local joinOrder = 0
local lastProgressSent: { [Player]: number } = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

local function valueOf(itemId: string): number
	local item = Config.Items[itemId]
	return if item then item.value else 0
end

-- Đăng ký hàm chạy khi thế giới được làm mới (quái, thùng). Gọi trong Init của Service khác
-- (chỉ ghi nhận hàm, không chạy gì nên an toàn với thứ tự nạp).
function RaidService.onWorldReset(callback: () -> ())
	table.insert(resetListeners, callback)
end

function RaidService.get(player: Player): Session?
	return sessions[player]
end

function RaidService.isActive(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.phase == "active"
end

-- Nhân vật còn sống của người đang trong trận.
function RaidService.activeCharacters(): { Model }
	local list: { Model } = {}
	for _, session in sessions do
		local character = session.character
		if session.phase == "active" and character and character.Parent then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				table.insert(list, character)
			end
		end
	end
	return list
end

-- Quái chưa bắn trong vài giây đầu trận của người này.
function RaidService.isProtected(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and now() - session.startedAt < Config.SpawnProtectionSeconds
end

function RaidService.sendSnapshot(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	Gun.update(session.gun, Config.Pistol, now())
	local snapshot: Remotes.PlayerSnapshot = {
		phase = session.phase,
		raidEndsAt = session.endsAt,
		mag = session.gun.mag,
		reserve = session.gun.reserve,
		magSize = Config.Pistol.magSize,
		reloadEndsAt = session.gun.reloadEndsAt,
		healEndsAt = session.healEndsAt,
		extractProgress = session.extractProgress / Config.ExtractSeconds,
		backpack = table.clone(session.backpack.items),
		capacity = session.backpack.capacity,
	}
	Net.event("Snapshot"):FireClient(player, snapshot)
	lastProgressSent[player] = session.extractProgress
end

function RaidService.addKill(player: Player)
	local session = sessions[player]
	if session and session.phase == "active" then
		session.kills += 1
	end
end

function RaidService.toast(player: Player, toast: Remotes.ToastEvent)
	Net.event("Toast"):FireClient(player, toast)
end

local function attachGun(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	-- Súng tạm: khối đen chĩa về phía trước, bên phải nhân vật. Model thật là X0.3 của Codex.
	local gun = Instance.new("Part")
	gun.Name = "Gun"
	gun.Size = Vector3.new(0.4, 0.5, 1.8)
	gun.Color = Color3.fromRGB(Config.Colors.bootBlack[1], Config.Colors.bootBlack[2], Config.Colors.bootBlack[3])
	gun.Material = Enum.Material.SmoothPlastic
	gun.CanCollide = false
	gun.CanQuery = false
	gun.CanTouch = false
	gun.Massless = true
	gun.CFrame = root.CFrame * CFrame.new(1, 0.3, -1.3)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = gun
	weld.Parent = gun
	gun.Parent = character
end

local function finish(player: Player, outcome: Remotes.RaidOutcome)
	local session = sessions[player]
	if not session or session.phase ~= "active" then
		return
	end
	session.phase = "ended"
	session.endedAt = now()
	session.extractProgress = 0
	local items = Backpack.takeAll(session.backpack)

	local character = session.character
	if character then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			-- Đứng yên tại chỗ trong lúc xem màn kết quả.
			root.Anchored = true
		end
	end

	local result: Remotes.RaidResult = {
		outcome = outcome,
		items = items,
		value = Backpack.totalValue(items, valueOf),
		seconds = math.floor(session.endedAt - session.startedAt),
		kills = session.kills,
	}
	Log.info(
		`{player.Name} kết thúc trận: {outcome}, {#items} món, giá trị {result.value}, hạ {session.kills}`
	)
	RaidService.sendSnapshot(player)
	Net.event("RaidResult"):FireClient(player, result)
end

local function anyoneActive(except: Player?): boolean
	for other, session in sessions do
		if other ~= except and session.phase == "active" then
			return true
		end
	end
	return false
end

local function begin(player: Player)
	GreyboxMap.ensure()
	if not anyoneActive(player) then
		for _, callback in resetListeners do
			local ok, err = pcall(function()
				callback()
				return true
			end)
			if not ok then
				Log.error(`Làm mới thế giới lỗi: {err}`)
			end
		end
	end

	joinOrder += 1
	local startAt = now()
	local session: Session = {
		player = player,
		phase = "active",
		startedAt = startAt,
		endsAt = startAt + Config.RaidSeconds,
		endedAt = 0,
		gun = Gun.new(Config.Pistol),
		backpack = Backpack.new(Config.BackpackCapacity),
		kills = 0,
		extractProgress = 0,
		healEndsAt = 0,
		character = nil,
	}
	sessions[player] = session

	player:LoadCharacterAsync()
	local character = player.Character
	if not character or sessions[player] ~= session then
		return
	end
	session.character = character
	character:PivotTo(GreyboxMap.spawnCFrame(joinOrder))

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.MaxHealth = Config.MaxHealth
		humanoid.Health = Config.MaxHealth
		humanoid.WalkSpeed = Config.WalkSpeed
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 0
		humanoid.Died:Connect(function()
			if sessions[player] == session then
				finish(player, "dead")
			end
		end)
	end
	-- Tắt hồi máu tự động mặc định của Roblox (script "Health" trong nhân vật): máu chỉ hồi bằng băng gạc.
	local regen = character:FindFirstChild("Health")
	if regen and regen:IsA("Script") then
		regen:Destroy()
	end
	attachGun(character)
	RaidService.sendSnapshot(player)
end

local function onPlayAgain(player: Player)
	local session = sessions[player]
	-- Chỉ khi đã có màn kết quả, và chờ 1 giây để tránh bấm đúp.
	if not session or session.phase ~= "ended" or now() - session.endedAt < 1 then
		return
	end
	begin(player)
end

local function step(dt: number)
	local t = now()
	local extracts = GreyboxMap.extractPositions()
	for player, session in sessions do
		if session.phase ~= "active" then
			continue
		end
		if t >= session.endsAt then
			finish(player, "timeout")
			continue
		end
		local character = session.character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			continue
		end
		local p = root.Position
		local inside = false
		for _, e in extracts do
			if RaidClock.insideCircle(p.X, p.Y, p.Z, e.X, e.Y, e.Z, Config.ExtractRadius, 8) then
				inside = true
				break
			end
		end
		local progress, done = RaidClock.stepExtract(session.extractProgress, inside, dt, Config.ExtractSeconds)
		session.extractProgress = progress
		if done then
			finish(player, "extracted")
		elseif
			math.abs(progress - (lastProgressSent[player] or 0)) >= 0.1
			or (progress == 0 and (lastProgressSent[player] or 0) ~= 0)
		then
			RaidService.sendSnapshot(player)
		end
	end
end

function RaidService:Start()
	Players.CharacterAutoLoads = false
	GreyboxMap.ensure()

	Net.event("PlayAgain").OnServerEvent:Connect(onPlayAgain)

	Players.PlayerAdded:Connect(begin)
	for _, player in Players:GetPlayers() do
		task.spawn(begin, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
		lastProgressSent[player] = nil
	end)

	RunService.Heartbeat:Connect(step)
end

return RaidService
