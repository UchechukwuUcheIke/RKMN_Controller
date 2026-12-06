--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Bounds = require(CombatFolder.Data.Bounds)
local Projectile = require(CombatFolder.Projectile.Projectile)
local Shot = require(script.Parent.Data.Shot)
local ShotValidationClaim = require(script.Parent.Data.ShotValidationClaim)
local ShotValidationTolerances = require(script.Parent.Data.ShotValidationTolerances)
local ShotValidationVerdict = require(script.Parent.Data.ShotValidationVerdict)

type Bounds = Bounds.Bounds
type Shot = Shot.Shot
type ShotValidationClaim = ShotValidationClaim.ShotValidationClaim
type ShotValidationTolerances = ShotValidationTolerances.ShotValidationTolerances
type ShotValidationVerdict = ShotValidationVerdict.ShotValidationVerdict
type WallCaster = Projectile.WallCaster

local ShotHitValidator = {}
ShotHitValidator.__index = ShotHitValidator

type ShotHitValidatorData = {
	_walls: WallCaster,
	_tolerances: ShotValidationTolerances,
	_clock: () -> number,
}

type ShotHitValidatorPrototype = typeof(ShotHitValidator)

export type ShotHitValidator = typeof(setmetatable(
	{} :: ShotHitValidatorData,
	{} :: ShotHitValidatorPrototype
))

function ShotHitValidator.new(
	walls: WallCaster,
	tolerances: ShotValidationTolerances,
	clock: (() -> number)?
): ShotHitValidator
	local data: ShotHitValidatorData = {
		_walls = walls,
		_tolerances = tolerances,
		_clock = clock or os.clock,
	}

	return setmetatable(data, ShotHitValidator)
end

local function getTouchingDistance(shot: Shot, enemy: Bounds): Vector2
	return (enemy.Size + shot.Definition.Size) / 2
end

local function getDistanceAhead(shot: Shot, enemy: Bounds): number
	return (enemy.Center.X - shot.Origin.X) * shot.Direction.X
end

local function hasAlreadyHit(shot: Shot, enemyId: number): boolean
	return shot.HitEnemyIds[enemyId] == true
end

local function isUsedUp(shot: Shot): boolean
	return shot.HitCount > shot.Definition.TargetPenetrationLimit
end

function ShotHitValidator._getNearestContact(self: ShotHitValidator, shot: Shot, enemy: Bounds): number
	return getDistanceAhead(shot, enemy) - getTouchingDistance(shot, enemy).X - self._tolerances.Distance
end

function ShotHitValidator._getFarthestContact(self: ShotHitValidator, shot: Shot, enemy: Bounds): number
	return getDistanceAhead(shot, enemy) + getTouchingDistance(shot, enemy).X + self._tolerances.Distance
end

function ShotHitValidator._getDistanceFlown(self: ShotHitValidator, shot: Shot): number
	local elapsed = self._clock() - shot.FiredAt + self._tolerances.Time
	return shot.Definition.Speed * math.min(elapsed, shot.Definition.Lifetime)
end

function ShotHitValidator._isBehindShooter(self: ShotHitValidator, shot: Shot, enemy: Bounds): boolean
	return self:_getFarthestContact(shot, enemy) < 0
end

function ShotHitValidator._isNotYetReached(self: ShotHitValidator, shot: Shot, enemy: Bounds): boolean
	return self:_getNearestContact(shot, enemy) > self:_getDistanceFlown(shot)
end

function ShotHitValidator._isOffShotLine(self: ShotHitValidator, shot: Shot, enemy: Bounds): boolean
	local heightDifference = math.abs(enemy.Center.Y - shot.Origin.Y)
	return heightDifference > getTouchingDistance(shot, enemy).Y + self._tolerances.Distance
end

function ShotHitValidator._isOutOfReach(self: ShotHitValidator, shot: Shot, enemy: Bounds): boolean
	return self:_isBehindShooter(shot, enemy)
		or self:_isNotYetReached(shot, enemy)
		or self:_isOffShotLine(shot, enemy)
end

function ShotHitValidator._isBehindWall(self: ShotHitValidator, shot: Shot, enemy: Bounds): boolean
	local contactDistance = math.max(0, self:_getNearestContact(shot, enemy))
	local contactX = shot.Origin.X + shot.Direction.X * contactDistance
	local contactPoint = Vector2.new(contactX, shot.Origin.Y)
	return self._walls:FindFractionToWall(shot.Origin, contactPoint) ~= nil
end

function ShotHitValidator._judgePath(self: ShotHitValidator, shot: Shot, enemy: Bounds): ShotValidationVerdict
	if self:_isOutOfReach(shot, enemy) then
		return ShotValidationVerdict.OutOfReach :: ShotValidationVerdict
	end

	if self:_isBehindWall(shot, enemy) then
		return ShotValidationVerdict.BehindWall :: ShotValidationVerdict
	end

	return ShotValidationVerdict.Accepted :: ShotValidationVerdict
end

function ShotHitValidator._judgeHit(
	self: ShotHitValidator,
	shot: Shot,
	enemyId: number,
	enemy: Bounds
): ShotValidationVerdict
	if hasAlreadyHit(shot, enemyId) then
		return ShotValidationVerdict.AlreadyHit :: ShotValidationVerdict
	end

	if isUsedUp(shot) then
		return ShotValidationVerdict.ShotUsedUp :: ShotValidationVerdict
	end

	return self:_judgePath(shot, enemy)
end

function ShotHitValidator.JudgeClaim(self: ShotHitValidator, claim: ShotValidationClaim): ShotValidationVerdict
	local shot = claim.Shot
	if not shot then
		return ShotValidationVerdict.UnknownShot :: ShotValidationVerdict
	end

	local enemyBounds = claim.EnemyBounds
	if not enemyBounds then
		return ShotValidationVerdict.UnknownEnemy :: ShotValidationVerdict
	end

	return self:_judgeHit(shot, claim.EnemyId, enemyBounds)
end

return ShotHitValidator
