--!strict
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueSession = require(DialogueFolder.DialogueSession)
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueRegistry = require(DialogueFolder.DialogueRegistry)
local DialogueVoiceCache = require(DialogueFolder.DialogueVoiceCache)
local DialogueVoicePlayer = require(DialogueFolder.DialogueVoicePlayer)
local SubtitlePreferences = require(DialogueFolder.SubtitlePreferences)
local SubtitleView = require(DialogueFolder.SubtitleView)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local VolumeChannel = require(ReplicatedStorage.Core.VolumeChannel)
local VolumeGroup = require(ReplicatedStorage.Core.Data.VolumeGroup)

type DialogueSession = DialogueSession.DialogueSession
type DialogueVoiceCache = DialogueVoiceCache.DialogueVoiceCache
type SimulationLoop = SimulationLoop.SimulationLoop
type SubtitlePreferences = SubtitlePreferences.SubtitlePreferences

local DialogueBuilder = {}

local function createSoundFactory(folder: Folder, volumeChannel: VolumeChannel.VolumeChannel)
	return function(voiceAssetId: string): Sound
		local sound = Instance.new("Sound")
		sound.SoundId = voiceAssetId
		sound.SoundGroup = volumeChannel:GetSoundGroup()
		sound.Parent = folder
		return sound
	end
end

function DialogueBuilder.BuildVoiceCache(): DialogueVoiceCache
	local folder = Instance.new("Folder")
	folder.Name = "Dialogue"
	folder.Parent = SoundService

	local volumeChannel = VolumeChannel.new(folder, VolumeGroup.Dialogue)
	local voiceCache = DialogueVoiceCache.new(DialogueRegistry, createSoundFactory(folder, volumeChannel))
	voiceCache:Preload()

	return voiceCache
end

function DialogueBuilder.Build(
	simulationLoop: SimulationLoop,
	voiceCache: DialogueVoiceCache,
	subtitlePreferences: SubtitlePreferences
): DialogueSession
	local player = DialoguePlayer.new(DialogueRegistry, function(voiceAssetId: string): number
		return voiceCache:GetVoiceLength(voiceAssetId)
	end)
	local voicePlayer = DialogueVoicePlayer.new(player, voiceCache)

	local subtitleView = SubtitleView.new(Players.LocalPlayer.PlayerGui, player, subtitlePreferences)

	return DialogueSession.new(player, voicePlayer, subtitleView, simulationLoop)
end

return DialogueBuilder
