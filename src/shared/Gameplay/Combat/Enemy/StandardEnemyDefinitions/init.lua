--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinition = require(EnemyFolder.EnemyDefinition)
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)

local DummyDefinition = EnemyDefinition.new({
	Type = EnemyTypeIDs.Dummy,
	MaxHealth = 3,
	ContactDamage = 2,
})

local SpikyDefinition = EnemyDefinition.new({
	Type = EnemyTypeIDs.Spiky,
	MaxHealth = 4,
	ContactDamage = 2,
})

local enemyDefinitions = { DummyDefinition, SpikyDefinition }
return EnemyDefinitionRegistry.new(enemyDefinitions)
