--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local SubtitleSize = require(ReplicatedStorage.Gameplay.Dialogue.Data.SubtitleSize)
local UIComponents = ReplicatedStorage.Gameplay.Input.ControlCustomization.UIComponents
local AppBar = require(UIComponents.AppBar)
local Button = require(UIComponents.Button)
local Label = require(UIComponents.Label)
local Panel = require(UIComponents.Panel)
local PanelTone = require(UIComponents.PanelTone)
local Slider = require(UIComponents.Slider)

local SettingsScreen = {}
SettingsScreen.__index = SettingsScreen

type Signal = typeof(Signal.new())
type SubtitleSize = SubtitleSize.SubtitleSize
type AppBar = AppBar.AppBar
type Button = Button.Button
type Label = Label.Label
type Panel = Panel.Panel
type Slider = Slider.Slider
type PanelProps = Panel.PanelProps

type SettingsScreenData = {
	OnSubtitlesToggleRequested: Signal,
	OnSubtitleSizeCycleRequested: Signal,
	OnDialogueVolumeChanged: Signal,
	OnCloseRequested: Signal,
	_screenGui: ScreenGui,
	_panel: Panel,
	_content: Frame,
	_appBar: AppBar,
	_closeButton: Button,
	_subtitlesButton: Button,
	_subtitleSizeButton: Button,
	_volumeLabel: Label,
	_volumeSlider: Slider,
}

type SettingsScreenPrototype = typeof(SettingsScreen)

export type SettingsScreen = typeof(setmetatable(
	{} :: SettingsScreenData,
	{} :: SettingsScreenPrototype
))

const DISPLAY_ORDER = 10
const PANEL_SIZE = UDim2.fromOffset(420, 280)
const PANEL_PADDING = 16
const ELEMENT_SPACING = 8
const ROW_HEIGHT = 36
const VOLUME_STEP = 0.05

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SettingsScreen"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = DISPLAY_ORDER
	screenGui.Parent = parent
	return screenGui
end

local function createPanel(screenGui: ScreenGui): Panel
	local panelProps: PanelProps = {
		Name = "Window",
		Tone = PanelTone.Window,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = PANEL_SIZE,
		Visible = false,
	}
	local panel = Panel.new(panelProps)
	panel:MountTo(screenGui)
	return panel
end

local function createPadding(): UIPadding
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, PANEL_PADDING)
	padding.PaddingRight = UDim.new(0, PANEL_PADDING)
	padding.PaddingTop = UDim.new(0, PANEL_PADDING)
	padding.PaddingBottom = UDim.new(0, PANEL_PADDING)

	return padding
end

local function createListLayout(): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, ELEMENT_SPACING)

	return layout
end

local function createContent(panel: Panel): Frame
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	panel:AddChild(content)

	local padding = createPadding()
	padding.Parent = content

	local layout = createListLayout()
	layout.Parent = content

	return content
end

local function createRowButton(name: string, layoutOrder: number): Button
	return Button.new({
		Name = name,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		LayoutOrder = layoutOrder,
	})
end

function SettingsScreen.new(parent: Instance): SettingsScreen
	local screenGui = createScreenGui(parent)
	local panel = createPanel(screenGui)

	local data: SettingsScreenData = {
		OnSubtitlesToggleRequested = Signal.new(),
		OnSubtitleSizeCycleRequested = Signal.new(),
		OnDialogueVolumeChanged = Signal.new(),
		OnCloseRequested = Signal.new(),
		_screenGui = screenGui,
		_panel = panel,
		_content = createContent(panel),
		_appBar = AppBar.new({ Name = "AppBar", Title = "Settings", LayoutOrder = 0 }),
		_closeButton = Button.new({ Name = "Close", Text = "Close", Size = UDim2.fromOffset(80, 32) }),
		_subtitlesButton = createRowButton("Subtitles", 1),
		_subtitleSizeButton = createRowButton("SubtitleSize", 2),
		_volumeLabel = Label.new({ Name = "VolumeLabel", Text = "Dialogue volume", LayoutOrder = 3 }),
		_volumeSlider = Slider.new({ Name = "VolumeSlider", Min = 0, Max = 1, Step = VOLUME_STEP, LayoutOrder = 4 }),
	}

	local self = setmetatable(data, SettingsScreen)
	self:_mountUIElements()
	self:_forwardButtonInputToSignals()

	return self
end

function SettingsScreen._mountUIElements(self: SettingsScreen): ()
	self._appBar:AddAction(self._closeButton:GetGuiObject())
	self._appBar:GetGuiObject().Parent = self._content
	self._subtitlesButton:GetGuiObject().Parent = self._content
	self._subtitleSizeButton:GetGuiObject().Parent = self._content
	self._volumeLabel:GetGuiObject().Parent = self._content
	self._volumeSlider:GetGuiObject().Parent = self._content
end

function SettingsScreen._forwardButtonInputToSignals(self: SettingsScreen): ()
	self._closeButton.Activated:Connect(function()
		self.OnCloseRequested:Fire()
	end)
	self._subtitlesButton.Activated:Connect(function()
		self.OnSubtitlesToggleRequested:Fire()
	end)
	self._subtitleSizeButton.Activated:Connect(function()
		self.OnSubtitleSizeCycleRequested:Fire()
	end)
	self._volumeSlider.ValueChanged:Connect(function(volume: number)
		self.OnDialogueVolumeChanged:Fire(volume)
	end)
end

function SettingsScreen.SetVisible(self: SettingsScreen, isVisible: boolean): ()
	self._panel:SetVisible(isVisible)
end

function SettingsScreen.SetSubtitlesEnabled(self: SettingsScreen, isEnabled: boolean): ()
	self._subtitlesButton:SetText(if isEnabled then "Subtitles: On" else "Subtitles: Off")
end

function SettingsScreen.SetSubtitleSize(self: SettingsScreen, size: SubtitleSize): ()
	self._subtitleSizeButton:SetText("Subtitle size: " .. size)
end

function SettingsScreen.SetDialogueVolume(self: SettingsScreen, volume: number): ()
	self._volumeSlider:SetValue(volume)
end

function SettingsScreen._disconnectBindings(self: SettingsScreen): ()
	self.OnSubtitlesToggleRequested:DisconnectAll()
	self.OnSubtitleSizeCycleRequested:DisconnectAll()
	self.OnDialogueVolumeChanged:DisconnectAll()
	self.OnCloseRequested:DisconnectAll()
end

function SettingsScreen._destroyComponents(self: SettingsScreen): ()
	self._closeButton:Destroy()
	self._subtitlesButton:Destroy()
	self._subtitleSizeButton:Destroy()
	self._volumeLabel:Destroy()
	self._volumeSlider:Destroy()
	self._appBar:Destroy()
	self._panel:Destroy()
	self._screenGui:Destroy()
end

function SettingsScreen.Destroy(self: SettingsScreen): ()
	self:_disconnectBindings()
	self:_destroyComponents()
	setmetatable(self :: any, nil)
end

return SettingsScreen
