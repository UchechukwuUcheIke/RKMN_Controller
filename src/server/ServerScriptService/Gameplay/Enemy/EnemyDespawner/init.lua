--!strict
local Entity = require(script.Parent.Parent.Entity.Entity)
local EntityRegistry = require(script.Parent.Parent.Entity.EntityRegistry)
local EnemyDespawnPolicy = require(script.Parent.EnemyDespawnPolicy)
local EnemySimulation = require(script.Parent.EnemySimulation)

type EnemyDespawnPolicy = EnemyDespawnPolicy.EnemyDespawnPolicy
type Entity = Entity.Entity
type EntityRegistry = EntityRegistry.EntityRegistry
type EnemySimulation = EnemySimulation.EnemySimulation

local EnemyDespawner = {}
EnemyDespawner.__index = EnemyDespawner

export type EnemyDespawnerDependencies = {
	EnemyDespawnPolicy: EnemyDespawnPolicy,
	EntityRegistry: EntityRegistry,
	EnemySimulation: EnemySimulation,
}

type EnemyDespawnerData = EnemyDespawnerDependencies

type EnemyDespawnerPrototype = typeof(EnemyDespawner)

export type EnemyDespawner = typeof(setmetatable(
	{} :: EnemyDespawnerData,
	{} :: EnemyDespawnerPrototype
))

function EnemyDespawner.new(dependencies: EnemyDespawnerDependencies): EnemyDespawner
	local data: EnemyDespawnerData = {
		EnemyDespawnPolicy = dependencies.EnemyDespawnPolicy,
		EntityRegistry = dependencies.EntityRegistry,
		EnemySimulation = dependencies.EnemySimulation,
	}

	return setmetatable(data, EnemyDespawner)
end

function EnemyDespawner._stopSimulating(self: EnemyDespawner, entity: Entity): ()
	local controller = self.EnemySimulation:FindControllerFor(entity)
	if not controller then
		return
	end

	self.EnemySimulation:Unregister(controller)
	controller:Destroy()
end

function EnemyDespawner._isNoLongerWanted(self: EnemyDespawner, entity: Entity): boolean
	return entity.Health:IsDepleted() or self.EnemyDespawnPolicy:ShouldDespawn(entity)
end

function EnemyDespawner.Step(self: EnemyDespawner, _dt: number): ()
	for _, entity in self.EntityRegistry:ListEntities() do
		if self:_isNoLongerWanted(entity) then
			self:Despawn(entity)
		end
	end
end

function EnemyDespawner.Despawn(self: EnemyDespawner, entity: Entity): ()
	self.EntityRegistry:Unregister(entity)
	self:_stopSimulating(entity)
	entity:Destroy()
end

return EnemyDespawner
