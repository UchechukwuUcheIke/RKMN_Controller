--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local PartBounds = require(ReplicatedStorage.Gameplay.Respawn.PartBounds)

const PART_POSITION = Vector3.new(5, -3, 2)
const PART_SIZE = Vector3.new(8, 2, 4)
const PRECISION = 3

describe("PartBounds", function()
	local part

	beforeEach(function()
		part = Instance.new("Part")
		part.Size = PART_SIZE
		part.CFrame = CFrame.new(PART_POSITION)
	end)

	afterEach(function()
		part:Destroy()
	end)

	it("should take the part's center and size on the X and Y axes", function()
		local bounds = PartBounds.calculateFromPart(part)

		expect(bounds.Center).toEqual(Vector2.new(PART_POSITION.X, PART_POSITION.Y))
		expect(bounds.Size).toEqual(Vector2.new(PART_SIZE.X, PART_SIZE.Y))
	end)

	it("should swap width and height for a part turned a quarter turn", function()
		const QUARTER_TURN = math.rad(90)
		part.CFrame = CFrame.new(PART_POSITION) * CFrame.Angles(0, 0, QUARTER_TURN)

		local bounds = PartBounds.calculateFromPart(part)

		expect(bounds.Size.X).toBeCloseTo(PART_SIZE.Y, PRECISION)
		expect(bounds.Size.Y).toBeCloseTo(PART_SIZE.X, PRECISION)
	end)
end)
