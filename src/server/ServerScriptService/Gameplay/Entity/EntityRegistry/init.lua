--!strict
local Entity = require(script.Parent.Entity)

type Entity = Entity.Entity

local EntityRegistry = {}
EntityRegistry.__index = EntityRegistry

type EntityRegistryData = {
	_entitiesById: { [number]: Entity },
}

type EntityRegistryPrototype = typeof(EntityRegistry)

export type EntityRegistry = typeof(setmetatable(
	{} :: EntityRegistryData,
	{} :: EntityRegistryPrototype
))

function EntityRegistry.new(): EntityRegistry
	local data: EntityRegistryData = {
		_entitiesById = {},
	}

	return setmetatable(data, EntityRegistry)
end

function EntityRegistry.Register(self: EntityRegistry, entity: Entity): ()
	assert(not self._entitiesById[entity.Id], `Entity {entity.Id} is already registered`)
	self._entitiesById[entity.Id] = entity
end

function EntityRegistry.Unregister(self: EntityRegistry, entity: Entity): ()
	if self._entitiesById[entity.Id] == entity then
		self._entitiesById[entity.Id] = nil
	end
end

function EntityRegistry.ListEntities(self: EntityRegistry): { Entity }
	local entities = {}
	local tableInsert = table.insert
	for _, entity in self._entitiesById do
		tableInsert(entities, entity)
	end

	return entities
end

function EntityRegistry.FindById(self: EntityRegistry, entityId: number): Entity?
	return self._entitiesById[entityId]
end

return EntityRegistry
