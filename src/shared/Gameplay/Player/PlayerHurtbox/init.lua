--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DataFolder = CombatFolder.Data
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local HurtboxFolder = CombatFolder.Hurtbox
local DamagePayload = require(DataFolder.DamagePayload)
local Health = require(CombatFolder.Health)
local HitResult = require(HurtboxFolder.HitResult)
local HurtboxRegistry = require(HurtboxFolder.HurtboxRegistry)
local ModelHurtbox = require(HurtboxFolder.ModelHurtbox)
local Team = require(DataFolder.Team)

type DamagePayload = DamagePayload.DamagePayload
type Health = Health.Health
type HitResult = HitResult.HitResult
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type ModelHurtbox = ModelHurtbox.ModelHurtbox
type Signal = typeof(Signal.new())

local PlayerHurtbox = {}
PlayerHurtbox.__index = PlayerHurtbox

PlayerHurtbox.InvincibilitySeconds = 1

type PlayerHurtboxData = {
	Hurt: Signal,

	_health: Health,
	_hurtboxRegistry: HurtboxRegistry,
	_modelHurtbox: ModelHurtbox,
	_invincibleSecondsLeft: number,
}

type PlayerHurtboxPrototype = typeof(PlayerHurtbox)

export type PlayerHurtbox = typeof(setmetatable(
	{} :: PlayerHurtboxData,
	{} :: PlayerHurtboxPrototype
))

function PlayerHurtbox.new(
	character: Model,
	ownerId: number,
	health: Health,
	hurtboxRegistry: HurtboxRegistry
): PlayerHurtbox
	local self: PlayerHurtbox

	local modelHurtbox = ModelHurtbox.new(character, {
		OwnerId = ownerId,
		Team = Team.Player :: Team.Team,
		Receive = function(damage: DamagePayload): HitResult
			return self:_receive(damage)
		end,
	})

	local data: PlayerHurtboxData = {
		Hurt = Signal.new(),
		_health = health,
		_hurtboxRegistry = hurtboxRegistry,
		_modelHurtbox = modelHurtbox,
		_invincibleSecondsLeft = 0,
	}

	self = setmetatable(data, PlayerHurtbox)
	hurtboxRegistry:Register(modelHurtbox.Hurtbox)
	return self
end

function PlayerHurtbox._receive(self: PlayerHurtbox, damage: DamagePayload): HitResult
	self._health:TakeDamage(damage.Amount)
	if self._health:IsDepleted() then
		self:_turnOff()
		return HitResult.Killed :: HitResult
	end

	self:_startInvincibility()
	self.Hurt:Fire()
	return HitResult.Applied :: HitResult
end

function PlayerHurtbox._startInvincibility(self: PlayerHurtbox): ()
	self._invincibleSecondsLeft = PlayerHurtbox.InvincibilitySeconds
	self:_turnOff()
end

function PlayerHurtbox._countDownInvincibility(self: PlayerHurtbox, dt: number): ()
	if self._invincibleSecondsLeft <= 0 then
		return
	end

	self._invincibleSecondsLeft -= dt
	if self._invincibleSecondsLeft <= 0 then
		self._modelHurtbox.Hurtbox.Enabled = true
	end
end

function PlayerHurtbox.Step(self: PlayerHurtbox, dt: number): ()
	self._modelHurtbox:Update()
	self:_countDownInvincibility(dt)
end

function PlayerHurtbox.IsInvincible(self: PlayerHurtbox): boolean
	return self._invincibleSecondsLeft > 0
end

function PlayerHurtbox.IsHealthDepleted(self: PlayerHurtbox): boolean
	return self._health:IsDepleted()
end

function PlayerHurtbox._turnOff(self: PlayerHurtbox): ()
	self._modelHurtbox.Hurtbox.Enabled = false
end

function PlayerHurtbox.Disable(self: PlayerHurtbox): ()
	self._invincibleSecondsLeft = 0
	self:_turnOff()
end

function PlayerHurtbox.Revive(self: PlayerHurtbox): ()
	self._health:Refill()
	self._invincibleSecondsLeft = 0

	self._modelHurtbox:Update()
	self._modelHurtbox.Hurtbox.Enabled = true
end

function PlayerHurtbox.Destroy(self: PlayerHurtbox): ()
	self._hurtboxRegistry:Unregister(self._modelHurtbox.Hurtbox)
	self.Hurt:DisconnectAll()
	setmetatable(self :: any, nil)
end

return PlayerHurtbox
