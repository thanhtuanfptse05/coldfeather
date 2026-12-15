--!strict
-- Dựng map xám của bản chơi thử CP1 từ Shared/Prototype/Layout.
-- Không đụng assets/maps (của Tuán). Nếu Workspace đã có thư mục "Map" thì không dựng khối,
-- chỉ dùng bố cục (điểm xuất phát, điểm thoát, thùng, tuần tra) từ Layout.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Layout = require(ReplicatedStorage.Shared.Prototype.Layout)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local GreyboxMap = {}

local built = false

local function color(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function part(props: {
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: { number },
	material: Enum.Material?,
	parent: Instance,
	canCollide: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
}): Part
	local p = Instance.new("Part")
	p.Name = props.name
	p.Anchored = true
	p.Size = props.size
	p.CFrame = props.cframe
	p.Color = color(props.color)
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.CanCollide = if props.canCollide == nil then true else props.canCollide
	p.Transparency = props.transparency or 0
	if props.shape then
		p.Shape = props.shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = props.parent
	return p
end

local function buildGeometry(root: Folder)
	local c = Config.Colors
	local size = Layout.Size
	local half = size / 2
	local h = Layout.WallHeight

	part({
		name = "Ground",
		size = Vector3.new(size + 8, 2, size + 8),
		cframe = CFrame.new(0, -1, 0),
		color = c.snow,
		material = Enum.Material.Snow,
		parent = root,
	})

	for i, offset in { Vector3.new(0, 0, -half - 1), Vector3.new(0, 0, half + 1) } do
		part({
			name = `BoundaryNS{i}`,
			size = Vector3.new(size + 4, h, 2),
			cframe = CFrame.new(offset + Vector3.new(0, h / 2, 0)),
			color = c.steelShadow,
			parent = root,
		})
	end
	for i, offset in { Vector3.new(-half - 1, 0, 0), Vector3.new(half + 1, 0, 0) } do
		part({
			name = `BoundaryEW{i}`,
			size = Vector3.new(2, h, size + 4),
			cframe = CFrame.new(offset + Vector3.new(0, h / 2, 0)),
			color = c.steelShadow,
			parent = root,
		})
	end

	for i, b in Layout.Blocks do
		part({
			name = if b.kind == "low" then `LowWall{i}` else `Block{i}`,
			size = Vector3.new(b.size.x, b.size.y, b.size.z),
			cframe = CFrame.new(b.x, b.size.y / 2, b.z),
			color = if b.kind == "low" then c.steel else c.steelShadow,
			material = if b.kind == "low" then Enum.Material.Concrete else Enum.Material.Metal,
			parent = root,
		})
	end

	part({
		name = "SpawnPad",
		size = Vector3.new(10, 0.2, 10),
		cframe = CFrame.new(Layout.Spawn.x, 0.1, Layout.Spawn.z),
		color = c.parkaRed,
		parent = root,
		canCollide = false,
		transparency = 0.4,
	})
end

local function buildExtracts(root: Folder)
	local c = Config.Colors
	for i, e in Layout.Extracts do
		local beacon = part({
			name = `ExtractBeacon{i}`,
			size = Vector3.new(2, 14, 2),
			cframe = CFrame.new(e.x, 7, e.z),
			-- Neon cộng Bloom làm màu sáng hẳn lên (ra vàng), nên dùng sắc tối của signal_orange.
			color = c.signalOrangeShadow,
			material = Enum.Material.Neon,
			parent = root,
		})
		local light = Instance.new("PointLight")
		light.Color = color(c.signalOrange)
		light.Range = 24
		light.Brightness = 2
		light.Parent = beacon

		part({
			name = `ExtractRing{i}`,
			size = Vector3.new(0.2, Config.ExtractRadius * 2, Config.ExtractRadius * 2),
			cframe = CFrame.new(e.x, 0.1, e.z) * CFrame.Angles(0, 0, math.rad(90)),
			color = c.signalOrange,
			material = Enum.Material.SmoothPlastic,
			parent = root,
			canCollide = false,
			transparency = 0.35,
			shape = Enum.PartType.Cylinder,
		}).CanQuery =
			false
	end
end

-- Dựng map một lần. Gọi được nhiều lần, chỉ dựng lần đầu.
function GreyboxMap.ensure()
	if built then
		return
	end
	built = true
	if workspace:FindFirstChild("Map") then
		Log.info("Đã có Workspace.Map, không dựng map xám (vẫn dùng bố cục của Layout)")
		return
	end
	local root = Instance.new("Folder")
	root.Name = "GreyboxMap"
	buildGeometry(root)
	buildExtracts(root)
	root.Parent = workspace
	Log.info(`Đã dựng map xám: {#Layout.Blocks} khối, {#Layout.Extracts} điểm thoát`)
end

function GreyboxMap.spawnCFrame(index: number): CFrame
	-- Người chơi thứ hai trở đi đứng lệch sang bên, quay mặt về bắc (-z).
	local offset = ((index - 1) % 4) * 3 - 4.5
	return CFrame.new(Layout.Spawn.x + offset, 3, Layout.Spawn.z)
end

function GreyboxMap.extractPositions(): { Vector3 }
	local list: { Vector3 } = {}
	for _, e in Layout.Extracts do
		table.insert(list, Vector3.new(e.x, e.y, e.z))
	end
	return list
end

return GreyboxMap
