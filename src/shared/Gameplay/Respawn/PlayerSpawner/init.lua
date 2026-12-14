--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local KinematicSimulation = require(GameplayFolder.KinematicSimulation)
local RKMNControllerFacade = require(GameplayFolder.RKMNController.RKMNControllerFacade)

type KinematicSimulation = KinematicSimulation.KinematicSimulation
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade

local PlayerSpawner = {}
PlayerSpawner.__index = PlayerSpawner

export type PlayerSpawnerDependencies = {
	Controller: RKMNControllerFacade,
	KinematicSimulation: KinematicSimulation,
}

type PlayerSpawnerData = {
	_dependencies: PlayerSpawnerDependencies,
}

type PlayerSpawnerPrototype = typeof(PlayerSpawner)

export type PlayerSpawner = typeof(setmetatable(
	{} :: PlayerSpawnerData,
	{} :: PlayerSpawnerPrototype
))

function PlayerSpawner.new(dependencies: PlayerSpawnerDependencies): PlayerSpawner
	local data: PlayerSpawnerData = {
		_dependencies = dependencies,
	}

	return setmetatable(data, PlayerSpawner)
end

function PlayerSpawner.Despawn(self: PlayerSpawner): ()
	self._dependencies.Controller:SetInputEnabled(false)
	self._dependencies.KinematicSimulation:UnregisterPlayer(self._dependencies.Controller)
end

function PlayerSpawner.Spawn(self: PlayerSpawner, position: Vector3): ()
	local dependencies = self._dependencies
	dependencies.Controller:RespawnAt(position)
	dependencies.KinematicSimulation:RegisterPlayer(dependencies.Controller)
	dependencies.Controller:SetInputEnabled(true)
end

return PlayerSpawner
