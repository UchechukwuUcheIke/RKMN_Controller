--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)

const ENEMY_TYPE = "TestEnemy"
const POSITION = Vector3.new(40, 5, 0)

describe("EnemyPlacement.new", function()
	it("should keep the type and position it was given", function()
		local placement = EnemyPlacement.new(ENEMY_TYPE, POSITION)

		expect(placement.EnemyType).toBe(ENEMY_TYPE)
		expect(placement.Position).toBe(POSITION)
	end)

	it("should not be changeable once made", function()
		expect(table.isfrozen(EnemyPlacement.new(ENEMY_TYPE, POSITION))).toBe(true)
	end)
end)
