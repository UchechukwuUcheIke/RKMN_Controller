--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PhysicsResolverFolder = RKMNControllerFolder.PhysicsResolver
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local GravityIntegrator = require(PhysicsResolverFolder.GravityIntegrator)
local MotionState = require(PhysicsResolverFolder.MotionState)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local RootPartPlacer = require(PhysicsResolverFolder.RootPartPlacer)
local SweepResolution = require(RKMNControllerFolder.SweepResolution)
local VelocityClipper = require(PhysicsResolverFolder.VelocityClipper)
local Direction = require(ReplicatedStorage.Core.Data.Direction)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type Direction = Direction.Direction
type GravityIntegrator = GravityIntegrator.GravityIntegrator
type MotionState = MotionState.MotionState
type MovementStats = MovementStats.MovementStats
type RootPartPlacer = RootPartPlacer.RootPartPlacer
type SweepResolution = SweepResolution.SweepResolution

local GroundedPhysicsResolver = {}
GroundedPhysicsResolver.__index = GroundedPhysicsResolver

type GroundedPhysicsResolverData = {
	_movementStats: MovementStats,
	_collisionQuery: CollisionQueryFacade,
	_motionState: MotionState,
	_gravity: GravityIntegrator,
	_placer: RootPartPlacer,
}

type GroundedPhysicsResolverPrototype = typeof(GroundedPhysicsResolver)

export type GroundedPhysicsResolver = typeof(setmetatable(
	{} :: GroundedPhysicsResolverData,
	{} :: GroundedPhysicsResolverPrototype
))

function GroundedPhysicsResolver.new(
	rootPart: BasePart,
	movementStats: MovementStats,
	collisionQuery: CollisionQueryFacade
): GroundedPhysicsResolver
	local data: GroundedPhysicsResolverData = {
		_movementStats = movementStats,
		_collisionQuery = collisionQuery,
		_motionState = MotionState.new(),
		_gravity = GravityIntegrator.new(movementStats),
		_placer = RootPartPlacer.new(rootPart),
	}

	return setmetatable(data, GroundedPhysicsResolver)
end

function GroundedPhysicsResolver.GetVelocity(self: GroundedPhysicsResolver): Vector3
	return self._motionState.Velocity
end

function GroundedPhysicsResolver.GetPosition(self: GroundedPhysicsResolver): Vector3
	return self._placer:GetPosition()
end

function GroundedPhysicsResolver.GetFacingDirection(self: GroundedPhysicsResolver): Direction
	return self._motionState.FacingDirection
end

function GroundedPhysicsResolver.MoveInDirection(self: GroundedPhysicsResolver, direction: Direction, speed: number): ()
	self._motionState:SetTargetXVelocity(direction.X * speed, direction)
end

function GroundedPhysicsResolver.Resolve(self: GroundedPhysicsResolver, dt: number): ()
	local motionState = self._motionState
	local previousYVelocity: number = motionState.Velocity.Y

	motionState:ApplyHorizontalTarget()
	self._gravity:Apply(motionState, dt, self._collisionQuery:IsGrounded())

	local desiredDelta: Vector3 = motionState:ComputeFrameDelta(previousYVelocity, dt)
	local sweepResolution: SweepResolution = self._collisionQuery:GetSweepResolution(desiredDelta)

	VelocityClipper.Clip(motionState, sweepResolution)
	self._placer:Place(sweepResolution.SafeDelta, motionState.FacingDirection)
end

return GroundedPhysicsResolver
