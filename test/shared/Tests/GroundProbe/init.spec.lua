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
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local CollisionQueryFolder = RKMNControllerFolder.CollisionQuery
local GroundProbe = require(CollisionQueryFolder.GroundProbe)
local SlopeClassifier = require(CollisionQueryFolder.SlopeClassifier)
local ExpectUtils = require(ReplicatedStorage.Tests.TestUtils.ExpectUtils)
local expectVector3CloseTo = ExpectUtils.expectVector3CloseTo

const FOOT_SIZE = Vector3.new(0.2, 0.1, 0.2)
const FOOT_OFFSET = CFrame.new(0, -0.95, 0)

local function buildFootStub(character: Model)
	local rootPart = character.PrimaryPart
	return {
		GetFootCFrame = function()
			return rootPart.CFrame * FOOT_OFFSET
		end,
		GetFootSize = function()
			return FOOT_SIZE
		end,
	}
end

local function buildRaycastParams(character: Model)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character }
	return raycastParams
end

local tolerances = table.freeze({
	GroundCheckDistance = 0.5,
	WallCheckDistance = 0.5,
	SkinWidth = 0.1,
	MaxSlopeAngle = 45,
})

const FOOT_BOTTOM_Y_COORDINATE = FOOT_OFFSET.Y - FOOT_SIZE.Y / 2

const MARGIN_PAST_DETECTION_RANGE = 0.1

const GAP_WITHIN_DETECTION_RANGE = 0.3
const GAP_LOWER = 0.4
const GAP_INSIDE_SKIN_WIDTH = tolerances.GroundCheckDistance + tolerances.SkinWidth / 2
const GAP_BEYOND_SKIN_WIDTH = tolerances.GroundCheckDistance + tolerances.SkinWidth + MARGIN_PAST_DETECTION_RANGE

const WALKABLE_SLOPE_DEGREES = 30
const STEEP_SLOPE_DEGREES = 70

const FAR_BELOW_Y = -100
const OFFSET_PAST_FLOOR_EDGE = 15
const NORMAL_PRECISION = 3

local function calculateYCoordinateOfSurfaceBelowFoot(gap: number): number
	return FOOT_BOTTOM_Y_COORDINATE - gap
end

