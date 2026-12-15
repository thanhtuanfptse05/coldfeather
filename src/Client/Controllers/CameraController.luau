--!strict
-- Camera nhìn từ trên xuống (CP1): nghiêng 55 độ, hướng cố định (bắc ở phía trên màn hình),
-- đi theo nhân vật mượt, lăn chuột để phóng to thu nhỏ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Prototype.Config)

local CameraController = {}

local distance = Config.CameraDistance
local focus: Vector3? = nil

local function offset(): Vector3
	local pitch = math.rad(Config.CameraPitchDegrees)
	-- Camera ở phía nam (+z) và trên cao, nhìn về bắc (-z).
	return Vector3.new(0, math.sin(pitch) * distance, math.cos(pitch) * distance)
end

local function update(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	local character = Players.LocalPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		local target = hrp.Position
		if focus == nil or (focus - target).Magnitude > 60 then
			focus = target
		else
			-- Đuổi theo mượt, độc lập với số khung hình.
			local alpha = 1 - math.exp(-dt / math.max(0.01, Config.CameraFollowSeconds))
			focus = (focus :: Vector3):Lerp(target, alpha)
		end
	end
	if focus then
		local f = focus :: Vector3
		camera.CFrame = CFrame.lookAt(f + offset(), f)
	end
end

function CameraController:Start()
	RunService:BindToRenderStep("CF_TopDownCamera", Enum.RenderPriority.Camera.Value + 1, update)
	UserInputService.InputChanged:Connect(function(input: InputObject, processed: boolean)
		if processed or input.UserInputType ~= Enum.UserInputType.MouseWheel then
			return
		end
		distance = math.clamp(distance - input.Position.Z * 4, Config.CameraMinDistance, Config.CameraMaxDistance)
	end)
end

return CameraController
