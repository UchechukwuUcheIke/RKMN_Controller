--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local SubtitleSize = require(ReplicatedStorage.Gameplay.Dialogue.Data.SubtitleSize)

local SubtitlePreferences = {}
SubtitlePreferences.__index = SubtitlePreferences

type SubtitleSize = SubtitleSize.SubtitleSize
type Signal = typeof(Signal.new())

type SubtitlePreferencesData = {
	Changed: Signal,
	_isEnabled: boolean,
	_size: SubtitleSize,
}

type SubtitlePreferencesPrototype = typeof(SubtitlePreferences)

export type SubtitlePreferences = typeof(setmetatable(
	{} :: SubtitlePreferencesData,
	{} :: SubtitlePreferencesPrototype
))

function SubtitlePreferences.new(): SubtitlePreferences
	local data: SubtitlePreferencesData = {
		Changed = Signal.new(),
		_isEnabled = true,
		_size = SubtitleSize.Medium,
	}

	return setmetatable(data, SubtitlePreferences)
end

function SubtitlePreferences.IsEnabled(self: SubtitlePreferences): boolean
	return self._isEnabled
end

function SubtitlePreferences.GetSize(self: SubtitlePreferences): SubtitleSize
	return self._size
end

function SubtitlePreferences.SetEnabled(self: SubtitlePreferences, isEnabled: boolean): ()
	self._isEnabled = isEnabled
	self.Changed:Fire()
end

function SubtitlePreferences.SetSize(self: SubtitlePreferences, size: SubtitleSize): ()
	self._size = size
	self.Changed:Fire()
end

return SubtitlePreferences
