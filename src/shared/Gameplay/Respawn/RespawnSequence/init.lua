--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local PlayerRespawner = require(ReplicatedStorage.Gameplay.Respawn.PlayerRespawner)

type PlayerRespawner = PlayerRespawner.PlayerRespawner
type Signal = typeof(Signal.new())

local RespawnSequence = {}
RespawnSequence.__index = RespawnSequence

RespawnSequence.DelaySeconds = 1

export type RespawnSequenceDependencies = {
	IsPlayerInKillZone: () -> boolean,
	GetRespawnPosition: () -> Vector3,
	Respawner: PlayerRespawner,
}

type RespawnSequenceData = {
	PlayerDied: Signal,
	PlayerRespawned: Signal,
	_dependencies: RespawnSequenceDependencies,
	_secondsUntilRespawn: number?,
}

type RespawnSequencePrototype = typeof(RespawnSequence)

export type RespawnSequence = typeof(setmetatable(
	{} :: RespawnSequenceData,
	{} :: RespawnSequencePrototype
))

function RespawnSequence.new(dependencies: RespawnSequenceDependencies): RespawnSequence
	local data: RespawnSequenceData = {
		PlayerDied = Signal.new(),
		PlayerRespawned = Signal.new(),
		_dependencies = dependencies,
		_secondsUntilRespawn = nil,
	}

	return setmetatable(data, RespawnSequence)
end

function RespawnSequence._startDeath(self: RespawnSequence): ()
	self._secondsUntilRespawn = RespawnSequence.DelaySeconds
	self._dependencies.Respawner:Despawn()
	self.PlayerDied:Fire()
end

function RespawnSequence._countDown(self: RespawnSequence, secondsUntilRespawn: number, dt: number): ()
	local secondsLeft = secondsUntilRespawn - dt
	if secondsLeft > 0 then
		self._secondsUntilRespawn = secondsLeft
		return
	end

	self._secondsUntilRespawn = nil
	self._dependencies.Respawner:Spawn(self._dependencies.GetRespawnPosition())
	self.PlayerRespawned:Fire()
end

function RespawnSequence.Step(self: RespawnSequence, dt: number): ()
	local secondsUntilRespawn = self._secondsUntilRespawn
	if secondsUntilRespawn then
		self:_countDown(secondsUntilRespawn, dt)
	elseif self._dependencies.IsPlayerInKillZone() then
		self:_startDeath()
	end
end

function RespawnSequence.Destroy(self: RespawnSequence): ()
	self.PlayerDied:DisconnectAll()
	self.PlayerRespawned:DisconnectAll()
	setmetatable(self :: any, nil)
end

return RespawnSequence
