--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DataFolder = CombatFolder.Data
local HitboxFolder = CombatFolder.Hitbox
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local DamageTemplate = require(DataFolder.DamageTemplate)
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local EnemyMarkers = require(DataFolder.EnemyMarkers)
local HitboxRegistry = require(HitboxFolder.HitboxRegistry)
local ModelHitbox = require(HitboxFolder.ModelHitbox)
local Team = require(DataFolder.Team)

type EnemyDefinitionRegistry = EnemyDefinitionRegistry.EnemyDefinitionRegistry
type HitboxRegistry = HitboxRegistry.HitboxRegistry
type ModelHitbox = ModelHitbox.ModelHitbox

local EnemyContactHitboxTracker = {}
EnemyContactHitboxTracker.__index = EnemyContactHitboxTracker

type EnemyContactHitboxTrackerData = {
	_hitboxRegistry: HitboxRegistry,
	_definitions: EnemyDefinitionRegistry,
	_hitboxesByModel: { [Model]: ModelHitbox },
}

type EnemyContactHitboxTrackerPrototype = typeof(EnemyContactHitboxTracker)

export type EnemyContactHitboxTracker = typeof(setmetatable(
	{} :: EnemyContactHitboxTrackerData,
	{} :: EnemyContactHitboxTrackerPrototype
))

function EnemyContactHitboxTracker.new(
	hitboxRegistry: HitboxRegistry,
	definitions: EnemyDefinitionRegistry
): EnemyContactHitboxTracker
	local data: EnemyContactHitboxTrackerData = {
		_hitboxRegistry = hitboxRegistry,
		_definitions = definitions,
		_hitboxesByModel = {},
	}

	return setmetatable(data, EnemyContactHitboxTracker)
end

function EnemyContactHitboxTracker.Track(self: EnemyContactHitboxTracker, model: Model): ()
	if self._hitboxesByModel[model] then
		return
	end

	local enemyId = model:GetAttribute(EnemyMarkers.IdAttribute) :: number?
	assert(enemyId, `Enemy model {model.Name} has no {EnemyMarkers.IdAttribute} attribute`)
	local enemyType = model:GetAttribute(EnemyMarkers.TypeAttribute) :: string?
	assert(enemyType, `Enemy model {model.Name} has no {EnemyMarkers.TypeAttribute} attribute`)
	local definition = self._definitions:GetDefinitionForType(enemyType)

	local modelHitbox = ModelHitbox.new(model, {
		OwnerId = enemyId,
		Team = Team.Enemy :: Team.Team,
		Damage = DamageTemplate.new({ Amount = definition.ContactDamage }),
		Direction = Direction.Right,
		HitsRepeatedly = true,
	})
	self._hitboxesByModel[model] = modelHitbox
	self._hitboxRegistry:Register(modelHitbox.Hitbox)
end

function EnemyContactHitboxTracker.Untrack(self: EnemyContactHitboxTracker, model: Model): ()
	local modelHitbox = self._hitboxesByModel[model]
	if not modelHitbox then
		return
	end

	self._hitboxesByModel[model] = nil
	self._hitboxRegistry:Unregister(modelHitbox.Hitbox)
end

function EnemyContactHitboxTracker.UpdateHitboxes(self: EnemyContactHitboxTracker): ()
	for _, modelHitbox in self._hitboxesByModel do
		modelHitbox:Update()
	end
end

return EnemyContactHitboxTracker
