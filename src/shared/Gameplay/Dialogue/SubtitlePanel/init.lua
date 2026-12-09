--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UITheme = require(ReplicatedStorage.Gameplay.Input.ControlCustomization.UIComponents.UITheme)

local TOP_MARGIN = 12
local WIDTH_SCALE = 0.6
local MAX_WIDTH = 700
local PADDING = UDim.new(0, 10)
local BACKGROUND_TRANSPARENCY = 0.35

local SubtitlePanel = {}
SubtitlePanel.__index = SubtitlePanel

type SubtitlePanelData = {
	_frame: Frame,
}

type SubtitlePanelPrototype = typeof(SubtitlePanel)

export type SubtitlePanel = typeof(setmetatable(
	{} :: SubtitlePanelData,
	{} :: SubtitlePanelPrototype
))

local function addDecorations(frame: Frame): ()
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = PADDING
	padding.PaddingBottom = PADDING
	padding.PaddingLeft = PADDING
	padding.PaddingRight = PADDING
	padding.Parent = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UITheme.WindowCornerRadius
	corner.Parent = frame

	local widthLimit = Instance.new("UISizeConstraint")
	widthLimit.MaxSize = Vector2.new(MAX_WIDTH, math.huge)
	widthLimit.Parent = frame
end

local function createFrame(): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, TOP_MARGIN)
	frame.Size = UDim2.fromScale(WIDTH_SCALE, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = UITheme.Colors.Window
	frame.BackgroundTransparency = BACKGROUND_TRANSPARENCY
	frame.BorderSizePixel = 0
	frame.Visible = false
	addDecorations(frame)
	return frame
end

function SubtitlePanel.new(): SubtitlePanel
	local data: SubtitlePanelData = {
		_frame = createFrame(),
	}

	return setmetatable(data, SubtitlePanel)
end

function SubtitlePanel.GetContentParent(self: SubtitlePanel): Frame
	return self._frame
end

function SubtitlePanel.MountTo(self: SubtitlePanel, parent: Instance): ()
	self._frame.Parent = parent
end

function SubtitlePanel.SetVisible(self: SubtitlePanel, isVisible: boolean): ()
	self._frame.Visible = isVisible
end

function SubtitlePanel.Destroy(self: SubtitlePanel): ()
	self._frame:Destroy()
	setmetatable(self :: any, nil)
end

return SubtitlePanel
