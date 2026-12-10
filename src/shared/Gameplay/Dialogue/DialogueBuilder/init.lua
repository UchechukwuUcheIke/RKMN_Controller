--!strict
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueSession = require(DialogueFolder.DialogueSession)
local DialogueTripwireRegistry = require(DialogueFolder.DialogueTripwireRegistry)
local TripwireCrossingDetector = require(DialogueFolder.TripwireCrossingDetector)
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueRegistry = require(DialogueFolder.DialogueRegistry)
local DialogueVoiceCache = require(DialogueFolder.DialogueVoiceCache)
local DialogueVoicePlayer = require(DialogueFolder.DialogueVoicePlayer)
local SubtitlePreferences = require(DialogueFolder.SubtitlePreferences)
local SubtitleView = require(DialogueFolder.SubtitleView)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)
local VolumeChannel = require(ReplicatedStorage.Core.VolumeChannel)
local VolumeGroup = require(ReplicatedStorage.Core.Data.VolumeGroup)

type DialogueSession = DialogueSession.DialogueSession
type DialogueVoiceCache = DialogueVoiceCache.DialogueVoiceCache
type SimulationLoop = SimulationLoop.SimulationLoop
type SubtitlePreferences = SubtitlePreferences.SubtitlePreferences
type VolumePreferences = VolumePreferences.VolumePreferences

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

local function getPlayerXCoordinate(character: Model): number?
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if rootPart then rootPart.Position.X else nil
end

local function bindDialogueVolume(volumeChannel: VolumeChannel.VolumeChannel, volumePreferences: VolumePreferences): ()
	local function applyVolume()
		volumeChannel:SetVolume(volumePreferences:GetDialogueVolume())
	end

	applyVolume()
	volumePreferences.Changed:Connect(applyVolume)
end

function DialogueBuilder.BuildVoiceCache(volumePreferences: VolumePreferences): DialogueVoiceCache
	local folder = Instance.new("Folder")
	folder.Name = "Dialogue"
	folder.Parent = SoundService

	local volumeChannel = VolumeChannel.new(folder, VolumeGroup.Dialogue)
	bindDialogueVolume(volumeChannel, volumePreferences)
	local voiceCache = DialogueVoiceCache.new(DialogueRegistry, createSoundFactory(folder, volumeChannel))
	voiceCache:Preload()

	return voiceCache
end

function DialogueBuilder.Build(
	simulationLoop: SimulationLoop,
	voiceCache: DialogueVoiceCache,
	subtitlePreferences: SubtitlePreferences,
	character: Model
): DialogueSession
	local dialoguePlayer = DialoguePlayer.new(DialogueRegistry, function(voiceAssetId: string): number
		return voiceCache:GetVoiceLength(voiceAssetId)
	end)
	local voicePlayer = DialogueVoicePlayer.new(dialoguePlayer, voiceCache)

	local PlayerGui = Players.LocalPlayer.PlayerGui
	local subtitleView = SubtitleView.new(PlayerGui, dialoguePlayer, subtitlePreferences)

	local tripwireDetector = TripwireCrossingDetector.new(
		DialogueTripwireRegistry,
		function(): number?
			return getPlayerXCoordinate(character)
		end,
		function(sequenceId: string)
			dialoguePlayer:Play(sequenceId)
		end
	)

	return DialogueSession.new(dialoguePlayer, voicePlayer, subtitleView, tripwireDetector, simulationLoop)
end

return DialogueBuilder
