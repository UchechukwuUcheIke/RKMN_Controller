--!strict
local PhysicsResolverFolder = script.Parent
local RKMNControllerFolder = PhysicsResolverFolder.Parent
local GroundedPhysicsResolver = require(PhysicsResolverFolder.GroundedPhysicsResolver)
local MovementStats = require(RKMNControllerFolder.MovementStats)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local Direction = require(game:GetService("ReplicatedStorage").Core.Data.Direction)

type MovementStats = MovementStats.MovementStats
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type Direction = Direction.Direction

local PhysicsResolverFacade = setmetatable({}, { __index = GroundedPhysicsResolver })
PhysicsResolverFacade.__index = PhysicsResolverFacade
PhysicsResolverFacade.ClassName = "PhysicsResolverFacade"

type GroundedPhysicsResolver = GroundedPhysicsResolver.GroundedPhysicsResolver

type PhysicsResolverFacadePrototype = typeof({__index = PhysicsResolverFacade})

export type PhysicsResolverFacade = typeof(setmetatable(
	{} :: GroundedPhysicsResolver,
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
	local resolver = GroundedPhysicsResolver.new(rootPart, movementStats, collisionQuery)

	return setmetatable(resolver :: any, PhysicsResolverFacade) :: any
end

function PhysicsResolverFacade.SetTargetXVelocity(self: PhysicsResolverFacade, xVelocity: number, facingDirection: Direction): ()
	self._motionState:SetTargetXVelocity(xVelocity, facingDirection)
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

function PhysicsResolverFacade.Destroy(self: PhysicsResolverFacade): ()
	self._placer:Release()
end

table.freeze(PhysicsResolverFacade)

return PhysicsResolverFacade
