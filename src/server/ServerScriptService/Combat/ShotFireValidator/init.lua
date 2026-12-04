--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Data.Direction)
local ShotAllowance = require(script.Parent.ShotAllowance)
local ShotFireValidationClaim = require(script.Parent.Data.ShotFireValidationClaim)
local ShotFireValidationRules = require(script.Parent.Data.ShotFireValidationRules)
local ShotValidationVerdict = require(script.Parent.Data.ShotValidationVerdict)

type Direction = Direction.Direction
type ShotAllowance = ShotAllowance.ShotAllowance
type ShotFireValidationClaim = ShotFireValidationClaim.ShotFireValidationClaim
type ShotFireValidationRules = ShotFireValidationRules.ShotFireValidationRules
type ShotValidationVerdict = ShotValidationVerdict.ShotValidationVerdict

local ShotFireValidator = {}
ShotFireValidator.__index = ShotFireValidator

type ShotFireValidatorData = {
	_rules: ShotFireValidationRules,
	_clock: () -> number,
	_allowanceByPlayer: { [Player]: ShotAllowance },
}

type ShotFireValidatorPrototype = typeof(ShotFireValidator)

export type ShotFireValidator = typeof(setmetatable(
	{} :: ShotFireValidatorData,
	{} :: ShotFireValidatorPrototype
))

function ShotFireValidator.new(rules: ShotFireValidationRules, clock: (() -> number)?): ShotFireValidator
	local data: ShotFireValidatorData = {
		_rules = rules,
		_clock = clock or os.clock,
		_allowanceByPlayer = {},
	}

	return setmetatable(data, ShotFireValidator)
end

local function isHorizontal(direction: Direction): boolean
	return direction == Direction.Left or direction == Direction.Right
end

function ShotFireValidator._isNearShooter(self: ShotFireValidator, claim: ShotFireValidationClaim): boolean
	local shooterPosition = claim.ShooterPosition
	if not shooterPosition then
		return false
	end

	return (claim.Origin - shooterPosition).Magnitude <= self._rules.MaxOriginDistance
end

function ShotFireValidator._getAllowance(self: ShotFireValidator, player: Player): ShotAllowance
	local allowance: ShotAllowance? = self._allowanceByPlayer[player]
	if not allowance then
		allowance = ShotAllowance.new(self._rules.Allowance, self._rules.Cooldown, self._clock())
		self._allowanceByPlayer[player] = allowance
	end
	assert(allowance)

	return allowance
end

function ShotFireValidator.JudgeShotFire(self: ShotFireValidator, claim: ShotFireValidationClaim): ShotValidationVerdict
	if not isHorizontal(claim.Direction) then
		return ShotValidationVerdict.InvalidDirection :: ShotValidationVerdict
	end

	if claim.IsShotIdInUse then
		return ShotValidationVerdict.DuplicateShot :: ShotValidationVerdict
	end

	if not self:_isNearShooter(claim) then
		return ShotValidationVerdict.TooFarFromShooter :: ShotValidationVerdict
	end

	if not self:_getAllowance(claim.Player):TrySpend(self._clock()) then
		return ShotValidationVerdict.FiredTooSoon :: ShotValidationVerdict
	end

	return ShotValidationVerdict.Accepted :: ShotValidationVerdict
end

function ShotFireValidator.ForgetPlayer(self: ShotFireValidator, player: Player): ()
	self._allowanceByPlayer[player] = nil
end

return ShotFireValidator
