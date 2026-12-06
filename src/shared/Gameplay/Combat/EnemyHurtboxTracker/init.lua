--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DataFolder = CombatFolder.Data
local HurtboxFolder = CombatFolder.Hurtbox
local EnemyMarkers = require(DataFolder.EnemyMarkers)
local HitResult = require(HurtboxFolder.HitResult)
local HurtboxRegistry = require(HurtboxFolder.HurtboxRegistry)
local ModelHurtbox = require(HurtboxFolder.ModelHurtbox)
local Team = require(DataFolder.Team)

type HitResult = HitResult.HitResult
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type ModelHurtbox = ModelHurtbox.ModelHurtbox

local EnemyHurtboxTracker = {}
EnemyHurtboxTracker.__index = EnemyHurtboxTracker

type EnemyHurtboxTrackerData = {
	_hurtboxRegistry: HurtboxRegistry,
	_hurtboxesByModel: { [Model]: ModelHurtbox },
}

type EnemyHurtboxTrackerPrototype = typeof(EnemyHurtboxTracker)

export type EnemyHurtboxTracker = typeof(setmetatable(
	{} :: EnemyHurtboxTrackerData,
	{} :: EnemyHurtboxTrackerPrototype
))

function EnemyHurtboxTracker.new(hurtboxRegistry: HurtboxRegistry): EnemyHurtboxTracker
	local data: EnemyHurtboxTrackerData = {
		_hurtboxRegistry = hurtboxRegistry,
		_hurtboxesByModel = {},
	}

	return setmetatable(data, EnemyHurtboxTracker)
end

-- Damage is decided on the server; here a hit only has to stop the shot.
local function acceptHit(): HitResult
	return HitResult.Applied :: HitResult
end

function EnemyHurtboxTracker.Track(self: EnemyHurtboxTracker, model: Model): ()
	if self._hurtboxesByModel[model] then
		return
	end

	local enemyId = model:GetAttribute(EnemyMarkers.IdAttribute) :: number?
	assert(enemyId, `Enemy model {model.Name} has no {EnemyMarkers.IdAttribute} attribute`)

	local modelHurtbox = ModelHurtbox.new(model, {
		OwnerId = enemyId,
		Team = Team.Enemy :: Team.Team,
		Receive = acceptHit,
	})
	self._hurtboxesByModel[model] = modelHurtbox
	self._hurtboxRegistry:Register(modelHurtbox.Hurtbox)
end

function EnemyHurtboxTracker.Untrack(self: EnemyHurtboxTracker, model: Model): ()
	local modelHurtbox = self._hurtboxesByModel[model]
	if not modelHurtbox then
		return
	end

	self._hurtboxesByModel[model] = nil
	self._hurtboxRegistry:Unregister(modelHurtbox.Hurtbox)
end

function EnemyHurtboxTracker.UpdateHurtboxes(self: EnemyHurtboxTracker): ()
	for _, modelHurtbox in self._hurtboxesByModel do
		modelHurtbox:Update()
	end
end

return EnemyHurtboxTracker
