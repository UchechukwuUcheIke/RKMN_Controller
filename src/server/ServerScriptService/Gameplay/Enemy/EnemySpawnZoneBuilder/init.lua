--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)
local EnemyFactory = require(script.Parent.EnemyFactory)
local EnemyRegistry = require(script.Parent.EnemyRegistry)
local EnemySpawnZone = require(script.Parent.EnemySpawnZone)
local EnemySpawnZoneSimulation = require(script.Parent.EnemySpawnZoneSimulation)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type EnemyFactory = EnemyFactory.EnemyFactory
type EnemyRegistry = EnemyRegistry.EnemyRegistry
type EnemySpawnZoneDefinition = EnemySpawnZoneDefinition.EnemySpawnZoneDefinition
type EnemySpawnZoneSimulation = EnemySpawnZoneSimulation.EnemySpawnZoneSimulation
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

export type EnemySpawnZoneBuilderDependencies = {
	EnemyFactory: EnemyFactory,
	EnemyRegistry: EnemyRegistry,
	PlayerPositionStore: PlayerPositionStore,
	EnemySpawnZoneSimulation: EnemySpawnZoneSimulation,
	Definitions: { EnemySpawnZoneDefinition },
}

local EnemySpawnZoneBuilder = {}

function EnemySpawnZoneBuilder.BuildAndRegisterZones(dependencies: EnemySpawnZoneBuilderDependencies): ()
	for _, definition in dependencies.Definitions do
		local zone = EnemySpawnZone.new({
			EnemyFactory = dependencies.EnemyFactory,
			EnemyRegistry = dependencies.EnemyRegistry,
			PlayerPositionStore = dependencies.PlayerPositionStore,
			Definition = definition,
		})
		dependencies.EnemySpawnZoneSimulation:Register(zone)
	end
end

return EnemySpawnZoneBuilder
