--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local DialogueTripwire = require(ReplicatedStorage.Gameplay.Dialogue.Data.DialogueTripwire)
local visualizeTripwires = require(ReplicatedStorage.Debug.Visualizers.TripwireVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

const FIRST_X = 5
const SECOND_X = -3

describe("TripwireVisualizer", function()
	it("boxes a vertical line at each tripwire's x coordinate", function()
		local boxes = visualizeTripwires({
			DialogueTripwire.new(FIRST_X, "Five"),
			DialogueTripwire.new(SECOND_X, "MinusThree"),
		})

		expect(#boxes).toBe(2)
		expect(boxes[1].Center.X).toBe(FIRST_X)
		expect(boxes[2].Center.X).toBe(SECOND_X)
		expect(boxes[1].Color).toEqual(BoxColors.Tripwire)
		expect(boxes[1].Size.Y).toBeGreaterThan(boxes[1].Size.X)
	end)
end)
