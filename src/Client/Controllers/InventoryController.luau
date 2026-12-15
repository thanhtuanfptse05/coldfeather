--!strict
-- Túi đồ tạm dạng danh sách (CP1): bấm Tab mở/đóng. Túi lưới ô kéo thả là C1.6.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Backpack = require(ReplicatedStorage.Shared.Prototype.Backpack)
local ClientState = require(script.Parent.Parent.Prototype.ClientState)
local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local ItemRow = require(script.Parent.Parent.UI.ItemRow)
local Kit = require(script.Parent.Parent.UI.Kit)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local InventoryController = {}

local WINDOW = "inventory"

local panel: Frame
local titleText: TextLabel
local slotsText: TextLabel
local list: Frame
local totalText: TextLabel
local hintText: TextLabel

local function valueOf(itemId: string): number
	local item = Config.Items[itemId]
	return if item then item.value else 0
end

local function render()
	local snapshot = ClientState.snapshot
	titleText.Text = Text.get("inventory.title")
	hintText.Text = Text.get("inventory.close_hint")
	for _, child in list:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local items: { string } = if snapshot then snapshot.backpack else {}
	local capacity = if snapshot then snapshot.capacity else Config.BackpackCapacity
	slotsText.Text = Text.get("inventory.slots", { used = Text.number(#items), capacity = Text.number(capacity) })
	if #items == 0 then
		local empty = Kit.label(list, "Empty", 15, false, ItemRow.WIDTH)
		empty.TextColor3 = Kit.MUTED
		empty.Text = Text.get("inventory.empty")
	end
	for i, itemId in items do
		ItemRow.create(list, itemId, i)
	end
	totalText.Text = Text.get("inventory.total_value", { value = Text.number(Backpack.totalValue(items, valueOf)) })
end

local function setOpen(open: boolean)
	panel.Visible = open
	ClientState.setWindow(WINDOW, open)
	if open then
		render()
	end
end

function InventoryController:Start()
	local gui = Kit.screen("Inventory", 20)
	panel = Kit.panel(gui, "Panel", 0.1)
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -24, 0.5, 0)
	panel.Visible = false
	Kit.padding(panel, 14)
	Kit.list(panel, 8)

	titleText = Kit.label(panel, "Heading", 22, true)
	titleText.LayoutOrder = 1
	slotsText = Kit.label(panel, "Slots", 14, false)
	slotsText.LayoutOrder = 2
	slotsText.TextColor3 = Kit.MUTED

	list = Instance.new("Frame")
	list.Name = "Items"
	list.LayoutOrder = 3
	list.BackgroundTransparency = 1
	list.AutomaticSize = Enum.AutomaticSize.XY
	list.Size = UDim2.fromOffset(0, 0)
	Kit.list(list, 6)
	list.Parent = panel

	totalText = Kit.label(panel, "Total", 16, true)
	totalText.LayoutOrder = 4
	totalText.TextColor3 = Kit.ORANGE
	hintText = Kit.label(panel, "Hint", 12, false)
	hintText.LayoutOrder = 5
	hintText.TextColor3 = Kit.MUTED

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or input.KeyCode ~= Enum.KeyCode.Tab then
			return
		end
		setOpen(not panel.Visible and ClientState.isActive())
	end)
	ClientState.on("snapshot", function()
		if not ClientState.isActive() and panel.Visible then
			setOpen(false)
		elseif panel.Visible then
			render()
		end
	end)
	Text.onLanguageChanged(function()
		if panel.Visible then
			render()
		end
	end)
end

return InventoryController
