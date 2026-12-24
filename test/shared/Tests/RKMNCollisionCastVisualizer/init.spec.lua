--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local visualizeRKMNCollisionCasts = require(ReplicatedStorage.Debug.Visualizer.RKMNCollisionCastVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

local function makeCastResult(success, center)
	return { Success = success, CastBounds = { Center = center, Size = Vector2.new(2, 3) } }
end

describe("RKMNCollisionCastVisualizer", function()
	it("boxes every recorded cast, colored by whether it hit", function()
		local groundCenter = Vector2.new(1, 0)
		local wallCenter = Vector2.new(2, 0)
		local sweepCenter = Vector2.new(3, 0)

		local boxes = visualizeRKMNCollisionCasts({
			Snapshot = {
				GroundContactCheck = makeCastResult(true, groundCenter),
				WallContactCheck = makeCastResult(false, wallCenter),
				SweepResolution = { CastResult = makeCastResult(true, sweepCenter) },
			},
		})

		expect(#boxes).toBe(3)
		expect(boxes[1].Center).toEqual(groundCenter)
		expect(boxes[1].Color).toEqual(BoxColors.CollisionSuccess)
		expect(boxes[2].Color).toEqual(BoxColors.CollisionFailure)
		expect(boxes[3].Center).toEqual(sweepCenter)
	end)

	it("boxes nothing when no cast was recorded", function()
		expect(#visualizeRKMNCollisionCasts({ Snapshot = {} })).toBe(0)
	end)
end)
