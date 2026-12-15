--!strict
-- Màn kết quả cuối trận (CP1): Thoát thành công, Gục, Hết giờ. Nút Chơi lại.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local ItemRow = require(script.Parent.Parent.UI.ItemRow)
local Kit = require(script.Parent.Parent.UI.Kit)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidClock = require(ReplicatedStorage.Shared.Prototype.RaidClock)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local RaidResultController = {}

local WINDOW = "result"

local backdrop: Frame
local titleText: TextLabel
local subtitleText: TextLabel
local listTitle: TextLabel
local list: Frame
local valueText: TextLabel
local timeText: TextLabel
local killsText: TextLabel
local playButton: TextButton

local current: Remotes.RaidResult? = nil

local function render()
	local result = current
	if not result then
		return
	end
	local extracted = result.outcome == "extracted"
	titleText.Text = Text.get(`result.{result.outcome}.title`)
	titleText.TextColor3 = if extracted then Kit.ORANGE else Kit.RED
	subtitleText.Text = Text.get(`result.{result.outcome}.subtitle`)
	listTitle.Text = Text.get(if extracted then "result.items_kept" else "result.items_lost")

	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if #result.items == 0 then
		local none = Kit.label(list, "None", 15, false, ItemRow.WIDTH)
		none.TextColor3 = Kit.MUTED
		none.Text = Text.get("result.no_items")
	end
	for i, itemId in result.items do
		local row = ItemRow.create(list, itemId, i)
		if not extracted then
			for _, d in row:GetDescendants() do
				if d:IsA("TextLabel") then
					d.TextTransparency = 0.45
				end
			end
		end
	end

	valueText.Text = Text.get("inventory.total_value", { value = Text.number(result.value) })
	local minutes, seconds = RaidClock.split(result.seconds)
	timeText.Text = Text.get("result.time", { minutes = minutes, seconds = seconds })
	killsText.Text = Text.get("result.kills", { count = Text.number(result.kills) })
	playButton.Text = Text.get("result.play_again")
end

local function show(result: Remotes.RaidResult)
	current = result
	render()
	backdrop.Visible = true
	ClientState.setWindow(WINDOW, true)
end

local function hide()
	current = nil
	backdrop.Visible = false
	ClientState.setWindow(WINDOW, false)
end

function RaidResultController:Start()
	local gui = Kit.screen("RaidResult", 50)
	backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.45
	backdrop.Visible = false
	backdrop.Parent = gui

	local panel = Kit.panel(backdrop, "Panel", 0.05)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	Kit.padding(panel, 20)
	Kit.list(panel, 10, false, Enum.HorizontalAlignment.Center)

	titleText = Kit.label(panel, "Heading", 36, true)
	titleText.LayoutOrder = 1
	subtitleText = Kit.label(panel, "Subtitle", 16, false, 420)
	subtitleText.LayoutOrder = 2
	subtitleText.TextXAlignment = Enum.TextXAlignment.Center
	subtitleText.TextColor3 = Kit.MUTED

	local stats = Instance.new("Frame")
	stats.Name = "Stats"
	stats.LayoutOrder = 3
	stats.BackgroundTransparency = 1
	stats.AutomaticSize = Enum.AutomaticSize.XY
	stats.Size = UDim2.fromOffset(0, 0)
	Kit.list(stats, 18, true)
	stats.Parent = panel
	timeText = Kit.label(stats, "Time", 15, false)
	timeText.LayoutOrder = 1
	killsText = Kit.label(stats, "Kills", 15, false)
	killsText.LayoutOrder = 2

	listTitle = Kit.label(panel, "ListTitle", 18, true)
	listTitle.LayoutOrder = 4
	-- Danh sách đồ cuộn được: 12 món vẫn không đẩy khung ra ngoài màn hình.
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ItemsScroll"
	scroll.LayoutOrder = 5
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.fromOffset(ItemRow.WIDTH + 24, 0)
	scroll.AutomaticSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = 6
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, 240)
	limit.Parent = scroll
	scroll.Parent = panel
	list = Instance.new("Frame")
	list.Name = "Items"
	list.BackgroundTransparency = 1
	list.AutomaticSize = Enum.AutomaticSize.XY
	list.Size = UDim2.fromOffset(0, 0)
	Kit.list(list, 6)
	list.Parent = scroll

	valueText = Kit.label(panel, "Value", 20, true)
	valueText.LayoutOrder = 6
	valueText.TextColor3 = Kit.ORANGE

	playButton = Kit.button(panel, "PlayAgain", 22, Kit.ORANGE)
	playButton.LayoutOrder = 7
	playButton.Activated:Connect(function()
		Net.event("PlayAgain"):FireServer()
	end)

	Net.event("RaidResult").OnClientEvent:Connect(show)
	ClientState.on("snapshot", function()
		if current and ClientState.isActive() then
			hide()
		end
	end)
	Text.onLanguageChanged(render)
end

return RaidResultController
