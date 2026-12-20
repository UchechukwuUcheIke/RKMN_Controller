--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local EnemyGroundedPhysicsResolver = require(ServerScriptService.Server.Gameplay.Enemy.EnemyGroundedPhysicsResolver)

const START = Vector3.new(0, 10, 0)
const STEP = 0.1
const FALL_GRAVITY = 10
const FALL_SPEED = 100
const WALK_SPEED = 5

local rootPart
local isGrounded
local blockedByWall
local resolver

local function makeCollisionQuery()
	return {
		IsGrounded = function()
			return isGrounded
		end,
		GetSweepResolution = function(_, desiredDelta)
			if blockedByWall then
				return { SafeDelta = Vector3.zero, SurfaceHits = { HitWall = true } }
			end
			return { SafeDelta = desiredDelta, SurfaceHits = {} }
		end,
	}
end

beforeEach(function()
	rootPart = Instance.new("Part")
	rootPart.Position = START
	isGrounded = false
	blockedByWall = false
	local movementStats = { FallGravity = FALL_GRAVITY, RiseGravity = FALL_GRAVITY, CutGravity = FALL_GRAVITY, FallSpeed = FALL_SPEED }
	resolver = EnemyGroundedPhysicsResolver.new(rootPart, movementStats, makeCollisionQuery())
end)

afterEach(function()
	rootPart:Destroy()
end)

describe("EnemyGroundedPhysicsResolver:Resolve", function()
	it("falls while nothing is underneath", function()
		resolver:Resolve(STEP)

		expect(resolver:GetPosition().Y).toBeLessThan(START.Y)
		expect(resolver:GetVelocity().Y).toBeLessThan(0)
	end)

	it("falls faster the longer it falls", function()
		resolver:Resolve(STEP)
		local firstFall = START.Y - resolver:GetPosition().Y
		local heightAfterFirst = resolver:GetPosition().Y

		resolver:Resolve(STEP)

		expect(heightAfterFirst - resolver:GetPosition().Y).toBeGreaterThan(firstFall)
	end)

	it("never falls faster than the fall speed", function()
		for _ = 1, 1000 do
			resolver:Resolve(STEP)
		end

		expect(resolver:GetVelocity().Y).toBe(-FALL_SPEED)
	end)

	it("stays where it is while standing on the ground", function()
		isGrounded = true

		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toEqual(START)
		expect(resolver:GetVelocity().Y).toBe(0)
	end)

	it("walks at the speed it was given", function()
		isGrounded = true
		resolver:MoveInDirection(Direction.Right, WALK_SPEED)

		resolver:Resolve(STEP)

		expect(resolver:GetPosition().X).toBeCloseTo(WALK_SPEED * STEP)
	end)

	it("stops when a wall is in the way", function()
		isGrounded = true
		blockedByWall = true
		resolver:MoveInDirection(Direction.Right, WALK_SPEED)

		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toEqual(START)
		expect(resolver:GetVelocity().X).toBe(0)
	end)
end)
