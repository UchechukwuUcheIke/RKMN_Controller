--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local DataFolder = ReplicatedStorage.Gameplay.Dialogue.Data
local DialogueLine = require(DataFolder.DialogueLine)
local DialogueSequence = require(DataFolder.DialogueSequence)

local SECONDS_BETWEEN_LINES = 0.25

local DialoguePlayer = {}
DialoguePlayer.__index = DialoguePlayer

type DialogueLine = DialogueLine.DialogueLine
type DialogueSequence = DialogueSequence.DialogueSequence
type Signal = typeof(Signal.new())
export type GetVoiceLength = (voiceAssetId: string) -> number

type DialoguePlayerData = {
	LineStarted: Signal,
	LineEnded: Signal,
	SequenceStarted: Signal,
	SequenceExited: Signal,
	SequenceCompleted: Signal,
	_sequences: { [string]: DialogueSequence },
	_getVoiceLength: GetVoiceLength,
	_playedIds: { [string]: boolean },
	_sequence: DialogueSequence?,
	_lineIndex: number,
	_isLinePlaying: boolean,
	_secondsLeft: number,
	_isPaused: boolean,
}

type DialoguePlayerPrototype = typeof(DialoguePlayer)

export type DialoguePlayer = typeof(setmetatable(
	{} :: DialoguePlayerData,
	{} :: DialoguePlayerPrototype
))

function DialoguePlayer.new(
	sequences: { [string]: DialogueSequence },
	getVoiceLength: GetVoiceLength
): DialoguePlayer
	local data: DialoguePlayerData = {
		LineStarted = Signal.new(),
		LineEnded = Signal.new(),
		SequenceStarted = Signal.new(),
		SequenceExited = Signal.new(),
		SequenceCompleted = Signal.new(),
		_sequences = sequences,
		_getVoiceLength = getVoiceLength,
		_playedIds = {},
		_sequence = nil,
		_lineIndex = 0,
		_isLinePlaying = false,
		_secondsLeft = 0,
		_isPaused = false,
	}

	return setmetatable(data, DialoguePlayer)
end

function DialoguePlayer._getCurrentLine(self: DialoguePlayer): DialogueLine
	local sequence = self._sequence :: DialogueSequence
	return sequence.Lines[self._lineIndex]
end

function DialoguePlayer._isOnLastLineOfSequence(self: DialoguePlayer): boolean
	local sequence = self._sequence :: DialogueSequence
	return self._lineIndex == #sequence.Lines
end

function DialoguePlayer._startLineAtIndex(self: DialoguePlayer, lineIndex: number): ()
	self._lineIndex = lineIndex
	local line = self:_getCurrentLine()
	self._isLinePlaying = true
	self._secondsLeft = self._getVoiceLength(line.VoiceAssetId)
	self.LineStarted:Fire(line)
end

function DialoguePlayer._endLine(self: DialoguePlayer): ()
	self._isLinePlaying = false
	self.LineEnded:Fire(self:_getCurrentLine())
end

function DialoguePlayer._startFirstLine(self: DialoguePlayer)
	self:_startLineAtIndex(1)
end

function DialoguePlayer._startSequence(self: DialoguePlayer, sequence: DialogueSequence): ()
	self._playedIds[sequence.Id] = true
	self._sequence = sequence
	self.SequenceStarted:Fire(sequence.Id)
	self:_startFirstLine()
end

function DialoguePlayer._completeSequence(self: DialoguePlayer): ()
	local sequence = self._sequence :: DialogueSequence
	self._sequence = nil
	self.SequenceCompleted:Fire(sequence.Id)
end

function DialoguePlayer._exitSequence(self: DialoguePlayer): ()
	local sequence = self._sequence
	local hasSequenceToPlay = sequence ~= nil
	if not hasSequenceToPlay then
		return
	end
	assert(sequence)

	if self._isLinePlaying then
		self:_endLine()
	end

	self._sequence = nil
	self.SequenceExited:Fire(sequence.Id)
end

function DialoguePlayer._endLineAndContinue(self: DialoguePlayer): ()
	local wasLastLine = self:_isOnLastLineOfSequence()
	self:_endLine()

	if wasLastLine then
		self:_completeSequence()
	else
		self._secondsLeft = SECONDS_BETWEEN_LINES
	end
end

function DialoguePlayer._startNextLine(self: DialoguePlayer): ()
	self:_startLineAtIndex(self._lineIndex + 1)
end

function DialoguePlayer.Play(self: DialoguePlayer, sequenceId: string): ()
	local hasAlreadyPlayedDialogueSequence = self._playedIds[sequenceId]
	if hasAlreadyPlayedDialogueSequence then
		return
	end

	local sequence = self._sequences[sequenceId]
	assert(sequence, `No dialogue sequence named {sequenceId}`)

	self:_exitSequence()
	self:_startSequence(sequence)
end

function DialoguePlayer.Step(self: DialoguePlayer, deltaTime: number): ()
	local hasSequenceToPlay = self._sequence ~= nil
	if not hasSequenceToPlay or self._isPaused then
		return
	end

	self._secondsLeft -= deltaTime
	if self._secondsLeft > 0 then
		return
	end

	if self._isLinePlaying then
		self:_endLineAndContinue()
	else
		self:_startNextLine()
	end
end

function DialoguePlayer.SetPaused(self: DialoguePlayer, isPaused: boolean): ()
	self._isPaused = isPaused
end

function DialoguePlayer.Destroy(self: DialoguePlayer): ()
	self:_exitSequence()
	self.LineStarted:DisconnectAll()
	self.LineEnded:DisconnectAll()
	self.SequenceStarted:DisconnectAll()
	self.SequenceExited:DisconnectAll()
	self.SequenceCompleted:DisconnectAll()
	setmetatable(self :: any, nil)
end

return DialoguePlayer
