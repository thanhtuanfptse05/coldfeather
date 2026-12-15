--!strict
-- HUD của bản chơi thử CP1: máu, đạn, đồng hồ trận, tâm ngắm, dấu trúng đích, thông báo ngắn,
-- bảng phím, dấu chỉ điểm thoát gần nhất, thanh tiến độ thoát.
-- Mọi chữ qua Text.get; khung tự co giãn theo độ dài chữ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Kit = require(script.Parent.Parent.UI.Kit)
local Layout = require(ReplicatedStorage.Shared.Prototype.Layout)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidClock = require(ReplicatedStorage.Shared.Prototype.RaidClock)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local HudController = {}

local player = Players.LocalPlayer

type Hud = {
	gui: ScreenGui,
	healthText: TextLabel,
	healthFill: Frame,
	ammoText: TextLabel,
	timerText: TextLabel,
	timerPanel: Frame,
	statusText: TextLabel,
	extractPanel: Frame,
	extractText: TextLabel,
	extractFill: Frame,
	crosshair: Frame,
	hitmarker: Frame,
	toastList: Frame,
	marker: Frame,
	markerText: TextLabel,
	controls: { [string]: TextLabel },
}

local hud: Hud

local CONTROL_KEYS = {
	"controls.move",
	"controls.sprint",
	"controls.shoot",
	"controls.reload",
	"controls.interact",
	"controls.heal",
	"controls.bag",
	"controls.zoom",
}

local function bar(parent: Instance, width: number, height: number, color: Color3): (Frame, Frame)
	local back = Instance.new("Frame")
	back.Name = "Bar"
	back.Size = UDim2.fromOffset(width, height)
	back.BackgroundColor3 = Kit.PANEL_LIGHT
	back.BorderSizePixel = 0
	Kit.corner(back, 3)
	back.Parent = parent
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	Kit.corner(fill, 3)
	fill.Parent = back
	return back, fill
end

