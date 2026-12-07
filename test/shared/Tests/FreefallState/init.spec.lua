--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local FreefallState = require(RKMNControllerFolder.MovementStates.FreefallState)
local MovementStateID = require(RKMNControllerFolder.MovementStateIDs)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)
local TimerRegistry = require(RKMNControllerFolder.TimerRegistry)
local Direction = require(ReplicatedStorage.Core.Data.Direction)

local STEP = 1 / 60

local function makeContext(previousStateId, hasBufferedJump)
	return {
		PreviousStateId = previousStateId,
		TimerRegistry = TimerRegistry.new(),
		ClearFlag = function() end,
		SetFlag = function() end,
		HasFlag = function()
			return false
		end,
		PlayerInput = {
			bufferedJump = hasBufferedJump,
			HasBufferedJump = function(self)
				return self.bufferedJump
			end,
			ConsumeJumpBuffer = function(self)
				self.bufferedJump = false
			end,
			IsHoldingDash = function()
				return false
			end,
			GetMoveDirection = function()
				return Direction.None
			end,
		},
		PhysicsResolver = {
			GetVelocity = function()
				return Vector3.new(0, -10, 0)
			end,
			MoveInDirection = function() end,
		},
		CollisionQuery = {
			IsGrounded = function()
				return false
			end,
		},
	}
end

local function makeStateMachine(context)
	return {
		Context = context,
		changedTo = nil,
		ChangeState = function(self, stateId)
			self.changedTo = stateId
		end,
	}
end

local function enterFreefall(previousStateId, hasBufferedJump)
	local context = makeContext(previousStateId, hasBufferedJump)
	local stateMachine = makeStateMachine(context)
	local state = FreefallState.new()
	state:OnEnter(stateMachine)
	return state, stateMachine
end

describe("FreefallState wall coyote jump", function()
	it("jumps when a jump is buffered inside the window", function()
		local state, stateMachine = enterFreefall(MovementStateID.WallSlide, true)
		state:OnStep(stateMachine, STEP)

		expect(stateMachine.changedTo).toBe(MovementStateID.Jump)
		expect(stateMachine.Context.PlayerInput:HasBufferedJump()).toBe(false)
	end)

	it("stays in freefall without a buffered jump", function()
		local state, stateMachine = enterFreefall(MovementStateID.WallSlide, false)
		state:OnStep(stateMachine, STEP)

		expect(stateMachine.changedTo).toBe(nil)
	end)

	it("does not jump once the window has expired", function()
		local state, stateMachine = enterFreefall(MovementStateID.WallSlide, true)
		stateMachine.Context.TimerRegistry:Step(MovementConfig.WallCoyoteTime + 0.01)
		state:OnStep(stateMachine, STEP)

		expect(stateMachine.changedTo).toBe(nil)
	end)

	it("opens no window when entered from a jump", function()
		local state, stateMachine = enterFreefall(MovementStateID.Jump, true)
		state:OnStep(stateMachine, STEP)

		expect(stateMachine.changedTo).toBe(nil)
	end)

	it("closes the window on exit", function()
		local state, stateMachine = enterFreefall(MovementStateID.WallSlide, true)
		state:OnExit(stateMachine)
		state:OnStep(stateMachine, STEP)

		expect(stateMachine.changedTo).toBe(nil)
	end)
end)
