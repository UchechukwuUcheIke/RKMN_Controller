--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueVoicePlayer = require(DialogueFolder.DialogueVoicePlayer)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

local DialogueSession = {}
DialogueSession.__index = DialogueSession

type DialoguePlayer = DialoguePlayer.DialoguePlayer
type DialogueVoicePlayer = DialogueVoicePlayer.DialogueVoicePlayer
type SimulationLoop = SimulationLoop.SimulationLoop
type Connection = { Disconnect: (self: any) -> () }

type DialogueSessionData = {
	_player: DialoguePlayer,
	_voicePlayer: DialogueVoicePlayer,
	_pauseConnection: Connection,
}

type DialogueSessionPrototype = typeof(DialogueSession)

export type DialogueSession = typeof(setmetatable(
	{} :: DialogueSessionData,
	{} :: DialogueSessionPrototype
))

function DialogueSession.new(
	player: DialoguePlayer,
	voicePlayer: DialogueVoicePlayer,
	simulationLoop: SimulationLoop
): DialogueSession
	voicePlayer:SetGamePaused(simulationLoop:IsPaused())

	local data: DialogueSessionData = {
		_player = player,
		_voicePlayer = voicePlayer,
		_pauseConnection = simulationLoop.PausedChanged:Connect(function(isPaused: boolean)
			voicePlayer:SetGamePaused(isPaused)
		end),
	}

	return setmetatable(data, DialogueSession)
end

function DialogueSession.Play(self: DialogueSession, sequenceId: string): ()
	self._player:Play(sequenceId)
end

function DialogueSession.Step(self: DialogueSession, dt: number): ()
	self._player:Step(dt)
end

function DialogueSession.SetEntryVisible(self: DialogueSession, isVisible: boolean): ()
	local isMenuOpen = not isVisible
	self._player:SetPaused(isMenuOpen)
	self._voicePlayer:SetMenuOpen(isMenuOpen)
end

function DialogueSession.Destroy(self: DialogueSession): ()
	self._pauseConnection:Disconnect()
	self._player:Destroy()
	self._voicePlayer:Destroy()
	setmetatable(self :: any, nil)
end

return DialogueSession