local function build(): Hud
	local gui = Kit.screen("Hud", 10)

	-- Máu, góc dưới trái
	local healthPanel = Kit.panel(gui, "Health")
	healthPanel.AnchorPoint = Vector2.new(0, 1)
	healthPanel.Position = UDim2.new(0, 16, 1, -16)
	Kit.padding(healthPanel, 10)
	Kit.list(healthPanel, 6)
	local healthText = Kit.label(healthPanel, "Value", 20, true)
	healthText.LayoutOrder = 1
	local _, healthFill = bar(healthPanel, 200, 10, Kit.RED)
	local statusText = Kit.label(healthPanel, "Status", 14, false)
	statusText.LayoutOrder = 3
	statusText.TextColor3 = Kit.GREEN
	statusText.Visible = false

	-- Đạn, góc dưới phải (trên nhãn phiên bản)
	local ammoPanel = Kit.panel(gui, "Ammo")
	ammoPanel.AnchorPoint = Vector2.new(1, 1)
	ammoPanel.Position = UDim2.new(1, -16, 1, -30)
	Kit.padding(ammoPanel, 10)
	local ammoText = Kit.label(ammoPanel, "Value", 26, true)

	-- Đồng hồ, giữa trên
	local timerPanel = Kit.panel(gui, "Timer")
	timerPanel.AnchorPoint = Vector2.new(0.5, 0)
	timerPanel.Position = UDim2.new(0.5, 0, 0, 12)
	Kit.padding(timerPanel, 8)
	local timerText = Kit.label(timerPanel, "Value", 28, true)

	-- Bảng phím, góc trái trên
	local controlsPanel = Kit.panel(gui, "Controls", 0.45)
	controlsPanel.Position = UDim2.fromOffset(16, 16)
	Kit.padding(controlsPanel, 8)
	Kit.list(controlsPanel, 2)
	local controls: { [string]: TextLabel } = {}
	for i, key in CONTROL_KEYS do
		local l = Kit.label(controlsPanel, key, 13, false)
		l.LayoutOrder = i
		l.TextColor3 = Kit.MUTED
		controls[key] = l
	end

	-- Tiến độ thoát, giữa dưới
	local extractPanel = Kit.panel(gui, "Extract")
	extractPanel.AnchorPoint = Vector2.new(0.5, 1)
	extractPanel.Position = UDim2.new(0.5, 0, 1, -120)
	Kit.padding(extractPanel, 10)
	Kit.list(extractPanel, 6, false, Enum.HorizontalAlignment.Center)
	local extractText = Kit.label(extractPanel, "Label", 18, true)
	extractText.LayoutOrder = 1
	local _, extractFill = bar(extractPanel, 260, 10, Kit.ORANGE)
	extractPanel.Visible = false

	-- Thông báo ngắn, giữa, xếp chồng
	local toastList = Instance.new("Frame")
	toastList.Name = "Toasts"
	toastList.BackgroundTransparency = 1
	-- Dưới đồng hồ, để không đè lên cửa sổ thùng ở giữa màn hình.
	toastList.AnchorPoint = Vector2.new(0.5, 0)
	toastList.Position = UDim2.new(0.5, 0, 0, 76)
	toastList.Size = UDim2.fromOffset(0, 0)
	toastList.AutomaticSize = Enum.AutomaticSize.XY
	Kit.list(toastList, 4, false, Enum.HorizontalAlignment.Center).VerticalAlignment = Enum.VerticalAlignment.Top
	toastList.Parent = gui

	-- Tâm ngắm: vòng nhỏ + 4 vạch, đi theo chuột
	local crosshair = Instance.new("Frame")
	crosshair.Name = "Crosshair"
	crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
	crosshair.Size = UDim2.fromOffset(26, 26)
	crosshair.BackgroundTransparency = 1
	crosshair.ZIndex = 20
	crosshair.Parent = gui
	local ring = Instance.new("UIStroke")
	ring.Thickness = 2
	ring.Color = Kit.WHITE
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromOffset(12, 12)
	circle.BackgroundTransparency = 1
	Kit.corner(circle, 6)
	ring.Parent = circle
	circle.Parent = crosshair

	local hitmarker = Instance.new("Frame")
	hitmarker.Name = "Hitmarker"
	hitmarker.AnchorPoint = Vector2.new(0.5, 0.5)
	hitmarker.Position = UDim2.fromScale(0.5, 0.5)
	hitmarker.Size = UDim2.fromOffset(26, 26)
	hitmarker.BackgroundTransparency = 1
	hitmarker.Visible = false
	hitmarker.Parent = crosshair
	for _, angle in { 45, 135, 225, 315 } do
		local mark = Instance.new("Frame")
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		local r = math.rad(angle)
		mark.Position = UDim2.new(0.5, math.cos(r) * 11, 0.5, math.sin(r) * 11)
		mark.Size = UDim2.fromOffset(8, 3)
		mark.Rotation = angle
		mark.BackgroundColor3 = Kit.WHITE
		mark.BorderSizePixel = 0
		mark.Parent = hitmarker
	end

	-- Dấu chỉ điểm thoát
	local marker = Instance.new("Frame")
	marker.Name = "ExtractMarker"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.BackgroundTransparency = 1
	marker.Size = UDim2.fromOffset(0, 0)
	marker.AutomaticSize = Enum.AutomaticSize.XY
	marker.Parent = gui
	Kit.list(marker, 2, false, Enum.HorizontalAlignment.Center)
	local diamond = Instance.new("Frame")
	diamond.Name = "Diamond"
	diamond.Size = UDim2.fromOffset(14, 14)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = Kit.ORANGE
	diamond.BorderSizePixel = 0
	diamond.LayoutOrder = 1
	diamond.Parent = marker
	local markerPanel = Kit.panel(marker, "Label", 0.35)
	markerPanel.LayoutOrder = 2
	Kit.padding(markerPanel, 4)
	local markerText = Kit.label(markerPanel, "Text", 13, true)
	markerText.TextColor3 = Kit.ORANGE

	return {
		gui = gui,
		healthText = healthText,
		healthFill = healthFill,
		ammoText = ammoText,
		timerText = timerText,
		timerPanel = timerPanel,
		statusText = statusText,
		extractPanel = extractPanel,
		extractText = extractText,
		extractFill = extractFill,
		crosshair = crosshair,
		hitmarker = hitmarker,
		toastList = toastList,
		marker = marker,
		markerText = markerText,
		controls = controls,
	}
