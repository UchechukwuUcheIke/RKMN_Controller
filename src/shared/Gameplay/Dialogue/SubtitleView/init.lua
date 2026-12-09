--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueLine = require(DialogueFolder.Data.DialogueLine)
local SubtitleSize = require(DialogueFolder.Data.SubtitleSize)
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local SubtitlePreferences = require(DialogueFolder.SubtitlePreferences)
local SubtitleLabel = require(DialogueFolder.SubtitleLabel)
local SubtitlePanel = require(DialogueFolder.SubtitlePanel)
local UITheme = require(ReplicatedStorage.Gameplay.Input.ControlCustomization.UIComponents.UITheme)

local DISPLAY_ORDER = 5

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
type SubtitlePanel = SubtitlePanel.SubtitlePanel
type SubtitleLabel = SubtitleLabel.SubtitleLabel
type Connection = { Disconnect: (self: any) -> () }

type SubtitleViewData = {
	_screenGui: ScreenGui,
	_panel: SubtitlePanel,
	_speakerLabel: SubtitleLabel,
	_textLabel: SubtitleLabel,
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

local function createSpeakerLabel(panel: SubtitlePanel): SubtitleLabel
	local label = SubtitleLabel.new("Speaker", 1, UITheme.Fonts.Title, UITheme.Colors.FocusRing)
	label:MountTo(panel:GetContentParent())
	return label
end

local function createTextLabel(panel: SubtitlePanel): SubtitleLabel
	local label = SubtitleLabel.new("Text", 2, UITheme.Fonts.Body, UITheme.Colors.Text)
	label:MountTo(panel:GetContentParent())
	return label
end

function SubtitleView.new(
	parent: Instance,
	dialoguePlayer: DialoguePlayer,
	preferences: SubtitlePreferences
): SubtitleView
	local screenGui = createScreenGui(parent)
	local panel = SubtitlePanel.new()
	panel:MountTo(screenGui)

	local data: SubtitleViewData = {
		_screenGui = screenGui,
		_panel = panel,
		_speakerLabel = createSpeakerLabel(panel),
		_textLabel = createTextLabel(panel),
		_preferences = preferences,
		_connections = {},
		_hasLine = false,
		_isMenuOpen = false,
	}

	local self = setmetatable(data, SubtitleView)
	self:_bindConnections(dialoguePlayer)
	self:_applyPreferences()

	return self
end

function SubtitleView._bindConnections(self: SubtitleView, dialoguePlayer: DialoguePlayer): ()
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
	local isShown = self._hasLine and self._preferences:IsEnabled() and not self._isMenuOpen
	self._panel:SetVisible(isShown)
end

function SubtitleView._applyPreferences(self: SubtitleView): ()
	local textSize = TEXT_SIZES[self._preferences:GetSize()]
	self._speakerLabel:SetTextSize(textSize)
	self._textLabel:SetTextSize(textSize)
	self:_updateVisibility()
end

function SubtitleView._showLine(self: SubtitleView, line: DialogueLine): ()
	self._speakerLabel:SetText(line.Speaker)
	self._textLabel:SetText(line.Text)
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

function SubtitleView._unbindConnections(self: SubtitleView): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end
end

function SubtitleView.Destroy(self: SubtitleView): ()
	self:_unbindConnections()
	table.clear(self._connections)
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return SubtitleView
