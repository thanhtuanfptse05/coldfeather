--!strict
-- Thùng đồ và túi rơi (CP1). Server giữ đồ trong từng thùng: món đã lấy là mất khỏi thùng,
-- nên hai người mở cùng một thùng không nhân đôi được đồ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

local Backpack = require(ReplicatedStorage.Shared.Prototype.Backpack)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Gun = require(ReplicatedStorage.Shared.Prototype.Gun)
local Layout = require(ReplicatedStorage.Shared.Prototype.Layout)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local LootRoll = require(ReplicatedStorage.Shared.Prototype.LootRoll)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidService = require(ServerScriptService.Server.Services.RaidService)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)

-- Thẻ CollectionService để client tìm nút giữ E và dịch chữ trên đó.
local PROMPT_TAG = "LootPrompt"

type Container = {
	id: string,
	titleKey: string,
	part: BasePart,
	items: { string },
	viewers: { [Player]: boolean },
}

local LootService = {}

local containers: { [string]: Container } = {}
local nextId = 0
local rng = Random.new()
local lastTake: { [Player]: number } = {}

local root = Instance.new("Folder")
root.Name = "Loot"

local function randomInt(min: number, max: number): number
	return rng:NextInteger(min, max)
end

local function view(container: Container, closed: boolean): Remotes.ContainerView
	return {
		containerId = container.id,
		titleKey = container.titleKey,
		items = table.clone(container.items),
		closed = closed,
	}
end

local function sendView(player: Player, container: Container, closed: boolean)
	Net.event("ContainerView"):FireClient(player, view(container, closed))
end

local function closeFor(player: Player, container: Container)
	if container.viewers[player] then
		container.viewers[player] = nil
		sendView(player, container, true)
	end
end

local function distanceTo(player: Player, part: BasePart): number
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return math.huge
	end
	return (hrp.Position - part.Position).Magnitude
end

local function register(part: BasePart, titleKey: string, items: { string }, holdSeconds: number): Container
	nextId += 1
	local id = `c{nextId}`
	local container: Container = {
		id = id,
		titleKey = titleKey,
		part = part,
		items = items,
		viewers = {},
	}
	containers[id] = container

	local prompt = Instance.new("ProximityPrompt")
	-- Chữ trên nút do client điền bằng Text.get (LootController), theo ngôn ngữ của từng người.
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = holdSeconds
	prompt.MaxActivationDistance = Config.LootOpenDistance
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("TitleKey", titleKey)
	CollectionService:AddTag(prompt, PROMPT_TAG)
	prompt.Triggered:Connect(function(player)
		if not RaidService.isActive(player) or containers[id] ~= container then
			return
		end
		if distanceTo(player, part) > Config.LootOpenDistance + 2 then
			return
		end
		container.viewers[player] = true
		sendView(player, container, false)
	end)
	prompt.Parent = part
	return container
end

