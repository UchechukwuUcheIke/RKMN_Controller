--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyDefinition)
local EnemyMovementType = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyMovementType)

const ENEMY_TYPE = "TestEnemy"
const MAX_HEALTH = 5
const CONTACT_DAMAGE = 2
const MOVEMENT = EnemyMovementType.Grounded
const UNKNOWN_MOVEMENT = "Swimming"

local function config(overrides)
	local result = {
		Type = ENEMY_TYPE,
		MaxHealth = MAX_HEALTH,
		ContactDamage = CONTACT_DAMAGE,
		Movement = MOVEMENT,
	}
	for key, value in overrides or {} do
		result[key] = value
	end
	return result
end

describe("EnemyDefinition.new", function()
	it("should keep the values it was given", function()
		local definition = EnemyDefinition.new(config())

		expect(definition.Type).toBe(ENEMY_TYPE)
		expect(definition.MaxHealth).toBe(MAX_HEALTH)
		expect(definition.ContactDamage).toBe(CONTACT_DAMAGE)
		expect(definition.Movement).toBe(MOVEMENT)
	end)

	it("should keep a flying movement type", function()
		local definition = EnemyDefinition.new(config({ Movement = EnemyMovementType.Flying }))

		expect(definition.Movement).toBe(EnemyMovementType.Flying)
	end)

	it("should not be changeable once made", function()
		local definition = EnemyDefinition.new(config())

		expect(table.isfrozen(definition)).toBe(true)
	end)

	it("should allow an enemy that does no contact damage", function()
		expect(function()
			EnemyDefinition.new(config({ ContactDamage = 0 }))
		end).never.toThrow()
	end)

	it("should reject health that is not positive", function()
		expect(function()
			EnemyDefinition.new(config({ MaxHealth = 0 }))
		end).toThrow()
	end)

	it("should reject a missing movement type", function()
		expect(function()
			EnemyDefinition.new({ Type = ENEMY_TYPE, MaxHealth = MAX_HEALTH, ContactDamage = CONTACT_DAMAGE })
		end).toThrow()
	end)

	it("should reject an unknown movement type", function()
		expect(function()
			EnemyDefinition.new(config({ Movement = UNKNOWN_MOVEMENT }))
		end).toThrow()
	end)

	it("should reject negative contact damage", function()
		expect(function()
			EnemyDefinition.new(config({ ContactDamage = -1 }))
		end).toThrow()
	end)
end)
