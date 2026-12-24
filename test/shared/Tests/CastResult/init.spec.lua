--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local CastResult = require(RKMNControllerFolder.CastResult)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local PRECISION = 3
local RAY_THICKNESS = 0.5

local function expectVector2CloseTo(actual: Vector2, expected: Vector2)
	expect(actual.X).toBeCloseTo(expected.X, PRECISION)
	expect(actual.Y).toBeCloseTo(expected.Y, PRECISION)
end

describe("CastResult", function()
	describe("new", function()
		local castBounds = {
			Center = Vector2.new(4, 5),
			Size = Vector2.new(1, 2),
		}

		it("returns a table", function()
			local result = CastResult.new(true, castBounds)
			expect(typeof(result)).toBe("table")
		end)

		it("uses CastResult as its metatable", function()
			local result = CastResult.new(true, castBounds)
			expect(getmetatable(result)).toBe(CastResult)
		end)

		it("stores Success = true", function()
			local result = CastResult.new(true, castBounds)
			expect(result.Success).toBe(true)
		end)

		it("stores Success = false", function()
			local result = CastResult.new(false, castBounds)
			expect(result.Success).toBe(false)
		end)

		it("stores the cast bounds as given", function()
			local result = CastResult.new(true, castBounds)

			expect(result.CastBounds).toBe(castBounds)
			expect(result.CastBounds.Center).toBe(castBounds.Center)
			expect(result.CastBounds.Size).toBe(castBounds.Size)
		end)

		it("does not modify the cast bounds it is given", function()
			local bounds = {
				Center = Vector2.new(4, 5),
				Size = Vector2.new(1, 2),
			}
			CastResult.new(true, bounds)

			expect(bounds.Center).toBe(Vector2.new(4, 5))
			expect(bounds.Size).toBe(Vector2.new(1, 2))
		end)

		it("creates independent results", function()
			local boundsA = { Center = Vector2.zero, Size = Vector2.new(1, 1) }
			local boundsB = { Center = Vector2.new(1, 1), Size = Vector2.new(2, 2) }

			local resultA = CastResult.new(true, boundsA)
			local resultB = CastResult.new(false, boundsB)

			expect(resultA).never.toBe(resultB)
			expect(resultA.Success).toBe(true)
			expect(resultB.Success).toBe(false)
			expect(resultA.CastBounds).toBe(boundsA)
			expect(resultB.CastBounds).toBe(boundsB)
		end)

		it("allows fields to be changed on one result without affecting another", function()
			local resultA = CastResult.new(true, castBounds)
			local resultB = CastResult.new(true, castBounds)

			resultA.Success = false

			expect(resultA.Success).toBe(false)
			expect(resultB.Success).toBe(true)
		end)
	end)

	describe("fromRaycast", function()
		it("stores the success it was given", function()
			expect(CastResult.fromRaycast(true, Vector3.zero, Vector3.new(10, 0, 0)).Success).toBe(true)
			expect(CastResult.fromRaycast(false, Vector3.zero, Vector3.new(10, 0, 0)).Success).toBe(false)
		end)

		it("spans a horizontal ray, with a minimum height", function()
			local origin = Vector3.new(5, 3, 0)
			local result = CastResult.fromRaycast(true, origin, Vector3.new(10, 0, 0))

			expectVector2CloseTo(result.CastBounds.Center, Vector2.new(10, 3))
			expectVector2CloseTo(result.CastBounds.Size, Vector2.new(10, RAY_THICKNESS))
		end)

		it("spans a vertical ray, with a minimum width", function()
			local result = CastResult.fromRaycast(true, Vector3.zero, Vector3.new(0, -8, 0))

			expectVector2CloseTo(result.CastBounds.Center, Vector2.new(0, -4))
			expectVector2CloseTo(result.CastBounds.Size, Vector2.new(RAY_THICKNESS, 8))
		end)

		it("is the same whichever way the ray points", function()
			local forward = CastResult.fromRaycast(true, Vector3.zero, Vector3.new(10, 0, 0))
			local backward = CastResult.fromRaycast(true, Vector3.new(10, 0, 0), Vector3.new(-10, 0, 0))

			expectVector2CloseTo(backward.CastBounds.Center, forward.CastBounds.Center)
			expectVector2CloseTo(backward.CastBounds.Size, forward.CastBounds.Size)
		end)
	end)

	describe("fromBlockcast", function()
		local size = Vector3.new(4, 6, 2)

		it("covers the block from where it started to where it ended", function()
			local result = CastResult.fromBlockcast(true, CFrame.new(1, 2, 0), size, Vector3.new(10, 0, 0))

			expectVector2CloseTo(result.CastBounds.Center, Vector2.new(6, 2))
			expectVector2CloseTo(result.CastBounds.Size, Vector2.new(14, 6))
		end)

		it("measures a turned block along the world axes", function()
			local turned = CFrame.Angles(0, math.rad(90), 0)

			local result = CastResult.fromBlockcast(true, turned, size, Vector3.zero)

			expectVector2CloseTo(result.CastBounds.Size, Vector2.new(size.Z, size.Y))
		end)
	end)

	describe("CastResult class", function()
		it("is frozen", function()
			expect(table.isfrozen(CastResult)).toBe(true)
		end)

		it("exposes the public API", function()
			expect(typeof(CastResult.new)).toBe("function")
			expect(typeof(CastResult.fromRaycast)).toBe("function")
			expect(typeof(CastResult.fromBlockcast)).toBe("function")
		end)
	end)
end)
