--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local MockWorld = require(ReplicatedStorage.Core.MockWorld.MockWorld)
local WorldFixtures = require(ReplicatedStorage.Tests.TestUtils.WorldFixtures)
local ExpectUtils = require(ReplicatedStorage.Tests.TestUtils.ExpectUtils)
local expectVector3CloseTo = ExpectUtils.expectVector3CloseTo

describe("WorldFixtures", function()
	local world

	beforeEach(function()
		world = MockWorld.new()
	end)

	afterEach(function()
		world:Destroy()
	end)

	describe("spawnCharacter", function()
		it("should spawn a model with a HumanoidRootPart as its PrimaryPart", function()
			local character = WorldFixtures.spawnCharacter(world)

			expect(character.ClassName).toBe("Model")
			expect(character.PrimaryPart).toBeDefined()
			expect(character.PrimaryPart.Name).toBe("HumanoidRootPart")
		end)

		it("should spawn a Humanoid inside the model", function()
			local character = WorldFixtures.spawnCharacter(world)

			expect(character:FindFirstChildOfClass("Humanoid")).toBeDefined()
		end)

		it("should place the model inside the world", function()
			local character = WorldFixtures.spawnCharacter(world)

			expect(character.Parent).toBeDefined()
			expect(world:GetChildren()).toContain(character)
		end)
	end)

	describe("spawnFloorWithTopSurfaceAtY", function()
		it("should put the top face at the given height", function()
			local floor = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, 3)

			expect(floor.Position.Y + floor.Size.Y / 2).toBeCloseTo(3, 5)
		end)

		it("should spawn an anchored part", function()
			expect(WorldFixtures.spawnFloorWithTopSurfaceAtY(world, 0).Anchored).toBe(true)
		end)
	end)

	describe("spawnWallWithNearFaceAtX", function()
		it("should put the face toward the origin at faceX on the positive side", function()
			local wall = WorldFixtures.spawnWallWithNearFaceAtX(world, 2)

			expect(wall.Position.X - wall.Size.X / 2).toBeCloseTo(2, 5)
		end)

		it("should put the face toward the origin at faceX on the negative side", function()
			local wall = WorldFixtures.spawnWallWithNearFaceAtX(world, -2)

			expect(wall.Position.X + wall.Size.X / 2).toBeCloseTo(-2, 5)
		end)
	end)

	describe("spawnSlab", function()
		it("should pass its top face through the surface point", function()
			local surfacePoint = Vector3.new(1, 2, 3)
			local slab = WorldFixtures.spawnSlab(world, surfacePoint, 30)

			local topCenter = slab.CFrame * Vector3.new(0, slab.Size.Y / 2, 0)

			expectVector3CloseTo(topCenter, surfacePoint)
		end)

		it("should tilt the top-face normal by the given angle", function()
			local slab = WorldFixtures.spawnSlab(world, Vector3.zero, 30)

			local normal = slab.CFrame:VectorToWorldSpace(Vector3.yAxis)

			expectVector3CloseTo(normal, Vector3.new(-math.sin(math.rad(30)), math.cos(math.rad(30)), 0))
		end)
	end)
end)
