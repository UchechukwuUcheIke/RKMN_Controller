--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Checkpoint = require(ReplicatedStorage.Gameplay.Respawn.Checkpoint)
local visualizeCheckpoints = require(ReplicatedStorage.Debug.Visualizers.CheckpointVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

const LINE_X = 5
const RESPAWN_POSITION = Vector3.new(7, 4, 0)

describe("CheckpointVisualizer", function()
	it("boxes a vertical line at the checkpoint and a marker at its respawn position", function()
		local boxes = visualizeCheckpoints({ Checkpoint.new(LINE_X, RESPAWN_POSITION) })

		local line, marker = boxes[1], boxes[2]
		expect(#boxes).toBe(2)
		expect(line.Center.X).toBe(LINE_X)
		expect(line.Size.Y).toBeGreaterThan(line.Size.X)
		expect(marker.Center).toEqual(Vector2.new(RESPAWN_POSITION.X, RESPAWN_POSITION.Y))
		expect(marker.Color).toEqual(BoxColors.Checkpoint)
	end)
end)
