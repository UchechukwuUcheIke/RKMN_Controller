--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local SubtitleSize = require(ReplicatedStorage.Gameplay.Dialogue.Data.SubtitleSize)
local SubtitlePreferences = require(ReplicatedStorage.Gameplay.Dialogue.SubtitlePreferences)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)
local SettingsScreen = require(ReplicatedStorage.Gameplay.Settings.SettingsScreen)

local SettingsPresenter = {}
SettingsPresenter.__index = SettingsPresenter

type Signal = typeof(Signal.new())
type Connection = { Disconnect: (self: any) -> () }
type SubtitleSize = SubtitleSize.SubtitleSize
type SubtitlePreferences = SubtitlePreferences.SubtitlePreferences
type VolumePreferences = VolumePreferences.VolumePreferences
type SettingsScreen = SettingsScreen.SettingsScreen
type PlayerInput = { SuspendGameplayInput: (self: any) -> (), ResumeGameplayInput: (self: any) -> () }

export type SettingsPresenterDependencies = {
	Screen: SettingsScreen,
	SubtitlePreferences: SubtitlePreferences,
	VolumePreferences: VolumePreferences,
	PlayerInput: PlayerInput,
}

type SettingsPresenterData = {
	IsOpenChanged: Signal,
	_screen: SettingsScreen,
	_subtitlePreferences: SubtitlePreferences,
	_volumePreferences: VolumePreferences,
	_playerInput: PlayerInput,
	_connections: { Connection },
	_isOpen: boolean,
	_isOpenAllowed: boolean,
}

type SettingsPresenterPrototype = typeof(SettingsPresenter)

export type SettingsPresenter = typeof(setmetatable(
	{} :: SettingsPresenterData,
	{} :: SettingsPresenterPrototype
))

local NEXT_SUBTITLE_SIZE: { [SubtitleSize]: SubtitleSize } = {
	[SubtitleSize.Small] = SubtitleSize.Medium,
	[SubtitleSize.Medium] = SubtitleSize.Large,
	[SubtitleSize.Large] = SubtitleSize.Small,
}

function SettingsPresenter.new(dependencies: SettingsPresenterDependencies): SettingsPresenter
	local data: SettingsPresenterData = {
		IsOpenChanged = Signal.new(),
		_screen = dependencies.Screen,
		_subtitlePreferences = dependencies.SubtitlePreferences,
		_volumePreferences = dependencies.VolumePreferences,
		_playerInput = dependencies.PlayerInput,
		_connections = {},
		_isOpen = false,
		_isOpenAllowed = true,
	}

	local self = setmetatable(data, SettingsPresenter)
	self:_bindConnections()
	self:_showCurrentSettingsValues()

	return self
end

function SettingsPresenter._bindConnections(self: SettingsPresenter): ()
	local screen = self._screen
	table.insert(self._connections, screen.OnSubtitlesToggleRequested:Connect(function()
		self._subtitlePreferences:SetEnabled(not self._subtitlePreferences:IsEnabled())
	end))
	table.insert(self._connections, screen.OnSubtitleSizeCycleRequested:Connect(function()
		self._subtitlePreferences:SetSize(NEXT_SUBTITLE_SIZE[self._subtitlePreferences:GetSize()])
	end))
	table.insert(self._connections, screen.OnDialogueVolumeChanged:Connect(function(volume: number)
		self._volumePreferences:SetDialogueVolume(volume)
	end))
	table.insert(self._connections, screen.OnCloseRequested:Connect(function()
		self:Close()
	end))
	table.insert(self._connections, self._subtitlePreferences.Changed:Connect(function()
		self:_showCurrentSettingsValues()
	end))
	table.insert(self._connections, self._volumePreferences.Changed:Connect(function()
		self:_showCurrentSettingsValues()
	end))
end

function SettingsPresenter._showCurrentSettingsValues(self: SettingsPresenter): ()
	self._screen:SetSubtitlesEnabled(self._subtitlePreferences:IsEnabled())
	self._screen:SetSubtitleSize(self._subtitlePreferences:GetSize())
	self._screen:SetDialogueVolume(self._volumePreferences:GetDialogueVolume())
end

function SettingsPresenter.IsOpen(self: SettingsPresenter): boolean
	return self._isOpen
end

function SettingsPresenter.SetOpenAllowed(self: SettingsPresenter, isAllowed: boolean): ()
	self._isOpenAllowed = isAllowed
end

function SettingsPresenter.Open(self: SettingsPresenter): ()
	if self._isOpen or not self._isOpenAllowed then
		return
	end

	self._isOpen = true
	self._playerInput:SuspendGameplayInput()
	self._screen:SetVisible(true)
	self.IsOpenChanged:Fire(true)
end

function SettingsPresenter.Close(self: SettingsPresenter): ()
	if not self._isOpen then
		return
	end

	self._isOpen = false
	self._screen:SetVisible(false)
	self._playerInput:ResumeGameplayInput()
	self.IsOpenChanged:Fire(false)
end

function SettingsPresenter._unbindConnections(self: SettingsPresenter): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self.IsOpenChanged:DisconnectAll()
	self._screen:Destroy()
end

function SettingsPresenter.Destroy(self: SettingsPresenter): ()
	self:Close()
	self:_unbindConnections()
	setmetatable(self :: any, nil)
end

return SettingsPresenter
