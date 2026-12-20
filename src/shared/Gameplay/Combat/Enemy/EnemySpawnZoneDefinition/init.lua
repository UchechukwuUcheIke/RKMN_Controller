--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)

type EnemyPlacement = EnemyPlacement.EnemyPlacement

local EnemySpawnZoneDefinition = {}

export type EnemySpawnZoneDefinition = {
	MinXCoordinate: number,
	MaxXCoordinate: number,
	EnemyPlacements: { EnemyPlacement },
}

function EnemySpawnZoneDefinition.new(
	minXCoordinate: number,
	maxXCoordinate: number,
	enemyPlacements: { EnemyPlacement }
): EnemySpawnZoneDefinition
	assert(minXCoordinate < maxXCoordinate, "EnemySpawnZoneDefinition MinXCoordinate must be less than MaxXCoordinate")

	return table.freeze({
		MinXCoordinate = minXCoordinate,
		MaxXCoordinate = maxXCoordinate,
		EnemyPlacements = table.freeze(table.clone(enemyPlacements)),
	})
end

return EnemySpawnZoneDefinition
