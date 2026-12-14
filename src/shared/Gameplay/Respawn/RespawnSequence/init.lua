--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local PlayerSpawner = require(ReplicatedStorage.Gameplay.Respawn.PlayerSpawner)

type PlayerSpawner = PlayerSpawner.PlayerSpawner
type Signal = typeof(Signal.new())

local RespawnSequence = {}
RespawnSequence.__index = RespawnSequence

export type RespawnSequenceDependencies = {
	IsPlayerInKillZone: () -> boolean,
	IsDeathCutsceneFinished: () -> boolean,
	GetRespawnPosition: () -> Vector3,
	Spawner: PlayerSpawner,
}

type RespawnSequenceData = {
	PlayerDied: Signal,
	PlayerRespawned: Signal,
	_dependencies: RespawnSequenceDependencies,
	_isDead: boolean,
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
		_isDead = false,
	}

	return setmetatable(data, RespawnSequence)
end

function RespawnSequence._startDeath(self: RespawnSequence): ()
	self._isDead = true
	self._dependencies.Spawner:Despawn()
	self.PlayerDied:Fire()
end

function RespawnSequence._respawn(self: RespawnSequence): ()
	self._isDead = false
	self._dependencies.Spawner:Spawn(self._dependencies.GetRespawnPosition())
	self.PlayerRespawned:Fire()
end

function RespawnSequence.Step(self: RespawnSequence): ()
	if self._isDead then
		if self._dependencies.IsDeathCutsceneFinished() then
			self:_respawn()
		end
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
