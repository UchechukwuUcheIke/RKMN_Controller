--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinition = require(EnemyFolder.EnemyDefinition)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)

type EnemyDefinition = EnemyDefinition.EnemyDefinition
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID

local EnemyDefinitionRegistry = {}
EnemyDefinitionRegistry.__index = EnemyDefinitionRegistry

type EnemyDefinitionRegistryData = {
	_definitionsByType: { [EnemyTypeID]: EnemyDefinition },
}

type EnemyDefinitionRegistryPrototype = typeof(EnemyDefinitionRegistry)

export type EnemyDefinitionRegistry = typeof(setmetatable(
	{} :: EnemyDefinitionRegistryData,
	{} :: EnemyDefinitionRegistryPrototype
))

function EnemyDefinitionRegistry.new(definitions: { EnemyDefinition }): EnemyDefinitionRegistry
	local definitionsByType: { [EnemyTypeID]: EnemyDefinition } = {}
	for _, definition in definitions do
		assert(not definitionsByType[definition.Type], `Enemy type {definition.Type} is defined twice`)
		definitionsByType[definition.Type] = definition
	end

	local data: EnemyDefinitionRegistryData = {
		_definitionsByType = definitionsByType,
	}

	return setmetatable(data, EnemyDefinitionRegistry)
end

function EnemyDefinitionRegistry.GetDefinitionForType(self: EnemyDefinitionRegistry, enemyType: EnemyTypeID): EnemyDefinition
	local definition = self._definitionsByType[enemyType]
	assert(definition, `No enemy definition for type {enemyType}`)
	return definition
end

return EnemyDefinitionRegistry