end

local function renderStatic()
	for key, label in hud.controls do
		label.Text = Text.get(key)
	end
end

local function renderHealth()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local current = if humanoid then math.max(0, math.ceil(humanoid.Health)) else 0
	local max = if humanoid then humanoid.MaxHealth else Config.MaxHealth
	hud.healthText.Text = Text.get("hud.health", { current = Text.number(current), max = Text.number(max) })
	hud.healthFill.Size = UDim2.fromScale(if max > 0 then math.clamp(current / max, 0, 1) else 0, 1)
end

local function renderSnapshot()
	local snapshot = ClientState.snapshot
	if not snapshot then
		return
	end
	local now = workspace:GetServerTimeNow()
	local reloading = snapshot.reloadEndsAt ~= 0 and now < snapshot.reloadEndsAt
	if reloading then
		hud.ammoText.Text = Text.get("hud.reloading")
		hud.ammoText.TextColor3 = Kit.ORANGE
	else
		hud.ammoText.Text =
			Text.get("hud.ammo", { mag = Text.number(snapshot.mag), reserve = Text.number(snapshot.reserve) })
		hud.ammoText.TextColor3 = if snapshot.mag == 0 then Kit.RED else Kit.WHITE
	end
	local healing = snapshot.healEndsAt ~= 0 and now < snapshot.healEndsAt
	hud.statusText.Visible = healing
	if healing then
		hud.statusText.Text = Text.get("hud.healing")
	end
end

