--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local jest = JestGlobals.jest

local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local StunState = require(RKMNControllerFolder.MovementStates.StunState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)
local TimerRegistry = require(RKMNControllerFolder.TimerRegistry)
local Direction = require(ReplicatedStorage.Core.Data.Direction)

const STEP = 1 / 60

describe("StunState", function()
	local isGrounded
	local physicsResolver
	local stateMachine
	local state

	beforeEach(function()
		isGrounded = true
		physicsResolver = {
			CutRise = jest.fn(),
			SetTargetXVelocity = jest.fn(),
			GetFacingDirection = function()
				return Direction.Right
			end,
		}
		stateMachine = {
			Context = {
				TimerRegistry = TimerRegistry.new(),
				PhysicsResolver = physicsResolver,
				CollisionQuery = {
					IsGrounded = function()
						return isGrounded
					end,
				},
			},
			ChangeState = jest.fn(),
		}
		state = StunState.new()
		state:OnEnter(stateMachine)
	end)

	local function finishStun()
		stateMachine.Context.TimerRegistry:Step(MovementConfig.StunDuration)
		state:OnStep(stateMachine, STEP)
	end

	local function changedTo()
		return stateMachine.ChangeState.mock.calls[1][2]
	end

	it("should cut a jump short", function()
		expect(physicsResolver.CutRise).toHaveBeenCalledTimes(1)
	end)

	it("should push the player backward while they keep facing forward", function()
		state:OnStep(stateMachine, STEP)

		local call = physicsResolver.SetTargetXVelocity.mock.calls[1]
		expect(call[2]).toBe(-Direction.Right.X * MovementConfig.KnockbackSpeed)
		expect(call[3]).toBe(Direction.Right)
		expect(stateMachine.ChangeState).never.toHaveBeenCalled()
	end)

	it("should return to idle once over on the ground", function()
		finishStun()

		expect(changedTo()).toBe(MovementStateID.Idle)
	end)

	it("should fall once over in the air", function()
		isGrounded = false

		finishStun()

		expect(changedTo()).toBe(MovementStateID.Freefall)
	end)
end)
