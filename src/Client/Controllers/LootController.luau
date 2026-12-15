--!strict
-- Cửa sổ thùng đồ và túi rơi (CP1): bấm từng món để lấy, hoặc Lấy hết.
-- Dịch chữ trên nút giữ E (ProximityPrompt do server tạo) theo ngôn ngữ của người chơi.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local ItemRow = require(script.Parent.Parent.UI.ItemRow)
local Kit = require(script.Parent.Parent.UI.Kit)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Remotes = require(ReplicatedStorage.Shared.Contracts.Remotes)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local LootController = {}

local WINDOW = "loot"
local PROMPT_TAG = "LootPrompt"

local panel: Frame
local titleText: TextLabel
local hintText: TextLabel
local list: Frame
local takeAllButton: TextButton
local closeButton: TextButton

local current: Remotes.ContainerView? = nil

local function localizePrompt(prompt: Instance)
	if not prompt:IsA("ProximityPrompt") then
		return
	end
	local titleKey = prompt:GetAttribute("TitleKey")
	prompt.ActionText = Text.get("loot.open")
	prompt.ObjectText = if typeof(titleKey) == "string" then Text.get(titleKey) else ""
end

local function localizeAllPrompts()
	for _, prompt in CollectionService:GetTagged(PROMPT_TAG) do
		localizePrompt(prompt)
	end
end

local function hide()
	panel.Visible = false
	current = nil
	ClientState.setWindow(WINDOW, false)
end

local function render()
	local view = current
	if not view then
		return
	end
	titleText.Text = Text.get(view.titleKey)
	hintText.Text = Text.get("loot.take_hint")
	takeAllButton.Text = Text.get("loot.take_all")
	closeButton.Text = Text.get("loot.close")
	takeAllButton.Visible = #view.items > 0

	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if #view.items == 0 then
		local empty = Kit.label(list, "Empty", 15, false, ItemRow.WIDTH)
		empty.TextColor3 = Kit.MUTED
		empty.Text = Text.get("loot.empty")
	end
	for index, itemId in view.items do
		local button = Instance.new("TextButton")
		button.Name = `Item{index}`
		button.LayoutOrder = index
		button.AutoButtonColor = true
		button.BackgroundColor3 = Kit.PANEL_LIGHT
		button.BackgroundTransparency = 0.3
		button.BorderSizePixel = 0
		button.Text = ""
		button.AutomaticSize = Enum.AutomaticSize.XY
		button.Size = UDim2.fromOffset(0, 0)
		Kit.corner(button, 6)
		Kit.padding(button, 6)
		button.Parent = list
		ItemRow.create(button, itemId, 1)
		local containerId = view.containerId
		button.Activated:Connect(function()
			Net.event("TakeItem"):FireServer(containerId, index)
		end)
	end
end

local function onView(view: Remotes.ContainerView)
	if view.closed then
		if current and current.containerId == view.containerId then
			hide()
		end
		return
	end
	current = view
	panel.Visible = true
	ClientState.setWindow(WINDOW, true)
	render()
end

function LootController:Start()
	local gui = Kit.screen("Loot", 25)
	panel = Kit.panel(gui, "Panel", 0.1)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.55)
	panel.Visible = false
	Kit.padding(panel, 14)
	Kit.list(panel, 8)

	titleText = Kit.label(panel, "Heading", 22, true)
	titleText.LayoutOrder = 1
	hintText = Kit.label(panel, "Hint", 13, false)
	hintText.LayoutOrder = 2
	hintText.TextColor3 = Kit.MUTED

	list = Instance.new("Frame")
	list.Name = "Items"
	list.LayoutOrder = 3
	list.BackgroundTransparency = 1
	list.AutomaticSize = Enum.AutomaticSize.XY
	list.Size = UDim2.fromOffset(0, 0)
	Kit.list(list, 6)
	list.Parent = panel

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 4
	buttons.BackgroundTransparency = 1
	buttons.AutomaticSize = Enum.AutomaticSize.XY
	buttons.Size = UDim2.fromOffset(0, 0)
	Kit.list(buttons, 8, true)
	buttons.Parent = panel
	takeAllButton = Kit.button(buttons, "TakeAll", 16, Kit.ORANGE)
	takeAllButton.LayoutOrder = 1
	closeButton = Kit.button(buttons, "Close", 16, Kit.PANEL_LIGHT)
	closeButton.LayoutOrder = 2

	takeAllButton.Activated:Connect(function()
		if current then
			Net.event("TakeAll"):FireServer(current.containerId)
		end
	end)
	closeButton.Activated:Connect(function()
		if current then
			Net.event("CloseContainer"):FireServer(current.containerId)
		end
		hide()
	end)

	Net.event("ContainerView").OnClientEvent:Connect(onView)
	ClientState.on("snapshot", function()
		if current and not ClientState.isActive() then
			hide()
		end
	end)

	CollectionService:GetInstanceAddedSignal(PROMPT_TAG):Connect(localizePrompt)
	localizeAllPrompts()
	Text.onLanguageChanged(function()
		localizeAllPrompts()
		render()
	end)
end

return LootController