local function nearestExtract(from: Vector3): (Vector3, number)
	local best, bestDistance = Vector3.zero, math.huge
	for _, e in Layout.Extracts do
		local p = Vector3.new(e.x, e.y, e.z)
		local d = (Vector3.new(from.X, 0, from.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude
		if d < bestDistance then
			best, bestDistance = p, d
		end
	end
	return best, bestDistance
end

local function renderFrame()
	local snapshot = ClientState.snapshot
	local active = ClientState.isActive()
	local now = workspace:GetServerTimeNow()

	-- Đồng hồ (ẩn khi trận đã kết thúc, sau màn kết quả)
	hud.timerPanel.Visible = active
	if snapshot then
		local remaining = if active then RaidClock.remaining(snapshot.raidEndsAt, now) else 0
		local minutes, seconds = RaidClock.split(remaining)
		hud.timerText.Text = Text.get("hud.timer", { minutes = minutes, seconds = seconds })
		hud.timerText.TextColor3 = if remaining < 60 then Kit.RED else Kit.WHITE
	end

	-- Nạp xong / băng xong thì tự đổi chữ, không chờ snapshot.
	renderSnapshot()

	-- Tâm ngắm theo chuột; khi có cửa sổ mở thì hiện chuột thường.
	local showCrosshair = active and not ClientState.anyWindowOpen()
	UserInputService.MouseIconEnabled = not showCrosshair
	hud.crosshair.Visible = showCrosshair
	if showCrosshair then
		local mouse = UserInputService:GetMouseLocation()
		hud.crosshair.Position = UDim2.fromOffset(mouse.X, mouse.Y)
	end

	-- Tiến độ thoát
	local progress = if snapshot and active then snapshot.extractProgress else 0
	hud.extractPanel.Visible = progress > 0
	if progress > 0 then
		local left = math.max(0, (1 - progress) * Config.ExtractSeconds)
		hud.extractText.Text = Text.get("hud.extracting", { seconds = Text.number(math.floor(left * 10 + 0.5) / 10) })
		hud.extractFill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
	end

	-- Dấu chỉ điểm thoát: trên điểm thoát nếu thấy trên màn hình, không thì bám rìa màn hình.
	local camera = workspace.CurrentCamera
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	hud.marker.Visible = active and camera ~= nil and hrp ~= nil
	if active and camera and hrp and hrp:IsA("BasePart") then
		local target, distance = nearestExtract(hrp.Position)
		hud.markerText.Text = Text.get("hud.extract_distance", { distance = Text.number(math.floor(distance)) })
		local viewport = camera.ViewportSize
		local screen, onScreen = camera:WorldToViewportPoint(target + Vector3.new(0, 16, 0))
		local x, y = screen.X, screen.Y
		local margin = 60
		if not onScreen or x < margin or y < margin or x > viewport.X - margin or y > viewport.Y - margin then
			local center = viewport / 2
			local dir = Vector2.new(x, y) - center
			if screen.Z < 0 then
				dir = -dir
			end
			if dir.Magnitude < 1 then
				dir = Vector2.new(0, -1)
			end
			local halfW, halfH = center.X - margin, center.Y - margin
			local scale = math.min(halfW / math.max(1e-3, math.abs(dir.X)), halfH / math.max(1e-3, math.abs(dir.Y)))
			local edge = center + dir * scale
			x, y = edge.X, edge.Y
		end
		hud.marker.Position = UDim2.fromOffset(x, y)
	end
end

local function showToast(toast: Remotes.ToastEvent)
	local args: { [string]: any } = {}
	if toast.args then
		for k, v in toast.args do
			args[k] = if typeof(v) == "number" then Text.number(v) else v
		end
	end
	if toast.keyArgs then
		for k, key in toast.keyArgs do
			args[k] = Text.get(key)
		end
	end
	local panel = Kit.panel(hud.toastList, "Toast", 0.2)
	Kit.padding(panel, 8)
	local label = Kit.label(panel, "Text", 16, true)
	label.Text = Text.get(toast.key, args)
	task.delay(2, function()
		TweenService:Create(panel, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(label, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		task.wait(0.3)
		panel:Destroy()
	end)
	-- Tối đa 4 thông báo cùng lúc.
	local items = {}
	for _, child in hud.toastList:GetChildren() do
		if child:IsA("Frame") then
			table.insert(items, child)
		end
	end
	if #items > 4 then
		items[1]:Destroy()
	end
end

local hitToken = 0
local function flashHitmarker(killed: boolean)
	hitToken += 1
	local token = hitToken
	hud.hitmarker.Visible = true
	for _, mark in hud.hitmarker:GetChildren() do
		if mark:IsA("Frame") then
			mark.BackgroundColor3 = if killed then Kit.ORANGE else Kit.WHITE
		end
	end
	task.delay(0.15, function()
		if token == hitToken then
			hud.hitmarker.Visible = false
		end
	end)
end

local function watchCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.HealthChanged:Connect(renderHealth)
	end
	renderHealth()
end

function HudController:Start()
	-- Tab dùng cho túi đồ: tắt bảng người chơi mặc định (cũng mở bằng Tab).
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)

	hud = build()
	renderStatic()
	renderHealth()
	Text.onLanguageChanged(function()
		renderStatic()
		renderHealth()
	end)

	ClientState.on("snapshot", renderSnapshot)
	Net.event("Toast").OnClientEvent:Connect(showToast)
	Net.event("HitConfirm").OnClientEvent:Connect(function(confirm: Remotes.HitConfirm)
		flashHitmarker(confirm.killed)
	end)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)
	RunService.RenderStepped:Connect(renderFrame)
end

return HudController
