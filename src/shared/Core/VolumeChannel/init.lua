--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VolumeGroup = require(ReplicatedStorage.Core.Data.VolumeGroup)

local VolumeChannel = {}
VolumeChannel.__index = VolumeChannel
VolumeChannel.ClassName = "VolumeChannel"

type VolumeGroup = VolumeGroup.VolumeGroup

type VolumeChannelData = {
	_soundGroup: SoundGroup,
	_volume: number,
	_isMuted: boolean,
}

type VolumeChannelPrototype = typeof({__index = VolumeChannel})

export type VolumeChannel = typeof(setmetatable(
	{} :: VolumeChannelData,
	{} :: VolumeChannelPrototype))

function VolumeChannel.new(parent: Instance, group: VolumeGroup): VolumeChannel
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = group
	soundGroup.Parent = parent

	local data: VolumeChannelData = {
		_soundGroup = soundGroup,
		_volume = soundGroup.Volume,
		_isMuted = false,
	}

	return setmetatable(data, VolumeChannel)
end

function VolumeChannel._applyVolumeChange(self: VolumeChannel): ()
	self._soundGroup.Volume = if self._isMuted then 0 else self._volume
end

function VolumeChannel.GetSoundGroup(self: VolumeChannel): SoundGroup
	return self._soundGroup
end

function VolumeChannel.SetVolume(self: VolumeChannel, volume: number): ()
	self._volume = math.max(volume, 0)
	self:_applyVolumeChange()
end

function VolumeChannel.SetMuted(self: VolumeChannel, isMuted: boolean): ()
	self._isMuted = isMuted
	self:_applyVolumeChange()
end

function VolumeChannel.Destroy(self: VolumeChannel): ()
	self._soundGroup:Destroy()
	setmetatable(self :: any, nil)
	table.freeze(self)
end

table.freeze(VolumeChannel)

return VolumeChannel
