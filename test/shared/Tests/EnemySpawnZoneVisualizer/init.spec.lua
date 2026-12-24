--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)
local visualizeEnemySpawnZones = require(ReplicatedStorage.Debug.Visualizers.EnemySpawnZoneVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

const ENEMY_TYPE = "TestEnemy"
const MIN_X = 10
const MAX_X = 90
const PLACEMENT_POSITION = Vector3.new(40, 5, 0)

describe("EnemySpawnZoneVisualizer", function()
	local boxes

	beforeEach(function()
		local zone = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, {
			EnemyPlacement.new(ENEMY_TYPE, PLACEMENT_POSITION),
		})
		boxes = visualizeEnemySpawnZones({ zone })
	end)

	it("boxes a vertical line at each edge of the zone", function()
		local minEdge, maxEdge = boxes[1], boxes[2]

		expect(minEdge.Center.X).toBe(MIN_X)
		expect(maxEdge.Center.X).toBe(MAX_X)
		expect(minEdge.Size.Y).toBeGreaterThan(minEdge.Size.X)
		expect(minEdge.Color).toEqual(BoxColors.EnemySpawnZone)
	end)

	it("boxes a marker at each placement", function()
		expect(#boxes).toBe(3)
		expect(boxes[3].Center).toEqual(Vector2.new(PLACEMENT_POSITION.X, PLACEMENT_POSITION.Y))
	end)
end)
