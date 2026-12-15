--!strict
-- Hiệu ứng bắn phía client (CP1): vệt đạn, chớp lửa đầu nòng, tia lửa chỗ trúng, số sát thương.
-- Chỉ là hình ảnh; trúng hay trượt do server quyết định.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local Effects = {}

local PLAYER_TRACER = Color3.fromRGB(255, 224, 150)
local ENEMY_TRACER = Color3.fromRGB(255, 96, 80)

local folder: Folder? = nil
local function effectsFolder(): Folder
	local f = folder
	if f and f.Parent then
		return f
	end
	local created = Instance.new("Folder")
	created.Name = "Effects"
	created.Parent = workspace
	folder = created
	return created
end

local function neonPart(size: Vector3, cframe: CFrame, color: Color3, transparency: number): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = size
	p.CFrame = cframe
	p.Transparency = transparency
	p.Parent = effectsFolder()
	return p
end

function Effects.tracer(origin: Vector3, target: Vector3, fromEnemy: boolean)
	local length = (target - origin).Magnitude
	if length < 0.1 then
		return
	end
	local color = if fromEnemy then ENEMY_TRACER else PLAYER_TRACER
	local beam = neonPart(
		Vector3.new(0.15, 0.15, length),
		CFrame.lookAt(origin, target) * CFrame.new(0, 0, -length / 2),
		color,
		0.1
	)
	TweenService:Create(beam, TweenInfo.new(0.12), { Transparency = 1 }):Play()
	Debris:AddItem(beam, 0.15)
end

function Effects.flash(position: Vector3, fromEnemy: boolean)
	local color = if fromEnemy then ENEMY_TRACER else Color3.fromRGB(255, 200, 90)
	local p = neonPart(Vector3.new(0.8, 0.8, 0.8), CFrame.new(position), color, 0)
	p.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 10
	light.Brightness = 3
	light.Parent = p
	TweenService:Create(p, TweenInfo.new(0.06), { Transparency = 1, Size = Vector3.new(1.4, 1.4, 1.4) }):Play()
	Debris:AddItem(p, 0.08)
end

function Effects.impact(position: Vector3, onEnemy: boolean)
	local color = if onEnemy then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(255, 170, 60)
	for _ = 1, 3 do
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5).Unit
		local spark = neonPart(Vector3.new(0.15, 0.15, 0.6), CFrame.lookAt(position, position + dir), color, 0)
		TweenService:Create(spark, TweenInfo.new(0.15), {
			CFrame = spark.CFrame * CFrame.new(0, 0, -1.2),
			Transparency = 1,
		}):Play()
		Debris:AddItem(spark, 0.18)
	end
end

-- Số sát thương bay lên ở chỗ trúng.
function Effects.damageNumber(position: Vector3, amount: number, killed: boolean)
	local anchor = neonPart(Vector3.new(0.1, 0.1, 0.1), CFrame.new(position), Color3.new(1, 1, 1), 1)
	local gui = Instance.new("BillboardGui")
	gui.AutoLocalize = false
	gui.AlwaysOnTop = true
	gui.Size = UDim2.fromOffset(80, 32)
	gui.StudsOffset = Vector3.new(0, 1.5, 0)
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold)
	label.TextScaled = true
	label.TextColor3 = if killed
		then Color3.fromRGB(Config.Colors.signalOrange[1], Config.Colors.signalOrange[2], Config.Colors.signalOrange[3])
		else Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = Text.number(amount)
	label.Parent = gui
	gui.Parent = anchor
	TweenService:Create(gui, TweenInfo.new(0.6), { StudsOffset = Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	Debris:AddItem(anchor, 0.65)
end

-- Đầu nòng súng của một nhân vật (khối "Gun"), hoặc trước ngực nếu không có.
function Effects.muzzleOf(character: Model): Vector3?
	local gun = character:FindFirstChild("Gun")
	if gun and gun:IsA("BasePart") then
		return (gun.CFrame * CFrame.new(0, 0, -gun.Size.Z / 2)).Position
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp.Position + hrp.CFrame.LookVector * 1.5
	end
	return nil
end

return Effects
