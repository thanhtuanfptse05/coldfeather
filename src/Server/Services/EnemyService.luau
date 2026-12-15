--!strict
-- Quái tạm "Hải Cẩu Thuê" (CP1): khối kaki có Humanoid, tuần tra, đuổi, bắn lại.
-- Quyết định trạng thái nằm ở Shared/Prototype/EnemyBrain (logic thuần, có test);
-- file này lo phần 3D: nhìn, nghe, tìm đường, bắn, gục, rơi túi đồ.

local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local EnemyBrain = require(ReplicatedStorage.Shared.Prototype.EnemyBrain)
local Layout = require(ReplicatedStorage.Shared.Prototype.Layout)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local LootService = require(ServerScriptService.Server.Services.LootService)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidService = require(ServerScriptService.Server.Services.RaidService)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

local ENEMY_TAG = "Enemy"
local EYE_HEIGHT = 1 -- trên tâm thân, ngang tầm súng người chơi: tường thấp che được
local SPEC = Config.Enemy

type Enemy = {
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	brain: EnemyBrain.Memory,
	patrol: { Vector3 },
	patrolIndex: number,
	patrolWaitUntil: number,
	lastKnown: Vector3?,
	heardAt: Vector3?,
	path: { Vector3 },
	pathIndex: number,
	pathGoal: Vector3?,
	pathComputedAt: number,
	removed: boolean,
}

local EnemyService = {}

local enemies: { [Model]: Enemy } = {}
local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "Enemies"

