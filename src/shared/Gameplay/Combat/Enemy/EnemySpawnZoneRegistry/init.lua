--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyPlacement = require(EnemyFolder.EnemyPlacement)
local EnemySpawnZoneDefinition = require(EnemyFolder.EnemySpawnZoneDefinition)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)

type EnemySpawnZoneDefinition = EnemySpawnZoneDefinition.EnemySpawnZoneDefinition

local EnemySpawnZoneRegistry: { EnemySpawnZoneDefinition } = {
	EnemySpawnZoneDefinition.new(0, 80, {
		EnemyPlacement.new(EnemyTypeIDs.Dummy, Vector3.new(40, 20, 0)),
		EnemyPlacement.new(EnemyTypeIDs.Spiky, Vector3.new(60, 20, 0)),
		EnemyPlacement.new(EnemyTypeIDs.Jamminger, Vector3.new(70, 30, 0)),
	}),
}

return table.freeze(EnemySpawnZoneRegistry)
