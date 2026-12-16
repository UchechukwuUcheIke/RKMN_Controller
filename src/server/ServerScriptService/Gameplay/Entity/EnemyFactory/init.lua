--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local Entity = require(script.Parent.Entity)
local EntityIdMint = require(script.Parent.EntityIdMint)
local EntityRegistry = require(script.Parent.EntityRegistry)

type EnemyDefinition = EnemyDefinition.EnemyDefinition
type Entity = Entity.Entity
type EntityIdMint = EntityIdMint.EntityIdMint
type EntityRegistry = EntityRegistry.EntityRegistry
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

local EnemyFactory = {}
EnemyFactory.__index = EnemyFactory

export type EnemyFactoryDependencies = {
	HurtboxRegistry: HurtboxRegistry,
	IdMint: EntityIdMint,
	Registry: EntityRegistry,
}

type EnemyFactoryData = EnemyFactoryDependencies

type EnemyFactoryPrototype = typeof(EnemyFactory)

export type EnemyFactory = typeof(setmetatable(
	{} :: EnemyFactoryData,
	{} :: EnemyFactoryPrototype
))

function EnemyFactory.new(dependencies: EnemyFactoryDependencies): EnemyFactory
	local data: EnemyFactoryData = {
		HurtboxRegistry = dependencies.HurtboxRegistry,
		IdMint = dependencies.IdMint,
		Registry = dependencies.Registry,
	}

	return setmetatable(data, EnemyFactory)
end

-- Movement collides with anything it can cast against, so the player must be able to pass through.
local function makePassable(model: Model): ()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
		end
	end
end

local function markForClients(model: Model, entity: Entity): ()
	model:SetAttribute(EnemyMarkers.IdAttribute, entity.Id)
	model:SetAttribute(EnemyMarkers.TypeAttribute, entity.Type)
	model:AddTag(EnemyMarkers.Tag)
end

function EnemyFactory.BuildEnemy(self: EnemyFactory, model: Model, definition: EnemyDefinition): Entity
	makePassable(model)

	local entity = Entity.new({
		Id = self.IdMint:MintId(),
		Team = Team.Enemy :: Team.Team,
		Type = definition.Type,
		Model = model,
		MaxHealth = definition.MaxHealth,
		HurtboxRegistry = self.HurtboxRegistry,
	})

	markForClients(model, entity)
	self.Registry:Register(entity)
	entity.Died:Connect(function()
		self.Registry:Unregister(entity)
	end)

	return entity
end

function EnemyFactory.DestroyEntity(self: EnemyFactory, entity: Entity): ()
	self.Registry:Unregister(entity)
	entity:Destroy()
end

return EnemyFactory