local function color(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function spawnCrate(position: Vector3, lootTable: string)
	local crate = Instance.new("Part")
	crate.Name = "Crate"
	crate.Anchored = true
	crate.Size = Vector3.new(4, 2.5, 3)
	crate.CFrame = CFrame.new(position + Vector3.new(0, 1.25, 0))
	crate.Color = color(Config.Colors.signalOrange)
	crate.Material = Enum.Material.SmoothPlastic
	crate.Parent = root

	local lid = Instance.new("Part")
	lid.Name = "Lid"
	lid.Anchored = true
	lid.CanCollide = false
	lid.Size = Vector3.new(4.2, 0.4, 3.2)
	lid.CFrame = crate.CFrame * CFrame.new(0, 1.45, 0)
	lid.Color = color(Config.Colors.steel)
	lid.Material = Enum.Material.Metal
	lid.Parent = crate

	register(crate, "loot.crate", LootRoll.roll(Config.LootTables[lootTable], randomInt), 1)
end

-- Túi đồ rơi khi quái gục. Gọi từ EnemyService.
function LootService.spawnBag(position: Vector3)
	local items = LootRoll.roll(Config.LootTables.enemy_drop, randomInt)
	if #items == 0 then
		return
	end
	local bag = Instance.new("Part")
	bag.Name = "DroppedBag"
	bag.Anchored = true
	bag.CanCollide = false
	bag.Size = Vector3.new(2, 1, 2)
	bag.CFrame = CFrame.new(position.X, 0.5, position.Z)
	bag.Color = color(Config.Colors.mercKhaki)
	bag.Material = Enum.Material.Fabric
	bag.Parent = root
	register(bag, "loot.bag", items, 0.5)
end

local function clearWorld()
	for _, container in containers do
		for player in container.viewers do
			closeFor(player, container)
		end
	end
	table.clear(containers)
	root:ClearAllChildren()
end

local function resetWorld()
	clearWorld()
	for _, zone in Layout.Zones do
		for _, spot in zone.crates do
			spawnCrate(Vector3.new(spot.x, spot.y, spot.z), zone.lootTable)
		end
	end
	Log.info("Đã đặt lại thùng đồ")
end

-- Cho một món vào người chơi. Trả về true nếu nhận được (hộp đạn cộng thẳng vào đạn dự trữ).
local function give(player: Player, itemId: string): boolean
	local session = RaidService.get(player)
	local item = Config.Items[itemId]
	if not session or not item then
		return false
	end
	if item.kind == "ammo" then
		local amount = item.amount or 0
		Gun.addReserve(session.gun, amount)
		RaidService.toast(
			player,
			{ key = "toast.ammo_added", args = { count = amount } :: { [string]: string | number } }
		)
		return true
	end
	if not Backpack.add(session.backpack, itemId) then
		RaidService.toast(player, { key = "toast.bag_full" })
		return false
	end
	RaidService.toast(player, { key = "toast.picked", keyArgs = { item = item.nameKey } })
	return true
end

-- Kiểm tra chung cho mọi yêu cầu lấy đồ: kiểu, tần suất, trạng thái, khoảng cách.
local function validRequest(player: Player, containerId: unknown): Container?
	if typeof(containerId) ~= "string" or #containerId > 16 then
		return nil
	end
	local t = os.clock()
	if t - (lastTake[player] or 0) < 0.08 then
		return nil
	end
	lastTake[player] = t
	local container = containers[containerId]
	if not container or not container.viewers[player] or not RaidService.isActive(player) then
		return nil
	end
	if distanceTo(player, container.part) > Config.LootKeepOpenDistance + 2 then
		closeFor(player, container)
		return nil
	end
	return container
end

local function refreshViewers(container: Container)
	for viewer in container.viewers do
		sendView(viewer, container, false)
	end
end

local function onTakeItem(player: Player, containerId: unknown, index: unknown)
	local container = validRequest(player, containerId)
	if not container or typeof(index) ~= "number" or index ~= math.floor(index) then
		return
	end
	local itemId = container.items[index]
	if not itemId then
		-- Món đã bị người khác lấy: gửi lại danh sách mới.
		sendView(player, container, false)
		return
	end
	if give(player, itemId) then
		table.remove(container.items, index)
		RaidService.sendSnapshot(player)
	end
	refreshViewers(container)
end

local function onTakeAll(player: Player, containerId: unknown)
	local container = validRequest(player, containerId)
	if not container then
		return
	end
	while #container.items > 0 do
		if not give(player, container.items[1]) then
			-- Túi đầy: dừng ở đây, phần còn lại vẫn trong thùng.
			break
		end
		table.remove(container.items, 1)
	end
	RaidService.sendSnapshot(player)
	refreshViewers(container)
end

local function onClose(player: Player, containerId: unknown)
	if typeof(containerId) ~= "string" then
		return
	end
	local container = containers[containerId]
	if container then
		container.viewers[player] = nil
	end
end

function LootService:Init()
	root.Parent = workspace
	RaidService.onWorldReset(resetWorld)
end

function LootService:Start()
	Net.event("TakeItem").OnServerEvent:Connect(onTakeItem)
	Net.event("TakeAll").OnServerEvent:Connect(onTakeAll)
	Net.event("CloseContainer").OnServerEvent:Connect(onClose)
	Players.PlayerRemoving:Connect(function(player)
		lastTake[player] = nil
		for _, container in containers do
			container.viewers[player] = nil
		end
	end)

	-- Đi xa quá thì đóng cửa sổ.
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		for _, container in containers do
			for viewer in container.viewers do
				if
					not RaidService.isActive(viewer)
					or distanceTo(viewer, container.part) > Config.LootKeepOpenDistance
				then
					closeFor(viewer, container)
				end
			end
		end
	end)
end

return LootService
