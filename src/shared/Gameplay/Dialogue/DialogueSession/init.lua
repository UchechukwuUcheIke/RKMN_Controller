--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueVoicePlayer = require(DialogueFolder.DialogueVoicePlayer)
local SubtitleView = require(DialogueFolder.SubtitleView)
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

local DialogueSession = {}
DialogueSession.__index = DialogueSession

type DialoguePlayer = DialoguePlayer.DialoguePlayer
type DialogueVoicePlayer = DialogueVoicePlayer.DialogueVoicePlayer
type SimulationLoop = SimulationLoop.SimulationLoop
type SubtitleView = SubtitleView.SubtitleView
type TripwireCrossingDetector = TripwireCrossingDetector.TripwireCrossingDetector
type Connection = { Disconnect: (self: any) -> () }

type DialogueSessionData = {
	_dialoguePlayer: DialoguePlayer,
	_voicePlayer: DialogueVoicePlayer,
	_subtitleView: SubtitleView,
	_tripwireDetector: TripwireCrossingDetector,
	_pauseConnection: Connection,
}

type DialogueSessionPrototype = typeof(DialogueSession)

export type DialogueSession = typeof(setmetatable(
	{} :: DialogueSessionData,
	{} :: DialogueSessionPrototype
))

function DialogueSession.new(
	dialoguePlayer: DialoguePlayer,
	voicePlayer: DialogueVoicePlayer,
	subtitleView: SubtitleView,
	tripwireDetector: TripwireCrossingDetector,
	simulationLoop: SimulationLoop
): DialogueSession
	voicePlayer:SetGamePaused(simulationLoop:IsPaused())

	local data: DialogueSessionData = {
		_dialoguePlayer = dialoguePlayer,
		_voicePlayer = voicePlayer,
		_subtitleView = subtitleView,
		_tripwireDetector = tripwireDetector,
		_pauseConnection = simulationLoop.PausedChanged:Connect(function(isPaused: boolean)
			voicePlayer:SetGamePaused(isPaused)
		end),
	}

	return setmetatable(data, DialogueSession)
end

function DialogueSession.Play(self: DialogueSession, sequenceId: string): ()
	self._dialoguePlayer:Play(sequenceId)
end

function DialogueSession.ResetTripwires(self: DialogueSession): ()
	self._tripwireDetector:Reset()
end

function DialogueSession.Step(self: DialogueSession, deltaTime: number): ()
	self._tripwireDetector:Step()
	self._dialoguePlayer:Step(deltaTime)
end

function DialogueSession.SetEntryVisible(self: DialogueSession, isVisible: boolean): ()
	local isMenuOpen = not isVisible
	self._dialoguePlayer:SetPaused(isMenuOpen)
	self._voicePlayer:SetMenuOpen(isMenuOpen)
	self._subtitleView:SetMenuOpen(isMenuOpen)
end

function DialogueSession.Destroy(self: DialogueSession): ()
	self._pauseConnection:Disconnect()
	self._dialoguePlayer:Destroy()
	self._voicePlayer:Destroy()
	self._subtitleView:Destroy()
	self._tripwireDetector:Destroy()
	setmetatable(self :: any, nil)
end

return DialogueSession
