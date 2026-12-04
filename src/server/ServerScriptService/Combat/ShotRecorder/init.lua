--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Data.Direction)
local ProjectileDefinition = require(ReplicatedStorage.Combat.Projectile.ProjectileDefinition)
local ShotConfig = require(script.Parent.Data.ShotConfig)
local ShotFireValidationClaim = require(script.Parent.Data.ShotFireValidationClaim)
local ShotFireValidator = require(script.Parent.ShotFireValidator)
local ShotRegistry = require(script.Parent.ShotRegistry)
local ShotValidationVerdict = require(script.Parent.Data.ShotValidationVerdict)

type Direction = Direction.Direction
type ProjectileDefinition = ProjectileDefinition.ProjectileDefinition
type ShotFireValidator = ShotFireValidator.ShotFireValidator
type ShotRegistry = ShotRegistry.ShotRegistry
type ShotValidationVerdict = ShotValidationVerdict.ShotValidationVerdict
type ShooterPositionFinder = (player: Player) -> Vector2?

local ShotRecorder = {}
ShotRecorder.__index = ShotRecorder

type ShotRecorderData = {
	_shotRegistry: ShotRegistry,
	_shotFireValidator: ShotFireValidator,
	_projectileDefinition: ProjectileDefinition,
	_findShooterPosition: ShooterPositionFinder,
}

type ShotRecorderPrototype = typeof(ShotRecorder)

export type ShotRecorder = typeof(setmetatable(
	{} :: ShotRecorderData,
	{} :: ShotRecorderPrototype
))

function ShotRecorder.new(
	shotRegistry: ShotRegistry,
	shotFireValidator: ShotFireValidator,
	projectileDefinition: ProjectileDefinition,
	findShooterPosition: ShooterPositionFinder
): ShotRecorder
	local data: ShotRecorderData = {
		_shotRegistry = shotRegistry,
		_shotFireValidator = shotFireValidator,
		_projectileDefinition = projectileDefinition,
		_findShooterPosition = findShooterPosition,
	}

	return setmetatable(data, ShotRecorder)
end

function ShotRecorder._judgeShotFire(
	self: ShotRecorder,
	player: Player,
	shotId: number,
	origin: Vector2,
	direction: Direction
): ShotValidationVerdict
	local shooterPosition = self._findShooterPosition(player)
	local isShotIdInUse = self._shotRegistry:FindShotByPlayerAndShotId(player, shotId) ~= nil
	local claim = ShotFireValidationClaim.new(player, origin, direction, shooterPosition, isShotIdInUse)

	return self._shotFireValidator:JudgeShotFire(claim)
end

function ShotRecorder.RecordShot(
	self: ShotRecorder,
	player: Player,
	shotId: number,
	origin: Vector2,
	direction: Direction
): ShotValidationVerdict
	local verdict = self:_judgeShotFire(player, shotId, origin, direction)
	if verdict == ShotValidationVerdict.Accepted then
		local shotConfig = ShotConfig.new(shotId, self._projectileDefinition, origin, direction)
		self._shotRegistry:RegisterShot(player, shotConfig)
	end

	return verdict :: ShotValidationVerdict
end

function ShotRecorder.ForgetPlayer(self: ShotRecorder, player: Player): ()
	self._shotRegistry:ForgetPlayer(player)
	self._shotFireValidator:ForgetPlayer(player)
end

return ShotRecorder
