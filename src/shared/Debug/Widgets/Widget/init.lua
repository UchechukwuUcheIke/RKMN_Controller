--!strict
local Widget = {}
Widget.__index = Widget

local WidgetsFolder = script.Parent
local DataRow = require(WidgetsFolder.DataRow)

type DataRow = DataRow.DataRow

const HEADING_HEIGHT = 22
const HEADING_TEXT_COLOR = Color3.fromRGB(255, 200, 80)

export type WidgetData = {
	IsMounted: boolean,
	_canvas: Frame,
}

export type Widget = typeof(setmetatable(
	{} :: WidgetData,
	{} :: typeof(Widget)
))

local function addVerticalLayout(canvas: Frame): ()
	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
	listLayout.Parent = canvas
end

local function addHeading(canvas: Frame, title: string): ()
	local heading = Instance.new("TextLabel")
	heading.Name = "Heading"
	heading.Size = UDim2.new(1, 0, 0, HEADING_HEIGHT)
	heading.LayoutOrder = -1
	heading.BackgroundTransparency = 1
	heading.Font = Enum.Font.RobotoMono
	heading.TextSize = 14
	heading.TextColor3 = HEADING_TEXT_COLOR
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.Text = title
	heading.Parent = canvas
end

local function createCanvas(name: string): Frame
	local canvas = Instance.new("Frame")
	canvas.Name = name
	canvas.Size = UDim2.fromScale(1, 0)
	canvas.AutomaticSize = Enum.AutomaticSize.Y
	canvas.BackgroundTransparency = 1
	addVerticalLayout(canvas)

	return canvas
end

function Widget.new(name: string, title: string): Widget
	local data: WidgetData = {
		IsMounted = false,
		_canvas = createCanvas(name),
	}
	addHeading(data._canvas, title)

	return setmetatable(data, Widget)
end

function Widget.AddRow(self: Widget, label: string, initialValue: string): DataRow
	local row = DataRow.new(label, initialValue)
	row:MountTo(self._canvas)
	return row
end

function Widget.MountTo(self: Widget, parent: Instance): ()
	self._canvas.Parent = parent
	self.IsMounted = true
end

function Widget.Dismount(self: Widget): ()
	self._canvas.Parent = nil
	self.IsMounted = false
end

function Widget.Destroy(self: Widget): ()
	self._canvas:Destroy()
	setmetatable(self :: any, nil)
	table.freeze(self)
end

table.freeze(Widget)

return Widget
