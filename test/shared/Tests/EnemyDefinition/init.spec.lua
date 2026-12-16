--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyDefinition)

const ENEMY_TYPE = "TestEnemy"
const MAX_HEALTH = 5
const CONTACT_DAMAGE = 2

local function config(overrides)
	local result = {
		Type = ENEMY_TYPE,
		MaxHealth = MAX_HEALTH,
		ContactDamage = CONTACT_DAMAGE,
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

	it("should reject negative contact damage", function()
		expect(function()
			EnemyDefinition.new(config({ ContactDamage = -1 }))
		end).toThrow()
	end)
end)
