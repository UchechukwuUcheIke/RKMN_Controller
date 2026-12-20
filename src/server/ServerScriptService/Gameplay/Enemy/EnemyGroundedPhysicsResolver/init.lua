--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PhysicsResolverFolder = RKMNControllerFolder.PhysicsResolver
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local GravityIntegrator = require(PhysicsResolverFolder.GravityIntegrator)
local MotionState = require(PhysicsResolverFolder.MotionState)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local RootPartPlacer = require(PhysicsResolverFolder.RootPartPlacer)
local VelocityClipper = require(PhysicsResolverFolder.VelocityClipper)
local Direction = require(ReplicatedStorage.Core.Data.Direction)

type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type Direction = Direction.Direction
type GravityIntegrator = GravityIntegrator.GravityIntegrator
type MotionState = MotionState.MotionState
type MovementStats = MovementStats.MovementStats
type RootPartPlacer = RootPartPlacer.RootPartPlacer

local EnemyGroundedPhysicsResolver = {}
EnemyGroundedPhysicsResolver.__index = EnemyGroundedPhysicsResolver

type EnemyGroundedPhysicsResolverData = {
	_collisionQuery: CollisionQueryFacade,
	_motionState: MotionState,
	_gravity: GravityIntegrator,
	_placer: RootPartPlacer,
}

type EnemyGroundedPhysicsResolverPrototype = typeof(EnemyGroundedPhysicsResolver)

export type EnemyGroundedPhysicsResolver = typeof(setmetatable(
	{} :: EnemyGroundedPhysicsResolverData,
	{} :: EnemyGroundedPhysicsResolverPrototype
))

function EnemyGroundedPhysicsResolver.new(
	rootPart: BasePart,
	movementStats: MovementStats,
	collisionQuery: CollisionQueryFacade
): EnemyGroundedPhysicsResolver
	local data: EnemyGroundedPhysicsResolverData = {
		_collisionQuery = collisionQuery,
		_motionState = MotionState.new(),
		_gravity = GravityIntegrator.new(movementStats),
		_placer = RootPartPlacer.new(rootPart),
	}

	return setmetatable(data, EnemyGroundedPhysicsResolver)
end

function EnemyGroundedPhysicsResolver.GetVelocity(self: EnemyGroundedPhysicsResolver): Vector3
	return self._motionState.Velocity
end

function EnemyGroundedPhysicsResolver.GetPosition(self: EnemyGroundedPhysicsResolver): Vector3
	return self._placer:GetPosition()
end

function EnemyGroundedPhysicsResolver.GetFacingDirection(self: EnemyGroundedPhysicsResolver): Direction
	return self._motionState.FacingDirection
end

function EnemyGroundedPhysicsResolver.MoveInDirection(self: EnemyGroundedPhysicsResolver, direction: Direction, speed: number): ()
	self._motionState:SetTargetXVelocity(direction.X * speed, direction)
end

function EnemyGroundedPhysicsResolver.Resolve(self: EnemyGroundedPhysicsResolver, dt: number): ()
	local motionState = self._motionState
	local previousYVelocity = motionState.Velocity.Y

	motionState:ApplyHorizontalTarget()
	self._gravity:Apply(motionState, dt, self._collisionQuery:IsGrounded())

	local desiredDelta = motionState:ComputeFrameDelta(previousYVelocity, dt)
	local sweepResolution = self._collisionQuery:GetSweepResolution(desiredDelta)

	VelocityClipper.Clip(motionState, sweepResolution)
	self._placer:Place(sweepResolution.SafeDelta, motionState.FacingDirection)
end

return EnemyGroundedPhysicsResolver
