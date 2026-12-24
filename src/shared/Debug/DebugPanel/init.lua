--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Panel = require(ReplicatedStorage.Core.UserInterface.Components.Panel)
local Widget = require(script.Parent.Widgets.Widget)

type Panel = Panel.Panel
type Widget = Widget.Widget

export type RenderedWidget = Widget & { Render: (self: any) -> () }

const PANEL_WIDTH = 300
const SCREEN_MARGIN = 10
const PADDING = 8

local DebugPanel = {}
DebugPanel.__index = DebugPanel

type DebugPanelData = {
	_panel: Panel,
	_widgets: { RenderedWidget },
}

export type DebugPanel = typeof(setmetatable(
	{} :: DebugPanelData,
	{} :: typeof(DebugPanel)
))

local function positionInCorner(anchor: Vector2): UDim2
	local inward = Vector2.one - anchor * 2
	return UDim2.new(anchor.X, inward.X * SCREEN_MARGIN, anchor.Y, inward.Y * SCREEN_MARGIN)
end

local function addListLayout(frame: GuiObject): ()
	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = frame
end

local function addPadding(frame: GuiObject): ()
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, PADDING)
	padding.PaddingBottom = UDim.new(0, PADDING)
	padding.PaddingLeft = UDim.new(0, PADDING)
	padding.PaddingRight = UDim.new(0, PADDING)
	padding.Parent = frame
end

local function createPanel(name: string, anchor: Vector2): Panel
	local panel = Panel.new({
		Name = name,
		Size = UDim2.fromOffset(PANEL_WIDTH, 0),
		Position = positionInCorner(anchor),
		AnchorPoint = anchor,
	})
	local frame = panel:GetGuiObject()
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0.5
	addListLayout(frame)
	addPadding(frame)

	return panel
end

function DebugPanel.new(name: string, anchor: Vector2): DebugPanel
	local data: DebugPanelData = {
		_panel = createPanel(name, anchor),
		_widgets = {},
	}

	return setmetatable(data, DebugPanel)
end

function DebugPanel.AddWidget(self: DebugPanel, widget: any): ()
	widget:MountTo(self._panel:GetGuiObject())
	table.insert(self._widgets, widget)
end

function DebugPanel.MountTo(self: DebugPanel, parent: Instance): ()
	self._panel:MountTo(parent)
end

function DebugPanel.Render(self: DebugPanel): ()
	for _, widget in self._widgets do
		widget:Render()
	end
end

function DebugPanel.Destroy(self: DebugPanel): ()
	for _, widget in self._widgets do
		widget:Destroy()
	end
	self._panel:Destroy()
	setmetatable(self :: any, nil)
	table.freeze(self)
end

table.freeze(DebugPanel)

return DebugPanel
