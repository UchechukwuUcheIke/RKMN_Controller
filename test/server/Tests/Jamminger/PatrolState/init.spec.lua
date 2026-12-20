--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local PatrolState = require(ServerScriptService.Server.Gameplay.Enemy.EnemyStates.Jamminger.PatrolState)

const SPEED = 6
const DISTANCE = 20
const SPAWN_POSITION = Vector3.new(100, 30, 0)
const RIGHTWARD_VELOCITY = Vector3.new(SPEED, 0, 0)
const LEFTWARD_VELOCITY = Vector3.new(-SPEED, 0, 0)
const UPWARD_VELOCITY = Vector3.new(0, SPEED, 0)
const DOWNWARD_VELOCITY = Vector3.new(0, -SPEED, 0)
const OFFSET_INSIDE = 5
const SMALL_OVERSHOOT = 0.5

local position
local velocity
local velocitiesSet

local function makeMachine()
	return {
		Context = {
			SpawnPosition = SPAWN_POSITION,
			PhysicsResolver = {
				GetPosition = function()
					return position
				end,
				GetVelocity = function()
					return velocity
				end,
				SetVelocity = function(_, newVelocity)
					velocity = newVelocity
					table.insert(velocitiesSet, newVelocity)
				end,
			},
		},
	}
end

local function horizontalState()
	return PatrolState.new({ Axis = Vector3.xAxis, Distance = DISTANCE, Speed = SPEED })
end

local function verticalState()
	return PatrolState.new({ Axis = Vector3.yAxis, Distance = DISTANCE, Speed = SPEED })
end

beforeEach(function()
	position = SPAWN_POSITION
	velocity = Vector3.zero
	velocitiesSet = {}
end)

describe("PatrolState:OnEnter", function()
	it("starts moving in the positive direction of its axis", function()
		horizontalState():OnEnter(makeMachine())

		expect(velocitiesSet[1]).toEqual(RIGHTWARD_VELOCITY)
	end)

	it("starts moving up when its axis is vertical", function()
		verticalState():OnEnter(makeMachine())

		expect(velocitiesSet[1]).toEqual(UPWARD_VELOCITY)
	end)
end)

describe("PatrolState:OnStep", function()
	it("keeps moving right while inside the line", function()
		position = SPAWN_POSITION + Vector3.new(OFFSET_INSIDE, 0, 0)
		velocity = RIGHTWARD_VELOCITY

		horizontalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(RIGHTWARD_VELOCITY)
	end)

	it("keeps moving left while inside the line", function()
		position = SPAWN_POSITION + Vector3.new(OFFSET_INSIDE, 0, 0)
		velocity = LEFTWARD_VELOCITY

		horizontalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(LEFTWARD_VELOCITY)
	end)

	it("turns back once it reaches the far end", function()
		position = SPAWN_POSITION + Vector3.new(DISTANCE + SMALL_OVERSHOOT, 0, 0)
		velocity = RIGHTWARD_VELOCITY

		horizontalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(LEFTWARD_VELOCITY)
	end)

	it("turns back once it reaches the near end", function()
		position = SPAWN_POSITION - Vector3.new(DISTANCE + SMALL_OVERSHOOT, 0, 0)
		velocity = LEFTWARD_VELOCITY

		horizontalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(RIGHTWARD_VELOCITY)
	end)

	it("turns back at the top of a vertical line", function()
		position = SPAWN_POSITION + Vector3.new(0, DISTANCE + SMALL_OVERSHOOT, 0)
		velocity = UPWARD_VELOCITY

		verticalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(DOWNWARD_VELOCITY)
	end)

	it("ignores drift off its line", function()
		position = SPAWN_POSITION + Vector3.new(OFFSET_INSIDE, DISTANCE * 2, 0)
		velocity = RIGHTWARD_VELOCITY

		horizontalState():OnStep(makeMachine(), 0)

		expect(velocitiesSet[1]).toEqual(RIGHTWARD_VELOCITY)
	end)
end)

describe("PatrolState.new", function()
	it("rejects a line with no length", function()
		expect(function()
			PatrolState.new({ Axis = Vector3.xAxis, Distance = 0, Speed = SPEED })
		end).toThrow()
	end)
end)