local function color(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function weldPart(
	rootPart: BasePart,
	model: Model,
	props: {
		name: string,
		size: Vector3,
		offset: CFrame,
		color: { number },
		material: Enum.Material?,
	}
)
	local p = Instance.new("Part")
	p.Name = props.name
	p.Size = props.size
	p.Color = color(props.color)
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.Massless = true
	p.CFrame = rootPart.CFrame * props.offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = rootPart
	weld.Part1 = p
	weld.Parent = p
	p.Parent = model
end

local function buildModel(position: Vector3): (Model, BasePart, Humanoid)
	local model = Instance.new("Model")
	model.Name = "SealMerc"

	-- Thân là HumanoidRootPart (khối 3 x 4 x 2), đầu và súng hàn lên trên. Tổng cao khoảng 5 stud.
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(3, 4, 2)
	root.Color = color(Config.Colors.mercKhaki)
	root.Material = Enum.Material.SmoothPlastic
	root.CFrame = CFrame.new(position + Vector3.new(0, 2.1, 0))
	root.Parent = model
	model.PrimaryPart = root

	weldPart(root, model, {
		name = "Head",
		size = Vector3.new(2.2, 1.1, 1.8),
		offset = CFrame.new(0, 2.55, 0),
		color = Config.Colors.furCream,
	})
	weldPart(root, model, {
		name = "Goggles",
		size = Vector3.new(1.8, 0.35, 0.3),
		offset = CFrame.new(0, 2.6, -0.95),
		color = Config.Colors.night,
	})
	weldPart(root, model, {
		name = "Gun",
		size = Vector3.new(0.4, 0.5, 2),
		offset = CFrame.new(1.2, 1, -1.4),
		color = Config.Colors.bootBlack,
	})

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = 0.1
	humanoid.MaxHealth = SPEC.maxHealth
	humanoid.Health = SPEC.maxHealth
	humanoid.WalkSpeed = SPEC.patrolSpeed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = 0
	humanoid.BreakJointsOnDeath = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = model

	CollectionService:AddTag(model, ENEMY_TAG)
	model.Parent = folder
	root:SetNetworkOwner(nil)
	return model, root, humanoid
end

local function eye(enemy: Enemy): Vector3
	return enemy.root.Position + Vector3.new(0, EYE_HEIGHT, 0)
end

local function rayParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { folder }
	local loot = workspace:FindFirstChild("Loot")
	if loot then
		table.insert(exclude, loot)
	end
	params.FilterDescendantsInstances = exclude
	return params
end

-- Không có tường chắn giữa mắt quái và nhân vật?
local function lineOfSight(from: Vector3, character: Model, target: Vector3): boolean
	local result = workspace:Raycast(from, target - from, rayParams())
	return result == nil or result.Instance:IsDescendantOf(character)
end

type Target = { character: Model, root: BasePart, distance: number, player: Player? }

local function nearestTarget(enemy: Enemy): Target?
	local best: Target? = nil
	for _, character in RaidService.activeCharacters() do
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			local distance = (hrp.Position - enemy.root.Position).Magnitude
			if best == nil or distance < best.distance then
				best = {
					character = character,
					root = hrp,
					distance = distance,
					player = Players:GetPlayerFromCharacter(character),
				}
			end
		end
	end
	return best
end

local function canSee(enemy: Enemy, target: Target): boolean
	if target.distance > SPEC.sightRange then
		return false
	end
	if EnemyBrain.usesFieldOfView(enemy.brain) then
		local toTarget = flat(target.root.Position - enemy.root.Position)
		local look = flat(enemy.root.CFrame.LookVector)
		if toTarget.Magnitude > 1 and look.Magnitude > 0 then
			local cosHalf = math.cos(math.rad(SPEC.sightFovDegrees / 2))
			if toTarget.Unit:Dot(look.Unit) < cosHalf then
				return false
			end
		end
	end
	return lineOfSight(eye(enemy), target.character, target.root.Position)
end

local function face(enemy: Enemy, point: Vector3)
	local from = enemy.root.Position
	local dir = flat(point - from)
	if dir.Magnitude > 0.1 then
		enemy.root.CFrame = CFrame.lookAt(from, from + dir)
	end
end

local function stop(enemy: Enemy)
	enemy.humanoid:MoveTo(enemy.root.Position)
	enemy.path = {}
	enemy.pathGoal = nil
end

-- Đi tới goal, vòng qua tường bằng PathfindingService. Tính lại đường mỗi giây hoặc khi đích dời xa.
local function moveTo(enemy: Enemy, goal: Vector3, now: number)
	local needPath = enemy.pathGoal == nil
		or (enemy.pathGoal :: Vector3 - goal).Magnitude > 6
		or now - enemy.pathComputedAt > 1
	if needPath then
		enemy.pathGoal = goal
		enemy.pathComputedAt = now
		local path = PathfindingService:CreatePath({
			AgentRadius = 2,
			AgentHeight = 5,
			AgentCanJump = false,
		})
		local ok = pcall(function()
			path:ComputeAsync(enemy.root.Position, goal)
		end)
		if enemy.removed then
			return
		end
		local points: { Vector3 } = {}
		if ok and path.Status == Enum.PathStatus.Success then
			for _, waypoint in path:GetWaypoints() do
				table.insert(points, waypoint.Position)
			end
		else
			table.insert(points, goal)
		end
		enemy.path = points
		enemy.pathIndex = math.min(2, #points)
	end

	local waypoint = enemy.path[enemy.pathIndex]
	while waypoint and (flat(waypoint - enemy.root.Position)).Magnitude < 3 and enemy.pathIndex < #enemy.path do
		enemy.pathIndex += 1
		waypoint = enemy.path[enemy.pathIndex]
	end
	if waypoint then
		enemy.humanoid:MoveTo(waypoint)
	end
end

local function patrol(enemy: Enemy, now: number)
	enemy.humanoid.WalkSpeed = SPEC.patrolSpeed
	local goal = enemy.patrol[enemy.patrolIndex]
	if now < enemy.patrolWaitUntil then
		stop(enemy)
		return
	end
	if (flat(goal - enemy.root.Position)).Magnitude < 3 then
		enemy.patrolWaitUntil = now + rng:NextNumber(SPEC.patrolWaitMin, SPEC.patrolWaitMax)
		enemy.patrolIndex = enemy.patrolIndex % #enemy.patrol + 1
		stop(enemy)
		return
	end
	moveTo(enemy, goal, now)
end

local function shootAt(enemy: Enemy, target: Target)
	face(enemy, target.root.Position)
	local origin = eye(enemy) + enemy.root.CFrame.LookVector * 1.6
	local aim = target.root.Position
	local hit = rng:NextNumber() < SPEC.hitChance and lineOfSight(origin, target.character, aim)
	if not hit then
		-- Trượt: lệch sang bên 3 đến 6 stud.
		local side = enemy.root.CFrame.RightVector * rng:NextNumber(3, 6) * (if rng:NextNumber() < 0.5 then -1 else 1)
		aim += side
	end
	local direction = (aim - origin).Unit * SPEC.sightRange * 1.5
	local result = workspace:Raycast(origin, direction, rayParams())
	local endPoint = if result then result.Position else origin + direction

	if hit then
		local humanoid = target.character:FindFirstChildOfClass("Humanoid")
		local protected = target.player ~= nil and RaidService.isProtected(target.player)
		if humanoid and not protected then
			humanoid:TakeDamage(SPEC.damage)
		end
	end

	local event: Remotes.ShotEvent = {
		shooterUserId = nil,
		origin = origin,
		hitPosition = endPoint,
		hit = hit,
		fromEnemy = true,
	}
	Net.event("Shot"):FireAllClients(event)
end

local function think(enemy: Enemy)
	local now = os.clock()
	local target = nearestTarget(enemy)
	local sees = target ~= nil and canSee(enemy, target)
	local heard = enemy.heardAt ~= nil
	if target and sees then
		enemy.lastKnown = target.root.Position
	elseif heard then
		enemy.lastKnown = enemy.heardAt
	end
	enemy.heardAt = nil

	local decision = EnemyBrain.decide(enemy.brain, {
		sees = sees,
		distance = if target then target.distance else math.huge,
		heard = heard,
	}, SPEC, now)

	if decision.move == "patrol" then
		patrol(enemy, now)
	elseif decision.move == "hold" and target then
		stop(enemy)
		face(enemy, target.root.Position)
	elseif decision.move == "target" and target then
		enemy.humanoid.WalkSpeed = SPEC.chaseSpeed
		moveTo(enemy, target.root.Position, now)
	elseif decision.move == "last_known" and enemy.lastKnown then
		enemy.humanoid.WalkSpeed = SPEC.chaseSpeed
		local goal = enemy.lastKnown :: Vector3
		if (flat(goal - enemy.root.Position)).Magnitude < 4 then
			stop(enemy)
		else
			moveTo(enemy, goal, now)
		end
	end

	if decision.shoot and target then
		shootAt(enemy, target)
	end
end

local function fall(enemy: Enemy)
	enemy.removed = true
	CollectionService:RemoveTag(enemy.model, ENEMY_TAG)
	enemies[enemy.model] = nil
	local root = enemy.root
	root.Anchored = true
	for _, d in enemy.model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery = false
			d.CanCollide = false
		end
	end
	local fallen = root.CFrame * CFrame.new(0, -1.2, 0) * CFrame.Angles(math.rad(-85), 0, 0)
	TweenService:Create(root, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = fallen })
		:Play()
	local position = root.Position
	task.delay(1, function()
		enemy.model:Destroy()
		LootService.spawnBag(position)
	end)
end

local function spawnEnemy(position: Vector3, patrolPoints: { Vector3 }, startIndex: number)
	local model, root, humanoid = buildModel(position)
	local enemy: Enemy = {
		model = model,
		root = root,
		humanoid = humanoid,
		brain = EnemyBrain.new(),
		patrol = patrolPoints,
		patrolIndex = startIndex,
		patrolWaitUntil = 0,
		lastKnown = nil,
		heardAt = nil,
		path = {},
		pathIndex = 1,
		pathGoal = nil,
		pathComputedAt = 0,
		removed = false,
	}
	enemies[model] = enemy
	humanoid.Died:Connect(function()
		if not enemy.removed then
			fall(enemy)
		end
	end)
	task.spawn(function()
		-- Lệch nhịp nghĩ giữa các quái để không dồn vào cùng một frame.
		task.wait(rng:NextNumber(0, SPEC.thinkInterval))
		while not enemy.removed do
			local ok, err = pcall(function()
				think(enemy)
				return true
			end)
			if not ok then
				Log.error(`Quái lỗi khi nghĩ: {err}`)
				task.wait(1)
			end
			task.wait(SPEC.thinkInterval)
		end
	end)
end

local function resetWorld()
	for _, enemy in enemies do
		enemy.removed = true
	end
	table.clear(enemies)
	folder:ClearAllChildren()

	local count = 0
	for _, zone in Layout.Zones do
		local points: { Vector3 } = {}
		for _, p in zone.patrol do
			table.insert(points, Vector3.new(p.x, p.y, p.z))
		end
		for i = 1, zone.enemies do
			local index = (i - 1) % #points + 1
			spawnEnemy(points[index], points, index % #points + 1)
			count += 1
		end
	end
	Log.info(`Đã đặt {count} quái`)
end

-- Quái mà part này thuộc về (nil nếu không phải quái còn sống).
function EnemyService.fromPart(part: Instance): Model?
	local model = part:FindFirstAncestorOfClass("Model")
	if model and enemies[model] then
		return model
	end
	return nil
end

-- Gây sát thương. Trả về true nếu phát này hạ gục quái. Bị bắn thì quái quay về phía người bắn.
function EnemyService.damage(model: Model, amount: number, from: Vector3): boolean
	local enemy = enemies[model]
	if not enemy or enemy.humanoid.Health <= 0 then
		return false
	end
	enemy.heardAt = from
	enemy.humanoid:TakeDamage(amount)
	return enemy.humanoid.Health <= 0
end

-- Tiếng súng của người chơi: quái trong tầm nghe quay về phía đó.
function EnemyService.onGunshot(position: Vector3)
	for _, enemy in enemies do
		if (enemy.root.Position - position).Magnitude <= SPEC.hearingRange then
			enemy.heardAt = position
		end
	end
end

function EnemyService:Init()
	folder.Parent = workspace
	RaidService.onWorldReset(resetWorld)
end

return EnemyService
