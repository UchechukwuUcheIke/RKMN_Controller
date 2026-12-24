--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local BoxSpecification = require(ReplicatedStorage.Debug.Visualizer.Data.BoxSpecification)

describe("BoxSpecification", function()
	it("holds the center, size, color and transparency it was built with", function()
		local specification = BoxSpecification.new(Vector2.new(1, 2), Vector2.new(3, 4), Color3.new(1, 0, 0), 0.5)

		expect(specification.Center).toEqual(Vector2.new(1, 2))
		expect(specification.Size).toEqual(Vector2.new(3, 4))
		expect(specification.Color).toEqual(Color3.new(1, 0, 0))
		expect(specification.Transparency).toBe(0.5)
	end)

	it("makes a tall thin line at an x coordinate", function()
		local xCoordinate = 5
		local line = BoxSpecification.verticalLine(xCoordinate, Color3.new(1, 0, 0), 0.5)

		expect(line.Center).toEqual(Vector2.new(xCoordinate, 0))
		expect(line.Size.Y).toBeGreaterThan(line.Size.X)
	end)
end)
