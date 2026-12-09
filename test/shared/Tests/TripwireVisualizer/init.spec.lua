--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local DialogueTripwire = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueTripwire)
local TripwireVisualizer = require(ReplicatedStorage.Debug.TripwireVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("TripwireVisualizer", function()
	local world
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		visualizer = TripwireVisualizer.new(world, {
			DialogueTripwire.new(5, "Five"),
			DialogueTripwire.new(-3, "MinusThree"),
		})
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws a vertical line at each tripwire's x coordinate", function()
		visualizer:Render()

		local boxes = visibleBoxes(world.TripwireVisualizerFolder)
		expect(#boxes).toBe(2)
		expect(boxes[1].CFrame.Position.X).toBe(5)
		expect(boxes[2].CFrame.Position.X).toBe(-3)
		expect(boxes[1].Color3).toEqual(BoxColors.Tripwire)
		expect(boxes[1].Size.Y > boxes[1].Size.X).toBe(true)
	end)

	it("hides everything on Hide", function()
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.TripwireVisualizerFolder)).toBe(0)
	end)
end)
