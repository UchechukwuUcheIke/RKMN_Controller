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

local EnemyPhysicsResolver = {}
EnemyPhysicsResolver.__index = EnemyPhysicsResolver

type EnemyPhysicsResolverData = {
	_collisionQuery: CollisionQueryFacade,
	_motionState: MotionState,
	_gravity: GravityIntegrator,
	_placer: RootPartPlacer,
}

type EnemyPhysicsResolverPrototype = typeof(EnemyPhysicsResolver)

export type EnemyPhysicsResolver = typeof(setmetatable(
	{} :: EnemyPhysicsResolverData,
	{} :: EnemyPhysicsResolverPrototype
))

function EnemyPhysicsResolver.new(
	rootPart: BasePart,
	movementStats: MovementStats,
	collisionQuery: CollisionQueryFacade
): EnemyPhysicsResolver
	local data: EnemyPhysicsResolverData = {
		_collisionQuery = collisionQuery,
		_motionState = MotionState.new(),
		_gravity = GravityIntegrator.new(movementStats),
		_placer = RootPartPlacer.new(rootPart),
	}

	return setmetatable(data, EnemyPhysicsResolver)
end

function EnemyPhysicsResolver.GetVelocity(self: EnemyPhysicsResolver): Vector3
	return self._motionState.Velocity
end

function EnemyPhysicsResolver.GetPosition(self: EnemyPhysicsResolver): Vector3
	return self._placer:GetPosition()
end

function EnemyPhysicsResolver.GetFacingDirection(self: EnemyPhysicsResolver): Direction
	return self._motionState.FacingDirection
end

function EnemyPhysicsResolver.MoveInDirection(self: EnemyPhysicsResolver, direction: Direction, speed: number): ()
	self._motionState:SetTargetXVelocity(direction.X * speed, direction)
end

function EnemyPhysicsResolver.Resolve(self: EnemyPhysicsResolver, dt: number): ()
	local motionState = self._motionState
	local previousYVelocity = motionState.Velocity.Y

	motionState:ApplyHorizontalTarget()
	self._gravity:Apply(motionState, dt, self._collisionQuery:IsGrounded())

	local desiredDelta = motionState:ComputeFrameDelta(previousYVelocity, dt)
	local sweepResolution = self._collisionQuery:GetSweepResolution(desiredDelta)

	VelocityClipper.Clip(motionState, sweepResolution)
	self._placer:Place(sweepResolution.SafeDelta, motionState.FacingDirection)
end

return EnemyPhysicsResolver
