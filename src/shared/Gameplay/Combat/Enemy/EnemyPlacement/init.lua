--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyTypeIDs = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyTypeIDs)

type EnemyTypeID = EnemyTypeIDs.EnemyTypeID

local EnemyPlacement = {}

export type EnemyPlacement = {
	EnemyType: EnemyTypeID,
	Position: Vector3,
}

function EnemyPlacement.new(enemyType: EnemyTypeID, position: Vector3): EnemyPlacement
	return table.freeze({
		EnemyType = enemyType,
		Position = position,
	})
end

return EnemyPlacement
