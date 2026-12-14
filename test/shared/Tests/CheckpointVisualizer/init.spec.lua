--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)
local CheckpointVisualizer = require(ReplicatedStorage.Debug.CheckpointVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

const LINE_X = 5
const RESPAWN_POSITION = Vector3.new(7, 4, 0)

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("CheckpointVisualizer", function()
	local world
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		visualizer = CheckpointVisualizer.new(world, { Checkpoint.new(LINE_X, RESPAWN_POSITION) })
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws a vertical line at the checkpoint and a marker at its respawn position", function()
		visualizer:Render()

		local boxes = visibleBoxes(world.CheckpointVisualizerFolder)
		local line, marker = boxes[1], boxes[2]
		expect(#boxes).toBe(2)
		expect(line.CFrame.Position.X).toBe(LINE_X)
		expect(line.Size.Y > line.Size.X).toBe(true)
		expect(marker.CFrame.Position).toEqual(RESPAWN_POSITION)
		expect(marker.Color3).toEqual(BoxColors.Checkpoint)
	end)

	it("hides everything on Hide", function()
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.CheckpointVisualizerFolder)).toBe(0)
	end)
end)
