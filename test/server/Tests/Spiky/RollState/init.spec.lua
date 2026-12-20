--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local RollState = require(ServerScriptService.Server.Gameplay.Enemy.EnemyStates.Spiky.RollState)

const SPEED = 8
const OWN_POSITION = Vector3.new(100, 5, 0)
const PLAYER_TO_THE_RIGHT = Vector3.new(150, 5, 0)
const PLAYER_TO_THE_LEFT = Vector3.new(50, 5, 0)

local state
local facing
local lastSweep
local nearestPlayerPosition
local moves

local function sweepThatHit(hitWall)
	return { SurfaceHits = { HitWall = hitWall } }
end

local function makeMachine()
	return {
		Context = {
			PhysicsResolver = {
				GetPosition = function()
					return OWN_POSITION
				end,
				GetFacingDirection = function()
					return facing
				end,
				MoveInDirection = function(_, direction, speed)
					facing = direction
					table.insert(moves, { Direction = direction, Speed = speed })
				end,
			},
			CollisionQuery = {
				GetLastSweepResolution = function()
					return lastSweep
				end,
			},
			PlayerPositions = {
				FindNearestPlayerPosition = function()
					return nearestPlayerPosition
				end,
			},
		},
	}
end

beforeEach(function()
	state = RollState.new({ Speed = SPEED })
	facing = Direction.Right
	lastSweep = nil
	nearestPlayerPosition = nil
	moves = {}
end)

describe("RollState:OnEnter", function()
	it("rolls toward a player to its right", function()
		nearestPlayerPosition = PLAYER_TO_THE_RIGHT

		state:OnEnter(makeMachine())

		expect(moves[1].Direction).toBe(Direction.Right)
		expect(moves[1].Speed).toBe(SPEED)
	end)

	it("rolls toward a player to its left", function()
		nearestPlayerPosition = PLAYER_TO_THE_LEFT

		state:OnEnter(makeMachine())

		expect(moves[1].Direction).toBe(Direction.Left)
	end)

	it("rolls left when there is no player", function()
		state:OnEnter(makeMachine())

		expect(moves[1].Direction).toBe(Direction.Left)
	end)
end)

describe("RollState:OnStep", function()
	it("keeps rolling the way it faces", function()
		facing = Direction.Right
		lastSweep = sweepThatHit(false)

		state:OnStep(makeMachine(), 0)

		expect(moves[1].Direction).toBe(Direction.Right)
		expect(moves[1].Speed).toBe(SPEED)
	end)

	it("keeps rolling before it has swept at all", function()
		facing = Direction.Left

		state:OnStep(makeMachine(), 0)

		expect(moves[1].Direction).toBe(Direction.Left)
	end)

	it("turns around after hitting a wall while rolling right", function()
		facing = Direction.Right
		lastSweep = sweepThatHit(true)

		state:OnStep(makeMachine(), 0)

		expect(moves[1].Direction).toBe(Direction.Left)
	end)

	it("turns around after hitting a wall while rolling left", function()
		facing = Direction.Left
		lastSweep = sweepThatHit(true)

		state:OnStep(makeMachine(), 0)

		expect(moves[1].Direction).toBe(Direction.Right)
	end)
end)
