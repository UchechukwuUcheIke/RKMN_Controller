--!strict
local Enemy = require(script.Parent.Enemy)

type Enemy = Enemy.Enemy

local EnemyRegistry = {}
EnemyRegistry.__index = EnemyRegistry

type EnemyRegistryData = {
	_enemiesById: { [number]: Enemy },
}

type EnemyRegistryPrototype = typeof(EnemyRegistry)

export type EnemyRegistry = typeof(setmetatable(
	{} :: EnemyRegistryData,
	{} :: EnemyRegistryPrototype
))

function EnemyRegistry.new(): EnemyRegistry
	local data: EnemyRegistryData = {
		_enemiesById = {},
	}

	return setmetatable(data, EnemyRegistry)
end

function EnemyRegistry.Register(self: EnemyRegistry, enemy: Enemy): ()
	assert(not self._enemiesById[enemy.Id], `Enemy {enemy.Id} is already registered`)
	self._enemiesById[enemy.Id] = enemy
end

function EnemyRegistry.Unregister(self: EnemyRegistry, enemy: Enemy): ()
	if self._enemiesById[enemy.Id] == enemy then
		self._enemiesById[enemy.Id] = nil
	end
end

function EnemyRegistry.Snapshot(self: EnemyRegistry): { [number]: Enemy }
	return table.clone(self._enemiesById)
end

function EnemyRegistry.FindById(self: EnemyRegistry, enemyId: number): Enemy?
	return self._enemiesById[enemyId]
end

return EnemyRegistry
