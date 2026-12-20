--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)
local EnemySpawnZoneVisualizer = require(ReplicatedStorage.Debug.EnemySpawnZoneVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

const ENEMY_TYPE = "TestEnemy"
const MIN_X = 10
const MAX_X = 90
const PLACEMENT_POSITION = Vector3.new(40, 5, 0)

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("EnemySpawnZoneVisualizer", function()
	local world
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		local zone = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, {
			EnemyPlacement.new(ENEMY_TYPE, PLACEMENT_POSITION),
		})
		visualizer = EnemySpawnZoneVisualizer.new(world, { zone })
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws a vertical line at each edge of the zone", function()
		visualizer:Render()

		local boxes = visibleBoxes(world.EnemySpawnZoneVisualizerFolder)
		local minEdge, maxEdge = boxes[1], boxes[2]
		expect(minEdge.CFrame.Position.X).toBe(MIN_X)
		expect(maxEdge.CFrame.Position.X).toBe(MAX_X)
		expect(minEdge.Size.Y > minEdge.Size.X).toBe(true)
		expect(minEdge.Color3).toEqual(BoxColors.EnemySpawnZone)
	end)

	it("draws a marker at each placement", function()
		visualizer:Render()

		local boxes = visibleBoxes(world.EnemySpawnZoneVisualizerFolder)
		expect(#boxes).toBe(3)
		expect(boxes[3].CFrame.Position).toEqual(PLACEMENT_POSITION)
	end)

	it("hides everything on Hide", function()
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.EnemySpawnZoneVisualizerFolder)).toBe(0)
	end)
end)
