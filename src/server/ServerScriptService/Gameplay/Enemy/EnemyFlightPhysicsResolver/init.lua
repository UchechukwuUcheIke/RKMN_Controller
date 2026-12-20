--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RootPartPlacer = require(ReplicatedStorage.Gameplay.RKMNController.PhysicsResolver.RootPartPlacer)
local Direction = require(ReplicatedStorage.Core.Data.Direction)

type Direction = Direction.Direction
type RootPartPlacer = RootPartPlacer.RootPartPlacer

local EnemyFlightPhysicsResolver = {}
EnemyFlightPhysicsResolver.__index = EnemyFlightPhysicsResolver

type EnemyFlightPhysicsResolverData = {
	_velocity: Vector3,
	_facingDirection: Direction,
	_placer: RootPartPlacer,
}

type EnemyFlightPhysicsResolverPrototype = typeof(EnemyFlightPhysicsResolver)

export type EnemyFlightPhysicsResolver = typeof(setmetatable(
	{} :: EnemyFlightPhysicsResolverData,
	{} :: EnemyFlightPhysicsResolverPrototype
))

function EnemyFlightPhysicsResolver.new(rootPart: BasePart): EnemyFlightPhysicsResolver
	local data: EnemyFlightPhysicsResolverData = {
		_velocity = Vector3.zero,
		_facingDirection = Direction.Right,
		_placer = RootPartPlacer.new(rootPart),
	}

	return setmetatable(data, EnemyFlightPhysicsResolver)
end

function EnemyFlightPhysicsResolver.GetVelocity(self: EnemyFlightPhysicsResolver): Vector3
	return self._velocity
end

function EnemyFlightPhysicsResolver.GetPosition(self: EnemyFlightPhysicsResolver): Vector3
	return self._placer:GetPosition()
end

function EnemyFlightPhysicsResolver.GetFacingDirection(self: EnemyFlightPhysicsResolver): Direction
	return self._facingDirection
end

function EnemyFlightPhysicsResolver.SetVelocity(self: EnemyFlightPhysicsResolver, velocity: Vector3): ()
	self._velocity = velocity

	if velocity.X > 0 then
		self._facingDirection = Direction.Right
	elseif velocity.X < 0 then
		self._facingDirection = Direction.Left
	end
end

function EnemyFlightPhysicsResolver.Resolve(self: EnemyFlightPhysicsResolver, dt: number): ()
	self._placer:Place(self._velocity * dt, self._facingDirection)
end

return EnemyFlightPhysicsResolver
