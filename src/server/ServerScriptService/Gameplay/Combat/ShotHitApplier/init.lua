--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DamagePayload = require(CombatFolder.Data.DamagePayload)
local Hurtbox = require(CombatFolder.Hurtbox.Hurtbox)
local Team = require(CombatFolder.Data.Team)
local Shot = require(script.Parent.Data.Shot)
local ShotHitValidator = require(script.Parent.ShotHitValidator)
local ShotRegistry = require(script.Parent.ShotRegistry)
local ShotValidationClaim = require(script.Parent.Data.ShotValidationClaim)
local ShotValidationVerdict = require(script.Parent.Data.ShotValidationVerdict)

type Hurtbox = Hurtbox.Hurtbox
type Shot = Shot.Shot
type ShotHitValidator = ShotHitValidator.ShotHitValidator
type ShotRegistry = ShotRegistry.ShotRegistry
type ShotValidationVerdict = ShotValidationVerdict.ShotValidationVerdict
type EnemyHurtboxFinder = (enemyId: number) -> Hurtbox?
type Team = Team.Team

local ShotHitApplier = {}
ShotHitApplier.__index = ShotHitApplier

type ShotHitApplierData = {
	_shotRegistry: ShotRegistry,
	_shotHitValidator: ShotHitValidator,
	_findEnemyHurtbox: EnemyHurtboxFinder,
}

type ShotHitApplierPrototype = typeof(ShotHitApplier)

export type ShotHitApplier = typeof(setmetatable(
	{} :: ShotHitApplierData,
	{} :: ShotHitApplierPrototype
))

function ShotHitApplier.new(
	shotRegistry: ShotRegistry,
	shotHitValidator: ShotHitValidator,
	findEnemyHurtbox: EnemyHurtboxFinder
): ShotHitApplier
	local data: ShotHitApplierData = {
		_shotRegistry = shotRegistry,
		_shotHitValidator = shotHitValidator,
		_findEnemyHurtbox = findEnemyHurtbox,
	}

	return setmetatable(data, ShotHitApplier)
end

function ShotHitApplier._damage(
	self: ShotHitApplier,
	player: Player,
	shot: Shot,
	enemyId: number,
	hurtbox: Hurtbox
): ()
	local damage =
		DamagePayload.fromTemplate(shot.Definition.Damage, player.UserId, Team.Player :: Team, shot.Direction)
	self._shotRegistry:RecordHit(player, shot.ShotId, enemyId)
	hurtbox.Receive(damage)
end

function ShotHitApplier.ApplyHit(
	self: ShotHitApplier,
	player: Player,
	shotId: number,
	enemyId: number
): ShotValidationVerdict
	local shot = self._shotRegistry:FindShotByPlayerAndShotId(player, shotId)
	local hurtbox: Hurtbox? = self._findEnemyHurtbox(enemyId)
	local enemyBounds = if hurtbox then hurtbox:GetBounds() else nil
	local claim = ShotValidationClaim.new(shot, enemyId, enemyBounds)
	local verdict = self._shotHitValidator:JudgeClaim(claim)

	if verdict == ShotValidationVerdict.Accepted then
		self:_damage(player, shot :: Shot, enemyId, hurtbox :: Hurtbox)
	end

	return verdict :: ShotValidationVerdict
end

return ShotHitApplier
