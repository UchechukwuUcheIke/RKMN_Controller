--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyMovementType = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyMovementType)
local EnemyTypeIDs = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyTypeIDs)

type EnemyMovementType = EnemyMovementType.EnemyMovementType
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID

local EnemyDefinition = {}

export type EnemyDefinition = {
	Type: EnemyTypeID,
	MaxHealth: number,
	ContactDamage: number,
	Movement: EnemyMovementType,
}

export type EnemyDefinitionConfig = EnemyDefinition

local function isKnownMovementType(movement: any): boolean
	return movement ~= nil and EnemyMovementType[movement] == movement
end

function EnemyDefinition.new(config: EnemyDefinitionConfig): EnemyDefinition
	assert(config.MaxHealth > 0, "EnemyDefinition MaxHealth must be positive")
	assert(config.ContactDamage >= 0, "EnemyDefinition ContactDamage must not be negative")
	assert(isKnownMovementType(config.Movement), "EnemyDefinition Movement must be a known movement type")

	local definition: EnemyDefinition = {
		Type = config.Type,
		MaxHealth = config.MaxHealth,
		ContactDamage = config.ContactDamage,
		Movement = config.Movement,
	}

	return table.freeze(definition)
end

return EnemyDefinition
