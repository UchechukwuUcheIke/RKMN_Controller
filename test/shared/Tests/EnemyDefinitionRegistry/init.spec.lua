--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyFolder = ReplicatedStorage.Gameplay.Combat.Enemy
local EnemyDefinition = require(EnemyFolder.EnemyDefinition)
local EnemyDefinitionRegistry = require(EnemyFolder.EnemyDefinitionRegistry)
local EnemyMovementType = require(EnemyFolder.EnemyMovementType)
local EnemyTypeIDs = require(EnemyFolder.EnemyTypeIDs)
local StandardEnemyDefinitions = require(EnemyFolder.StandardEnemyDefinitions)

const FIRST_TYPE = "First"
const SECOND_TYPE = "Second"
const UNKNOWN_TYPE = "Unknown"

local function definitionOf(enemyType)
	return EnemyDefinition.new({ Type = enemyType, MaxHealth = 1, ContactDamage = 1, Movement = EnemyMovementType.Grounded })
end

describe("EnemyDefinitionRegistry:GetDefinitionForType", function()
	it("should return the definition of the type asked for", function()
		local first = definitionOf(FIRST_TYPE)
		local second = definitionOf(SECOND_TYPE)
		local registry = EnemyDefinitionRegistry.new({ first, second })

		expect(registry:GetDefinitionForType(SECOND_TYPE)).toBe(second)
		expect(registry:GetDefinitionForType(FIRST_TYPE)).toBe(first)
	end)

	it("should refuse a type nobody defined", function()
		local registry = EnemyDefinitionRegistry.new({ definitionOf(FIRST_TYPE) })

		expect(function()
			registry:GetDefinitionForType(UNKNOWN_TYPE)
		end).toThrow()
	end)
end)

describe("EnemyDefinitionRegistry.new", function()
	it("should refuse two definitions of one type", function()
		expect(function()
			EnemyDefinitionRegistry.new({ definitionOf(FIRST_TYPE), definitionOf(FIRST_TYPE) })
		end).toThrow()
	end)
end)

describe("StandardEnemyDefinitions", function()
	it("should define every enemy type", function()
		for _, enemyType in EnemyTypeIDs do
			expect(StandardEnemyDefinitions:GetDefinitionForType(enemyType).Type).toBe(enemyType)
		end
	end)
end)
