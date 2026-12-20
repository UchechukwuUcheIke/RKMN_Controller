--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)

const ENEMY_TYPE = "TestEnemy"
const MIN_X = 10
const MAX_X = 90
const POSITION = Vector3.new(40, 5, 0)

describe("EnemySpawnZoneDefinition.new", function()
	it("should keep the range and placements it was given", function()
		local placement = EnemyPlacement.new(ENEMY_TYPE, POSITION)

		local zone = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, { placement })

		expect(zone.MinXCoordinate).toBe(MIN_X)
		expect(zone.MaxXCoordinate).toBe(MAX_X)
		expect(zone.EnemyPlacements[1]).toBe(placement)
	end)

	it("should not be changeable once made", function()
		local zone = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, {})

		expect(table.isfrozen(zone)).toBe(true)
		expect(table.isfrozen(zone.EnemyPlacements)).toBe(true)
	end)

	it("should not change when the list it was given changes", function()
		local placements = { EnemyPlacement.new(ENEMY_TYPE, POSITION) }
		local zone = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, placements)

		table.insert(placements, EnemyPlacement.new(ENEMY_TYPE, POSITION))

		expect(#zone.EnemyPlacements).toBe(1)
	end)

	it("should reject a range that is empty or backwards", function()
		expect(function()
			EnemySpawnZoneDefinition.new(MAX_X, MIN_X, {})
		end).toThrow()
		expect(function()
			EnemySpawnZoneDefinition.new(MIN_X, MIN_X, {})
		end).toThrow()
	end)
end)
