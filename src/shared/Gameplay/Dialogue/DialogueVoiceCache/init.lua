--!strict
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueSequence = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueSequence)

local FALLBACK_SECONDS = 3

local DialogueVoiceCache = {}
DialogueVoiceCache.__index = DialogueVoiceCache

type DialogueSequence = DialogueSequence.DialogueSequence
export type CreateSound = (voiceAssetId: string) -> Sound

type DialogueVoiceCacheData = {
	_sounds: { [string]: Sound },
}

type DialogueVoiceCachePrototype = typeof(DialogueVoiceCache)

export type DialogueVoiceCache = typeof(setmetatable(
	{} :: DialogueVoiceCacheData,
	{} :: DialogueVoiceCachePrototype
))

local function createSounds(
	sequences: { [string]: DialogueSequence },
	createSound: CreateSound
): { [string]: Sound }
	local sounds: { [string]: Sound } = {}

	for _, sequence in sequences do
		for _, line in sequence.Lines do
			sounds[line.VoiceAssetId] = sounds[line.VoiceAssetId] or createSound(line.VoiceAssetId)
		end
	end

	return sounds
end

function DialogueVoiceCache.new(
	sequences: { [string]: DialogueSequence },
	createSound: CreateSound
): DialogueVoiceCache
	local data: DialogueVoiceCacheData = {
		_sounds = createSounds(sequences, createSound),
	}

	return setmetatable(data, DialogueVoiceCache)
end

function DialogueVoiceCache._getAllSounds(self: DialogueVoiceCache): { Sound }
	local allSounds: { Sound } = {}

	for _, sound in self._sounds do
		table.insert(allSounds, sound)
	end

	return allSounds
end

function DialogueVoiceCache.Preload(self: DialogueVoiceCache): ()
	local allSounds = self:_getAllSounds()

	task.spawn(function()
		ContentProvider:PreloadAsync(allSounds)
	end)
end

function DialogueVoiceCache.GetSound(self: DialogueVoiceCache, voiceAssetId: string): Sound
	local sound = self._sounds[voiceAssetId]
	assert(sound, `No dialogue clip for {voiceAssetId}`)

	return sound
end

function DialogueVoiceCache.GetVoiceLength(self: DialogueVoiceCache, voiceAssetId: string): number
	local sound = self:GetSound(voiceAssetId)
	local isReady = sound.IsLoaded and sound.TimeLength > 0
	if not isReady then
		warn(`Dialogue clip {voiceAssetId} is not loaded`)
		return FALLBACK_SECONDS
	end

	return sound.TimeLength
end

function DialogueVoiceCache.Destroy(self: DialogueVoiceCache): ()
	for _, sound in self._sounds do
		sound:Destroy()
	end

	table.clear(self._sounds)
	setmetatable(self :: any, nil)
end

return DialogueVoiceCache
