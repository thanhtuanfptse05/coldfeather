--!strict
-- Điều khiển nhân vật (CP1): WASD đi theo hướng màn hình (điều khiển mặc định của Roblox đã đi theo
-- hướng camera, mà camera hướng cố định nên W luôn là lên trên), giữ Shift chạy nhanh,
-- nhân vật luôn quay mặt về phía con trỏ chuột.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)

local CharacterController = {}

local player = Players.LocalPlayer

-- Điểm dưới con trỏ trên mặt phẳng ngang qua ngực nhân vật.
local function aimOnPlane(height: number): Vector3?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	if math.abs(ray.Direction.Y) < 1e-4 then
		return nil
	end
	local t = (height - ray.Origin.Y) / ray.Direction.Y
	if t <= 0 then
		return nil
	end
	return ray.Origin + ray.Direction * t
end

local function update()
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		ClientState.aimPoint = nil
		return
	end
	if not ClientState.isActive() or hrp.Anchored then
		return
	end

	humanoid.AutoRotate = false
	local sprint = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	humanoid.WalkSpeed = if sprint then Config.SprintSpeed else Config.WalkSpeed

	local aim = aimOnPlane(hrp.Position.Y)
	ClientState.aimPoint = aim
	if aim then
		local from = hrp.Position
		local dir = Vector3.new(aim.X - from.X, 0, aim.Z - from.Z)
		if dir.Magnitude > 0.5 then
			hrp.CFrame = CFrame.lookAt(from, from + dir)
		end
	end
end

function CharacterController:Start()
	RunService:BindToRenderStep("CF_Character", Enum.RenderPriority.Input.Value + 1, update)
end

return CharacterController
