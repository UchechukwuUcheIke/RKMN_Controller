--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local KinematicSimulation = require(GameplayFolder.KinematicSimulation)
local RKMNControllerFacade = require(GameplayFolder.RKMNController.RKMNControllerFacade)

type KinematicSimulation = KinematicSimulation.KinematicSimulation
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade

local PlayerRespawner = {}
PlayerRespawner.__index = PlayerRespawner

export type PlayerRespawnerDependencies = {
	Controller: RKMNControllerFacade,
	KinematicSimulation: KinematicSimulation,
}

type PlayerRespawnerData = {
	_dependencies: PlayerRespawnerDependencies,
}

type PlayerRespawnerPrototype = typeof(PlayerRespawner)

export type PlayerRespawner = typeof(setmetatable(
	{} :: PlayerRespawnerData,
	{} :: PlayerRespawnerPrototype
))

function PlayerRespawner.new(dependencies: PlayerRespawnerDependencies): PlayerRespawner
	local data: PlayerRespawnerData = {
		_dependencies = dependencies,
	}

	return setmetatable(data, PlayerRespawner)
end

function PlayerRespawner.Despawn(self: PlayerRespawner): ()
	self._dependencies.Controller:SetInputEnabled(false)
	self._dependencies.KinematicSimulation:UnregisterPlayer(self._dependencies.Controller)
end

function PlayerRespawner.Spawn(self: PlayerRespawner, position: Vector3): ()
	local dependencies = self._dependencies
	dependencies.Controller:RespawnAt(position)
	dependencies.KinematicSimulation:RegisterPlayer(dependencies.Controller)
	dependencies.Controller:SetInputEnabled(true)
end

return PlayerRespawner
