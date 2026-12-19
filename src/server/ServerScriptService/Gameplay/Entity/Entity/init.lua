--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DataFolder = CombatFolder.Data
local HurtboxFolder = CombatFolder.Hurtbox
local DamagePayload = require(DataFolder.DamagePayload)
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local Health = require(CombatFolder.Health)
local HitResult = require(HurtboxFolder.HitResult)
local Hurtbox = require(HurtboxFolder.Hurtbox)
local HurtboxRegistry = require(HurtboxFolder.HurtboxRegistry)
local ModelHurtbox = require(HurtboxFolder.ModelHurtbox)
local Team = require(DataFolder.Team)

type DamagePayload = DamagePayload.DamagePayload
type EnemyTypeID = EnemyTypeIDs.EnemyTypeID
type Health = Health.Health
type HitResult = HitResult.HitResult
type Hurtbox = Hurtbox.Hurtbox
type ModelHurtbox = ModelHurtbox.ModelHurtbox
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type Signal = typeof(Signal.new())
type Team = Team.Team

local Entity = {}
Entity.__index = Entity

export type EntityConfig = {
	Id: number,
	Team: Team,
	Type: EnemyTypeID,
	Model: Model,
	MaxHealth: number,
	HurtboxRegistry: HurtboxRegistry,
}

type EntityData = {
	Id: number,
	Team: Team,
	Type: EnemyTypeID,
	Health: Health,
	Died: Signal,

	_model: Model,
	_modelHurtbox: ModelHurtbox,
	_hurtbox: Hurtbox,
	_hurtboxRegistry: HurtboxRegistry,
}

type EntityPrototype = typeof(Entity)

export type Entity = typeof(setmetatable(
	{} :: EntityData,
	{} :: EntityPrototype
))

function Entity.new(config: EntityConfig): Entity
	local entity: Entity

	local modelHurtbox = ModelHurtbox.new(config.Model, {
		OwnerId = config.Id,
		Team = config.Team,
		Receive = function(damage: DamagePayload): HitResult
			return entity:_receiveDamage(damage)
		end,
	})

	local data: EntityData = {
		Id = config.Id,
		Team = config.Team,
		Type = config.Type,
		Health = Health.new(config.MaxHealth),
		Died = Signal.new(),

		_model = config.Model,
		_modelHurtbox = modelHurtbox,
		_hurtbox = modelHurtbox.Hurtbox,
		_hurtboxRegistry = config.HurtboxRegistry,
	}

	entity = setmetatable(data, Entity)
	config.HurtboxRegistry:Register(modelHurtbox.Hurtbox)
	return entity
end

function Entity.MoveHurtboxToModel(self: Entity): ()
	self._modelHurtbox:Update()
end

function Entity.GetPosition(self: Entity): Vector3
	return self._model:GetPivot().Position
end

function Entity.GetLivingHurtbox(self: Entity): Hurtbox?
	if self.Health:IsDepleted() then
		return nil
	end

	return self._hurtbox
end

function Entity._receiveDamage(self: Entity, damage: DamagePayload): HitResult
	if self.Health:IsDepleted() then
		return HitResult.Ignored :: HitResult
	end

	self.Health:TakeDamage(damage.Amount)
	if not self.Health:IsDepleted() then
		return HitResult.Applied :: HitResult
	end

	self.Died:Fire(self)
	self:Destroy()
	return HitResult.Killed :: HitResult
end

function Entity.Destroy(self: Entity): ()
	self._hurtboxRegistry:Unregister(self._hurtbox)
	self._model:Destroy()
end

return Entity
