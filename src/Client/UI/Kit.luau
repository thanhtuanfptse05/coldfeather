--!strict
-- Bộ dựng UI đơn giản cho bản chơi thử CP1 (khung tối bán trong suốt, chữ trắng).
-- Mọi nhãn tự co giãn theo chữ (AutomaticSize) để chữ dịch dài hơn không bị cắt.
-- Chữ luôn gán từ Text.get ở nơi gọi; Kit không chứa chữ hiển thị nào.

local Players = game:GetService("Players")

local Kit = {}

Kit.FONT = Font.fromName("Montserrat")
Kit.FONT_BOLD = Font.fromName("Montserrat", Enum.FontWeight.Bold)
Kit.PANEL = Color3.fromRGB(20, 29, 41) -- night shadow
Kit.PANEL_LIGHT = Color3.fromRGB(46, 64, 87) -- night light
Kit.WHITE = Color3.fromRGB(255, 255, 255)
Kit.MUTED = Color3.fromRGB(183, 196, 208)
Kit.ORANGE = Color3.fromRGB(242, 138, 30)
Kit.RED = Color3.fromRGB(214, 64, 47)
Kit.GREEN = Color3.fromRGB(120, 200, 120)

function Kit.screen(name: string, displayOrder: number): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = displayOrder
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Chữ đã dịch qua Text.get; tắt dịch tự động của Roblox để không dịch hai lần.
	gui.AutoLocalize = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

function Kit.corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function Kit.padding(parent: Instance, px: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, px)
	p.PaddingBottom = UDim.new(0, px)
	p.PaddingLeft = UDim.new(0, px)
	p.PaddingRight = UDim.new(0, px)
	p.Parent = parent
end

function Kit.list(parent: Instance, spacing: number, horizontal: boolean?, align: Enum.HorizontalAlignment?)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, spacing)
	l.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	l.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.Parent = parent
	return l
end

-- Khung tối tự co giãn theo nội dung.
function Kit.panel(parent: Instance, name: string, transparency: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = Kit.PANEL
	f.BackgroundTransparency = transparency or 0.25
	f.BorderSizePixel = 0
	f.AutomaticSize = Enum.AutomaticSize.XY
	f.Size = UDim2.fromOffset(0, 0)
	Kit.corner(f, 8)
	f.Parent = parent
	return f
end

-- Nhãn chữ tự rộng theo chữ. maxWidth > 0 thì xuống dòng khi quá rộng.
function Kit.label(parent: Instance, name: string, size: number, bold: boolean?, maxWidth: number?): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.FontFace = if bold then Kit.FONT_BOLD else Kit.FONT
	l.TextSize = size
	l.TextColor3 = Kit.WHITE
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.RichText = false
	if maxWidth and maxWidth > 0 then
		l.TextWrapped = true
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.Size = UDim2.fromOffset(maxWidth, 0)
	else
		l.AutomaticSize = Enum.AutomaticSize.XY
		l.Size = UDim2.fromOffset(0, 0)
	end
	l.Parent = parent
	return l
end

function Kit.button(parent: Instance, name: string, size: number, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = true
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.FontFace = Kit.FONT_BOLD
	b.TextSize = size
	b.TextColor3 = Kit.WHITE
	b.AutomaticSize = Enum.AutomaticSize.XY
	b.Size = UDim2.fromOffset(0, 0)
	Kit.corner(b, 6)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 8)
	p.PaddingBottom = UDim.new(0, 8)
	p.PaddingLeft = UDim.new(0, 16)
	p.PaddingRight = UDim.new(0, 16)
	p.Parent = b
	b.Parent = parent
	return b
end

-- Ô màu nhỏ đại diện cho món đồ (chưa có icon thật, X1.2 của Codex).
function Kit.swatch(parent: Instance, rgb: { number }, px: number): Frame
	local f = Instance.new("Frame")
	f.Name = "Swatch"
	f.BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
	f.BorderSizePixel = 0
	f.Size = UDim2.fromOffset(px, px)
	Kit.corner(f, 4)
	f.Parent = parent
	return f
end

return Kit
