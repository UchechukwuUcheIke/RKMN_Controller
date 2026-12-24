--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local VisualizerRenderer = require(ReplicatedStorage.Debug.Visualizer.VisualizerRenderer)
local BoxSpecification = require(ReplicatedStorage.Debug.Visualizer.Data.BoxSpecification)

const FOLDER_NAME = "TestVisualizerFolder"
const BOX_CENTER = Vector2.new(5, 1)
const BOX_SIZE = Vector2.new(4, 6)
const BOX_TRANSPARENCY = 0.5

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("VisualizerRenderer", function()
	local world
	local collectedBoxes
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		collectedBoxes = { BoxSpecification.new(BOX_CENTER, BOX_SIZE, Color3.new(1, 0, 0), BOX_TRANSPARENCY) }
		visualizer = VisualizerRenderer.new(world, FOLDER_NAME, function()
			return collectedBoxes
		end)
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws the collected boxes", function()
		visualizer:Render()

		local boxes = visibleBoxes(world[FOLDER_NAME])
		expect(#boxes).toBe(1)
		expect(boxes[1].CFrame.Position).toEqual(Vector3.new(BOX_CENTER.X, BOX_CENTER.Y, 0))
	end)

	it("collects the boxes again on every Render", function()
		visualizer:Render()
		table.clear(collectedBoxes)
		visualizer:Render()

		expect(#visibleBoxes(world[FOLDER_NAME])).toBe(0)
	end)

	it("hides everything on Hide", function()
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world[FOLDER_NAME])).toBe(0)
	end)
end)