describe("GroundProbe", function()
	local world
	local character
	local probe

	beforeEach(function()
		world = MockWorld.new()
		character = WorldFixtures.spawnCharacter(world)
		local raycastParams = buildRaycastParams(character)

		probe = GroundProbe.new(
			world,
			buildFootStub(character),
			tolerances,
			SlopeClassifier.new(tolerances.MaxSlopeAngle),
			raycastParams
		)
	end)

	afterEach(function()
		if world then
			world:Destroy()
		end
	end)

	describe("new", function()
		it("should start in a not-grounded state", function()
			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe.CurrentFloorPart).toBeNil()
			expect(probe:GetFloorNormal() == Vector3.zero).toBe(true)
		end)
	end)

	describe("Update", function()
		it("should not be grounded when there is no floor", function()
			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe.CurrentFloorPart).toBeNil()
			expect(probe:GetFloorNormal() == Vector3.zero).toBe(true)
		end)

		it("should be grounded on a floor within check distance", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			local floor = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)

			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(true)
			expect(probe.CurrentFloorPart).toBe(floor)
			expectVector3CloseTo(probe:GetFloorNormal(), Vector3.yAxis)
		end)

		it("should include the skin width in the ground check distance", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_INSIDE_SKIN_WIDTH)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)

			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(true)
		end)

		it("should not be grounded when the floor is beyond check distance plus skin width", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_BEYOND_SKIN_WIDTH)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)

			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe.CurrentFloorPart).toBeNil()
		end)

		it("should be grounded on a slope below the max slope angle", function()
			local surfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_LOWER)
			local surfacePoint = Vector3.new(0, surfaceYCoordinate, 0)
			local slope = WorldFixtures.spawnSlab(world, surfacePoint, WALKABLE_SLOPE_DEGREES)

			probe:Update()

			local slopeRadians = math.rad(WALKABLE_SLOPE_DEGREES)
			local expectedNormalX = -math.sin(slopeRadians)
			local expectedNormalY = math.cos(slopeRadians)
			local floorNormal = probe:GetFloorNormal()
			expect(probe:IsCharacterGrounded()).toBe(true)
			expect(probe.CurrentFloorPart).toBe(slope)
			expect(floorNormal.X).toBeCloseTo(expectedNormalX, NORMAL_PRECISION)
			expect(floorNormal.Y).toBeCloseTo(expectedNormalY, NORMAL_PRECISION)
		end)

		it("should not be grounded on a slope steeper than the max slope angle", function()
			local surfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_LOWER)
			local surfacePoint = Vector3.new(0, surfaceYCoordinate, 0)
			WorldFixtures.spawnSlab(world, surfacePoint, STEEP_SLOPE_DEGREES)

			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe.CurrentFloorPart).toBeNil()
			expect(probe:GetFloorNormal() == Vector3.zero).toBe(true)
		end)

		it("should ignore parts that belong to the character model", function()
			const ACCESSORY_SIZE = Vector3.new(4, 1, 4)

			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			local centerYCoordinate = topSurfaceYCoordinate - ACCESSORY_SIZE.Y / 2
			local accessory = world:SpawnPart({
				Size = ACCESSORY_SIZE,
				Position = Vector3.new(0, centerYCoordinate, 0),
			})
			accessory.Parent = character

			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(false)
		end)

		it("should clear grounded state when the floor goes away", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			local floor = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)
			probe:Update()
			expect(probe:IsCharacterGrounded()).toBe(true)

			floor.Position = Vector3.new(0, FAR_BELOW_Y, 0)
			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe:GetFloorNormal() == Vector3.zero).toBe(true)
			expect(probe.CurrentFloorPart).toBeNil()
		end)

		it("should track a new floor part when the floor changes", function()
			local firstTopSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			local platformA = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, firstTopSurfaceYCoordinate)
			probe:Update()
			expect(probe.CurrentFloorPart).toBe(platformA)

			platformA.Position = Vector3.new(0, FAR_BELOW_Y, 0)
			local secondTopSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_LOWER)
			local platformB = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, secondTopSurfaceYCoordinate)
			probe:Update()

			expect(probe:IsCharacterGrounded()).toBe(true)
			expect(probe.CurrentFloorPart).toBe(platformB)
		end)

		it("should update the floor normal when moving from a flat floor to a slope", function()
			local floorTopSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			local floor = WorldFixtures.spawnFloorWithTopSurfaceAtY(world, floorTopSurfaceYCoordinate)
			probe:Update()
			expectVector3CloseTo(probe:GetFloorNormal(), Vector3.yAxis)

			floor.Position = Vector3.new(0, FAR_BELOW_Y, 0)
			local slopeSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_LOWER)
			local slopeSurfacePoint = Vector3.new(0, slopeSurfaceYCoordinate, 0)
			WorldFixtures.spawnSlab(world, slopeSurfacePoint, WALKABLE_SLOPE_DEGREES)
			probe:Update()

			local expectedNormalY = math.cos(math.rad(WALKABLE_SLOPE_DEGREES))
			expect(probe:GetFloorNormal().Y).toBeCloseTo(expectedNormalY, NORMAL_PRECISION)
		end)
	end)

	describe("HasWalkableGroundAtOffsetFromCharacter", function()
		it("should find ground directly below with a zero offset", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)

			expect(probe:HasWalkableGroundAtOffsetFromCharacter(Vector3.zero)).toBe(true)
		end)

		it("should not find ground past the edge of the floor", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)
			local offsetPastFloorEdge = Vector3.new(OFFSET_PAST_FLOOR_EDGE, 0, 0)

			expect(probe:HasWalkableGroundAtOffsetFromCharacter(offsetPastFloorEdge)).toBe(false)
		end)

		it("should not find ground on a too-steep slope", function()
			local surfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_LOWER)
			local surfacePoint = Vector3.new(0, surfaceYCoordinate, 0)
			WorldFixtures.spawnSlab(world, surfacePoint, STEEP_SLOPE_DEGREES)

			expect(probe:HasWalkableGroundAtOffsetFromCharacter(Vector3.zero)).toBe(false)
		end)

		it("should not change the probe's grounded state", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)

			probe:HasWalkableGroundAtOffsetFromCharacter(Vector3.zero)

			expect(probe:IsCharacterGrounded()).toBe(false)
			expect(probe.CurrentFloorPart).toBeNil()
		end)
	end)

	describe("Reset", function()
		it("should clear the current floor part", function()
			local topSurfaceYCoordinate = calculateYCoordinateOfSurfaceBelowFoot(GAP_WITHIN_DETECTION_RANGE)
			WorldFixtures.spawnFloorWithTopSurfaceAtY(world, topSurfaceYCoordinate)
			probe:Update()
			expect(probe.CurrentFloorPart).toBeDefined()

			probe:Reset()

			expect(probe.CurrentFloorPart).toBeNil()
		end)
	end)
end)
