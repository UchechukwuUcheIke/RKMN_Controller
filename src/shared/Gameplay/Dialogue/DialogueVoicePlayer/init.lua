--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueLine = require(DialogueFolder.Data.DialogueLine)
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueVoiceCache = require(DialogueFolder.DialogueVoiceCache)

local DialogueVoicePlayer = {}
DialogueVoicePlayer.__index = DialogueVoicePlayer

type DialogueLine = DialogueLine.DialogueLine
type DialoguePlayer = DialoguePlayer.DialoguePlayer
type DialogueVoiceCache = DialogueVoiceCache.DialogueVoiceCache
type Connection = { Disconnect: (self: any) -> () }

type DialogueVoicePlayerData = {
	_voiceCache: DialogueVoiceCache,
	_connections: { Connection },
	_sound: Sound?,
	_hasSoundStarted: boolean,
	_isGamePaused: boolean,
	_isMenuOpen: boolean,
}

type DialogueVoicePlayerPrototype = typeof(DialogueVoicePlayer)

export type DialogueVoicePlayer = typeof(setmetatable(
	{} :: DialogueVoicePlayerData,
	{} :: DialogueVoicePlayerPrototype
))

function DialogueVoicePlayer.new(
	dialoguePlayer: DialoguePlayer,
	voiceCache: DialogueVoiceCache
): DialogueVoicePlayer
	local data: DialogueVoicePlayerData = {
		_voiceCache = voiceCache,
		_connections = {},
		_sound = nil,
		_hasSoundStarted = false,
		_isGamePaused = false,
		_isMenuOpen = false,
	}

	local self = setmetatable(data, DialogueVoicePlayer)
	self:_listenTo(dialoguePlayer)

	return self
end

function DialogueVoicePlayer._listenTo(self: DialogueVoicePlayer, dialoguePlayer: DialoguePlayer): ()
	table.insert(self._connections, dialoguePlayer.LineStarted:Connect(function(line: DialogueLine)
		self:_startVoice(line)
	end))
	table.insert(self._connections, dialoguePlayer.LineEnded:Connect(function()
		self:_stopVoice()
	end))
end

function DialogueVoicePlayer._isSilenced(self: DialogueVoicePlayer): boolean
	return self._isGamePaused or self._isMenuOpen
end

function DialogueVoicePlayer._playOrResume(self: DialogueVoicePlayer, sound: Sound): ()
	if self._hasSoundStarted then
		sound:Resume()
	else
		self._hasSoundStarted = true
		sound:Play()
	end
end

function DialogueVoicePlayer._applyPauseState(self: DialogueVoicePlayer): ()
	local sound = self._sound
	if not sound then
		return
	end

	if self:_isSilenced() then
		sound:Pause()
	else
		self:_playOrResume(sound)
	end
end

function DialogueVoicePlayer._startVoice(self: DialogueVoicePlayer, line: DialogueLine): ()
	local sound = self._voiceCache:GetSound(line.VoiceAssetId)
	sound.TimePosition = 0
	self._sound = sound
	self._hasSoundStarted = false

	if not self:_isSilenced() then
		self:_playOrResume(sound)
	end
end

function DialogueVoicePlayer._stopVoice(self: DialogueVoicePlayer): ()
	local sound = self._sound
	if not sound then
		return
	end

	sound:Stop()
	self._sound = nil
end

function DialogueVoicePlayer.SetGamePaused(self: DialogueVoicePlayer, isGamePaused: boolean): ()
	self._isGamePaused = isGamePaused
	self:_applyPauseState()
end

function DialogueVoicePlayer.SetMenuOpen(self: DialogueVoicePlayer, isMenuOpen: boolean): ()
	self._isMenuOpen = isMenuOpen
	self:_applyPauseState()
end

function DialogueVoicePlayer.Destroy(self: DialogueVoicePlayer): ()
	self:_stopVoice()
	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
	setmetatable(self :: any, nil)
end

return DialogueVoicePlayer
