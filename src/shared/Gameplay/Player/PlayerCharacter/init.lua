--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local DialogueSession = require(GameplayFolder.Dialogue.DialogueSession)
local PlayerCombatSetup = require(GameplayFolder.Combat.PlayerCombatSetup)
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local RespawnSequence = require(GameplayFolder.Respawn.RespawnSequence)
local DeathEffect = require(GameplayFolder.Respawn.DeathEffect)
local ScreenFade = require(GameplayFolder.Respawn.ScreenFade)

type DeathEffect = DeathEffect.DeathEffect
type DialogueSession = DialogueSession.DialogueSession
type PlayerCombat = PlayerCombatSetup.PlayerCombat
type RespawnSequence = RespawnSequence.RespawnSequence
type ScreenFade = ScreenFade.ScreenFade
type TripwireCrossingDetector = TripwireCrossingDetector.TripwireCrossingDetector

local PlayerCharacter = {}
PlayerCharacter.__index = PlayerCharacter

export type PlayerCharacterParts = {
	Dialogue: DialogueSession,
	Combat: PlayerCombat,
	Checkpoints: TripwireCrossingDetector,
	Respawn: RespawnSequence,
	DeathEffect: DeathEffect,
	ScreenFade: ScreenFade,
}

type PlayerCharacterData = {
	_parts: PlayerCharacterParts,
}

type PlayerCharacterPrototype = typeof(PlayerCharacter)

export type PlayerCharacter = typeof(setmetatable(
	{} :: PlayerCharacterData,
	{} :: PlayerCharacterPrototype
))

function PlayerCharacter.new(parts: PlayerCharacterParts): PlayerCharacter
	local data: PlayerCharacterData = {
		_parts = parts,
	}

	return setmetatable(data, PlayerCharacter)
end

function PlayerCharacter.Step(self: PlayerCharacter, dt: number): ()
	self._parts.Dialogue:Step(dt)
	self._parts.Checkpoints:Step()
	self._parts.Respawn:Step(dt)
	self._parts.DeathEffect:Step(dt)
	self._parts.ScreenFade:Step(dt)
end

function PlayerCharacter.Destroy(self: PlayerCharacter): ()
	self._parts.Dialogue:Destroy()
	self._parts.Combat:Destroy()
	self._parts.Checkpoints:Destroy()
	self._parts.Respawn:Destroy()
	self._parts.DeathEffect:Destroy()
	self._parts.ScreenFade:Destroy()
	setmetatable(self :: any, nil)
end

return PlayerCharacter
