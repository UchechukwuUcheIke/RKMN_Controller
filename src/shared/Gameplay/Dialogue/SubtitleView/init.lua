--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueLine = require(DialogueFolder.Data.DialogueLine)
local SubtitleSize = require(DialogueFolder.Data.SubtitleSize)
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local SubtitlePreferences = require(DialogueFolder.SubtitlePreferences)
local UITheme = require(ReplicatedStorage.Gameplay.Input.ControlCustomization.UIComponents.UITheme)

local DISPLAY_ORDER = 5
local TOP_MARGIN = 12
local WIDTH_SCALE = 0.6
local MAX_WIDTH = 700
local PADDING = UDim.new(0, 10)
local BACKGROUND_TRANSPARENCY = 0.35

local TEXT_SIZES: { [SubtitleSize.SubtitleSize]: number } = {
	[SubtitleSize.Small] = 16,
	[SubtitleSize.Medium] = 20,
	[SubtitleSize.Large] = 28,
}

local SubtitleView = {}
SubtitleView.__index = SubtitleView

type DialogueLine = DialogueLine.DialogueLine
type DialoguePlayer = DialoguePlayer.DialoguePlayer
type SubtitlePreferences = SubtitlePreferences.SubtitlePreferences
type Connection = { Disconnect: (self: any) -> () }

type SubtitleViewData = {
	_screenGui: ScreenGui,
	_panel: Frame,
	_speakerLabel: TextLabel,
	_textLabel: TextLabel,
	_preferences: SubtitlePreferences,
	_connections: { Connection },
	_hasLine: boolean,
	_isMenuOpen: boolean,
}

type SubtitleViewPrototype = typeof(SubtitleView)

export type SubtitleView = typeof(setmetatable(
	{} :: SubtitleViewData,
	{} :: SubtitleViewPrototype
))

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "Subtitles"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = DISPLAY_ORDER
	screenGui.Parent = parent
	return screenGui
end

local function addPanelDecorations(panel: Frame): ()
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = panel

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = PADDING
	padding.PaddingBottom = PADDING
	padding.PaddingLeft = PADDING
	padding.PaddingRight = PADDING
	padding.Parent = panel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UITheme.WindowCornerRadius
	corner.Parent = panel

	local widthLimit = Instance.new("UISizeConstraint")
	widthLimit.MaxSize = Vector2.new(MAX_WIDTH, math.huge)
	widthLimit.Parent = panel
end

local function createPanel(screenGui: ScreenGui): Frame
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, TOP_MARGIN)
	panel.Size = UDim2.fromScale(WIDTH_SCALE, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = UITheme.Colors.Window
	panel.BackgroundTransparency = BACKGROUND_TRANSPARENCY
	panel.BorderSizePixel = 0
	panel.Visible = false
	addPanelDecorations(panel)
	panel.Parent = screenGui
	return panel
end

local function createLabel(panel: Frame, name: string, layoutOrder: number, font: Enum.Font): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.LayoutOrder = layoutOrder
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = font
	label.TextColor3 = UITheme.Colors.Text
	label.TextWrapped = true
	label.Parent = panel
	return label
end

function SubtitleView.new(
	parent: Instance,
	dialoguePlayer: DialoguePlayer,
	preferences: SubtitlePreferences
): SubtitleView
	local screenGui = createScreenGui(parent)
	local panel = createPanel(screenGui)
	local speakerLabel = createLabel(panel, "Speaker", 1, UITheme.Fonts.Title)
	speakerLabel.TextColor3 = UITheme.Colors.FocusRing

	local data: SubtitleViewData = {
		_screenGui = screenGui,
		_panel = panel,
		_speakerLabel = speakerLabel,
		_textLabel = createLabel(panel, "Text", 2, UITheme.Fonts.Body),
		_preferences = preferences,
		_connections = {},
		_hasLine = false,
		_isMenuOpen = false,
	}

	local self = setmetatable(data, SubtitleView)
	self:_listenTo(dialoguePlayer)
	self:_applyPreferences()

	return self
end

function SubtitleView._listenTo(self: SubtitleView, dialoguePlayer: DialoguePlayer): ()
	table.insert(self._connections, dialoguePlayer.LineStarted:Connect(function(line: DialogueLine)
		self:_showLine(line)
	end))
	table.insert(self._connections, dialoguePlayer.LineEnded:Connect(function()
		self:_clearLine()
	end))
	table.insert(self._connections, self._preferences.Changed:Connect(function()
		self:_applyPreferences()
	end))
end

function SubtitleView._updateVisibility(self: SubtitleView): ()
	self._panel.Visible = self._hasLine and self._preferences:IsEnabled() and not self._isMenuOpen
end

function SubtitleView._applyPreferences(self: SubtitleView): ()
	local textSize = TEXT_SIZES[self._preferences:GetSize()]
	self._speakerLabel.TextSize = textSize
	self._textLabel.TextSize = textSize
	self:_updateVisibility()
end

function SubtitleView._showLine(self: SubtitleView, line: DialogueLine): ()
	self._speakerLabel.Text = line.Speaker
	self._textLabel.Text = line.Text
	self._hasLine = true
	self:_updateVisibility()
end

function SubtitleView._clearLine(self: SubtitleView): ()
	self._hasLine = false
	self:_updateVisibility()
end

function SubtitleView.SetMenuOpen(self: SubtitleView, isMenuOpen: boolean): ()
	self._isMenuOpen = isMenuOpen
	self:_updateVisibility()
end

function SubtitleView.Destroy(self: SubtitleView): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return SubtitleView
