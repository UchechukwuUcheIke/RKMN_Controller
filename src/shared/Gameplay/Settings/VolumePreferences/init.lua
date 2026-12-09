--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)

local VolumePreferences = {}
VolumePreferences.__index = VolumePreferences

type Signal = typeof(Signal.new())

local DEFAULT_DIALOGUE_VOLUME = 1

type VolumePreferencesData = {
	Changed: Signal,
	_dialogueVolume: number,
}

type VolumePreferencesPrototype = typeof(VolumePreferences)

export type VolumePreferences = typeof(setmetatable(
	{} :: VolumePreferencesData,
	{} :: VolumePreferencesPrototype
))

function VolumePreferences.new(): VolumePreferences
	local data: VolumePreferencesData = {
		Changed = Signal.new(),
		_dialogueVolume = DEFAULT_DIALOGUE_VOLUME,
	}

	return setmetatable(data, VolumePreferences)
end

function VolumePreferences.GetDialogueVolume(self: VolumePreferences): number
	return self._dialogueVolume
end

function VolumePreferences.SetDialogueVolume(self: VolumePreferences, volume: number): ()
	self._dialogueVolume = math.clamp(volume, 0, 1)
	self.Changed:Fire()
end

return VolumePreferences
