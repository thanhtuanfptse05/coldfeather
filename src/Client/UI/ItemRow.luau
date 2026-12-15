--!strict
-- Một dòng đồ trong UI (CP1): ô màu (chưa có icon thật), tên, giá.
-- Dùng chung cho túi đồ, cửa sổ thùng và màn kết quả.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Prototype.Config)
local Kit = require(script.Parent.Kit)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local ItemRow = {}

ItemRow.WIDTH = 320
local ROW_WIDTH = ItemRow.WIDTH

local function valueOf(itemId: string): number
	local item = Config.Items[itemId]
	return if item then item.value else 0
end

function ItemRow.create(parent: Instance, itemId: string, order: number): Frame
	local item = Config.Items[itemId]
	local row = Instance.new("Frame")
	row.Name = itemId
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(ROW_WIDTH, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	Kit.list(row, 10, true)
	if item then
		Kit.swatch(row, item.color, 28).LayoutOrder = 1
	end
	local texts = Instance.new("Frame")
	texts.BackgroundTransparency = 1
	texts.AutomaticSize = Enum.AutomaticSize.Y
	texts.Size = UDim2.fromOffset(ROW_WIDTH - 40, 0)
	texts.LayoutOrder = 2
	Kit.list(texts, 0)
	texts.Parent = row
	local name = Kit.label(texts, "Name", 16, true, ROW_WIDTH - 40)
	name.LayoutOrder = 1
	name.Text = if item then Text.get(item.nameKey) else itemId
	local value = Kit.label(texts, "Value", 13, false, ROW_WIDTH - 40)
	value.LayoutOrder = 2
	value.TextColor3 = Kit.MUTED
	value.Text = Text.get("item.value", { value = Text.number(valueOf(itemId)) })
	row.Parent = parent
	return row
end

return ItemRow
