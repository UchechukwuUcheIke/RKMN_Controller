--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinition = require(EnemyFolder.EnemyDefinition)
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyMovementType = require(EnemyFolder.EnemyMovementType)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)

local DummyDefinition = EnemyDefinition.new({
	Type = EnemyTypeIDs.Dummy,
	MaxHealth = 3,
	ContactDamage = 2,
	Movement = EnemyMovementType.Grounded,
})

local SpikyDefinition = EnemyDefinition.new({
	Type = EnemyTypeIDs.Spiky,
	MaxHealth = 4,
	ContactDamage = 2,
	Movement = EnemyMovementType.Grounded,
})

local JammingerDefinition = EnemyDefinition.new({
	Type = EnemyTypeIDs.Jamminger,
	MaxHealth = 3,
	ContactDamage = 2,
	Movement = EnemyMovementType.Flying,
})

local enemyDefinitions = { DummyDefinition, SpikyDefinition, JammingerDefinition }
return EnemyDefinitionRegistry.new(enemyDefinitions)
