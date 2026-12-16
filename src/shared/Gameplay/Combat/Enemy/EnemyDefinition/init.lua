--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyTypeIDs = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyTypeIDs)

type EnemyTypeID = EnemyTypeIDs.EnemyTypeID

local EnemyDefinition = {}

export type EnemyDefinition = {
	Type: EnemyTypeID,
	MaxHealth: number,
	ContactDamage: number,
}

export type EnemyDefinitionConfig = EnemyDefinition

function EnemyDefinition.new(config: EnemyDefinitionConfig): EnemyDefinition
	assert(config.MaxHealth > 0, "EnemyDefinition MaxHealth must be positive")
	assert(config.ContactDamage >= 0, "EnemyDefinition ContactDamage must not be negative")

	local definition: EnemyDefinition = {
		Type = config.Type,
		MaxHealth = config.MaxHealth,
		ContactDamage = config.ContactDamage,
	}

	return table.freeze(definition)
end

return EnemyDefinition
