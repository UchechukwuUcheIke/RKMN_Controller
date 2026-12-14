--!strict
local PhysicsResolverFacade = {}
PhysicsResolverFacade.__index = PhysicsResolverFacade
PhysicsResolverFacade.ClassName = "PhysicsResolverFacade"

local PhysicsResolverFolder = script.Parent
local RKMNControllerFolder = PhysicsResolverFolder.Parent
local MovementStats = require(RKMNControllerFolder.MovementStats)
local SweepResolution = require(RKMNControllerFolder.SweepResolution)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local MotionState = require(PhysicsResolverFolder.MotionState)
local GravityIntegrator = require(PhysicsResolverFolder.GravityIntegrator)
local VelocityClipper = require(PhysicsResolverFolder.VelocityClipper)
local RootPartPlacer = require(PhysicsResolverFolder.RootPartPlacer)
local Direction = require(game:GetService("ReplicatedStorage").Core.Data.Direction)

type MovementStats = MovementStats.MovementStats
type SweepResolution = SweepResolution.SweepResolution
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type MotionState = MotionState.MotionState
type GravityIntegrator = GravityIntegrator.GravityIntegrator
type RootPartPlacer = RootPartPlacer.RootPartPlacer
type Direction = Direction.Direction

type PhysicsResolverFacadeData = {
	_movementStats: MovementStats,
	_collisionQuery: CollisionQueryFacade,
	_motionState: MotionState,
	_gravity: GravityIntegrator,
	_placer: RootPartPlacer,
}

type PhysicsResolverFacadePrototype = typeof({__index = PhysicsResolverFacade})

export type PhysicsResolverFacade = typeof(setmetatable(
	{} :: PhysicsResolverFacadeData,
	{} :: PhysicsResolverFacadePrototype))

local function validateCharacterModel(characterModel: Model): ()
	assert(characterModel)
	assert(characterModel:FindFirstChild("HumanoidRootPart"))
	assert(characterModel:FindFirstChild("Humanoid"))
end

function PhysicsResolverFacade.new(
	characterModel: Model,
	movementStats: MovementStats,
	collisionQuery: CollisionQueryFacade): PhysicsResolverFacade

	validateCharacterModel(characterModel)

	local rootPart = characterModel:FindFirstChild("HumanoidRootPart") :: BasePart
	local data: PhysicsResolverFacadeData = {
		_movementStats = movementStats,
		_collisionQuery = collisionQuery,
		_motionState = MotionState.new(),
		_gravity = GravityIntegrator.new(movementStats),
		_placer = RootPartPlacer.new(rootPart),
	}

	return setmetatable(data, PhysicsResolverFacade)
end

function PhysicsResolverFacade.GetVelocity(self: PhysicsResolverFacade): Vector3
	return self._motionState.Velocity
end

function PhysicsResolverFacade.GetPosition(self: PhysicsResolverFacade): Vector3
	return self._placer:GetPosition()
end

function PhysicsResolverFacade.GetFacingDirection(self: PhysicsResolverFacade): Direction
	return self._motionState.FacingDirection
end

function PhysicsResolverFacade.SetTargetXVelocity(self: PhysicsResolverFacade, xVelocity: number, facingDirection: Direction): ()
	self._motionState:SetTargetXVelocity(xVelocity, facingDirection)
end

function PhysicsResolverFacade.MoveInDirection(self: PhysicsResolverFacade, direction: Direction, speed: number): ()
	self._motionState:SetTargetXVelocity(direction.X * speed, direction)
end

function PhysicsResolverFacade.ApplyJumpImpulse(self: PhysicsResolverFacade): ()
	self._gravity:ClearRiseCut()
	self._motionState:SetVelocityY(self._movementStats.JumpVelocity)
end

function PhysicsResolverFacade.CutRise(self: PhysicsResolverFacade): ()
	self._gravity:CutRise()
end

function PhysicsResolverFacade.SetFallSpeedOverride(self: PhysicsResolverFacade, speed: number?): ()
	self._gravity:SetFallSpeedOverride(speed)
end

-- A hard cut to a new spot, carrying nothing over from the old one.
function PhysicsResolverFacade.TeleportTo(self: PhysicsResolverFacade, position: Vector3): ()
	self._motionState:Reset()
	self._gravity:Reset()
	self._placer:MoveTo(position, self._motionState.FacingDirection)
end

function PhysicsResolverFacade.Resolve(self: PhysicsResolverFacade, dt: number): ()
	local motionState = self._motionState
	local previousYVelocity: number = motionState.Velocity.Y

	motionState:ApplyHorizontalTarget()
	self._gravity:Apply(motionState, dt, self._collisionQuery:IsGrounded())

	local desiredDelta: Vector3 = motionState:ComputeFrameDelta(previousYVelocity, dt)
	local sweepResolution: SweepResolution = self._collisionQuery:GetSweepResolution(desiredDelta)

	VelocityClipper.Clip(motionState, sweepResolution)
	self._placer:Place(sweepResolution.SafeDelta, motionState.FacingDirection)
end

function PhysicsResolverFacade.Destroy(self: PhysicsResolverFacade): ()
	self._placer:Release()
end

table.freeze(PhysicsResolverFacade)

return PhysicsResolverFacade
