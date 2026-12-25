--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local DialogueSession = require(GameplayFolder.Dialogue.DialogueSession)
local PlayerHurtbox = require(GameplayFolder.Player.PlayerHurtbox)
local InvincibilityBlink = require(GameplayFolder.Player.InvincibilityBlink)
local HealthBar = require(GameplayFolder.Player.HealthBar)
local PlayerCombatBuilder = require(GameplayFolder.Combat.PlayerCombatBuilder)
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local RespawnSequence = require(GameplayFolder.Respawn.RespawnSequence)
local DeathCutscene = require(GameplayFolder.Respawn.DeathCutscene)
local DebugFacade = require(ReplicatedStorage.Debug.DebugFacade)

type DeathCutscene = DeathCutscene.DeathCutscene
type DebugFacade = DebugFacade.DebugFacade
type DialogueSession = DialogueSession.DialogueSession
type PlayerCombat = PlayerCombatBuilder.PlayerCombat
type PlayerHurtbox = PlayerHurtbox.PlayerHurtbox
type InvincibilityBlink = InvincibilityBlink.InvincibilityBlink
type HealthBar = HealthBar.HealthBar
type RespawnSequence = RespawnSequence.RespawnSequence
type TripwireCrossingDetector = TripwireCrossingDetector.TripwireCrossingDetector

local PlayerCharacter = {}
PlayerCharacter.__index = PlayerCharacter

export type PlayerCharacterParts = {
	Dialogue: DialogueSession,
	Combat: PlayerCombat,
	Checkpoints: TripwireCrossingDetector,
	Hurtbox: PlayerHurtbox,
	Respawn: RespawnSequence,
	Blink: InvincibilityBlink,
	HealthBar: HealthBar,
	DeathCutscene: DeathCutscene,
	DebugTool: DebugFacade,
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
	self._parts.Hurtbox:Step(dt)
	self._parts.Respawn:Step()
	self._parts.Blink:Step(dt)
	self._parts.DeathCutscene:Step(dt)
end

function PlayerCharacter.Destroy(self: PlayerCharacter): ()
	self._parts.DebugTool:Destroy()
	self._parts.Dialogue:Destroy()
	self._parts.Combat:Destroy()
	self._parts.Checkpoints:Destroy()
	self._parts.Hurtbox:Destroy()
	self._parts.Respawn:Destroy()
	self._parts.Blink:Destroy()
	self._parts.HealthBar:Destroy()
	self._parts.DeathCutscene:Destroy()
	setmetatable(self :: any, nil)
end

return PlayerCharacter
