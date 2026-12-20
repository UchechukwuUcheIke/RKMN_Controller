--!strict
local Enemy = require(script.Parent.Enemy)
local EnemyRegistry = require(script.Parent.EnemyRegistry)
local EnemyDespawnPolicy = require(script.Parent.EnemyDespawnPolicy)
local EnemySimulation = require(script.Parent.EnemySimulation)

type EnemyDespawnPolicy = EnemyDespawnPolicy.EnemyDespawnPolicy
type Enemy = Enemy.Enemy
type EnemyRegistry = EnemyRegistry.EnemyRegistry
type EnemySimulation = EnemySimulation.EnemySimulation

local EnemyDespawner = {}
EnemyDespawner.__index = EnemyDespawner

export type EnemyDespawnerDependencies = {
	EnemyDespawnPolicy: EnemyDespawnPolicy,
	EnemyRegistry: EnemyRegistry,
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
		EnemyRegistry = dependencies.EnemyRegistry,
		EnemySimulation = dependencies.EnemySimulation,
	}

	return setmetatable(data, EnemyDespawner)
end

function EnemyDespawner._stopSimulating(self: EnemyDespawner, enemy: Enemy): ()
	local controller = self.EnemySimulation:FindControllerFor(enemy)
	if not controller then
		return
	end

	self.EnemySimulation:Unregister(controller)
	controller:Destroy()
end

function EnemyDespawner._isNoLongerWanted(self: EnemyDespawner, enemy: Enemy): boolean
	return enemy.Health:IsDepleted() or self.EnemyDespawnPolicy:ShouldDespawn(enemy)
end

function EnemyDespawner.Step(self: EnemyDespawner, _dt: number): ()
	for _, enemy in self.EnemyRegistry:Snapshot() do
		if self:_isNoLongerWanted(enemy) then
			self:Despawn(enemy)
		end
	end
end

function EnemyDespawner.Despawn(self: EnemyDespawner, enemy: Enemy): ()
	self.EnemyRegistry:Unregister(enemy)
	self:_stopSimulating(enemy)
	enemy:Destroy()
end

return EnemyDespawner
