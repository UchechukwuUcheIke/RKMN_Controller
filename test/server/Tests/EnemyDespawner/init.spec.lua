--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Bounds = require(CombatFolder.Data.Bounds)
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local GameplayFolder = ServerScriptService.Server.Gameplay
local EnemyDespawner = require(GameplayFolder.Enemy.EnemyDespawner)
local Entity = require(GameplayFolder.Entity.Entity)
local EntityRegistry = require(GameplayFolder.Entity.EntityRegistry)

const FIRST_ID = -1000
const SECOND_ID = -1001
const POSITION = Vector3.new(10, 5, 0)
const STEP = 0.1
const MAX_HEALTH = 2

local hurtboxes
local entityRegistry
local despawner
local entity
local models
local simulation
local controllersByEntity
local destroyedControllers
local entitiesToDespawn

local function makeEntity(id)
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Position = POSITION
	root.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace
	table.insert(models, model)

	local newEntity = Entity.new({
		Id = id,
		Team = Team.Enemy,
		Type = EnemyTypeIDs.Dummy,
		Model = model,
		MaxHealth = MAX_HEALTH,
		HurtboxRegistry = hurtboxes,
	})
	entityRegistry:Register(newEntity)
	return newEntity
end

local function hurtboxesInReach()
	return hurtboxes:Query(Bounds.new(Vector2.new(POSITION.X, POSITION.Y), Vector2.new(1, 1)), Team.Player)
end

local function runInSimulation(runningEntity)
	local controller = {
		Entity = runningEntity,
		Destroy = function(self)
			table.insert(destroyedControllers, self)
		end,
	}
	controllersByEntity[runningEntity] = controller
	return controller
end

beforeEach(function()
	models = {}
	controllersByEntity = {}
	destroyedControllers = {}
	entitiesToDespawn = {}
	simulation = {
		FindControllerFor = function(_, runningEntity)
			return controllersByEntity[runningEntity]
		end,
		Unregister = function(_, controller)
			controllersByEntity[controller.Entity] = nil
		end,
	}
	local policy = {
		ShouldDespawn = function(_, candidate)
			return entitiesToDespawn[candidate] == true
		end,
	}
	hurtboxes = HurtboxRegistry.new()
	entityRegistry = EntityRegistry.new()
	despawner = EnemyDespawner.new({ Policy = policy, Registry = entityRegistry, Simulation = simulation })
	entity = makeEntity(FIRST_ID)
end)

afterEach(function()
	for _, model in models do
		model:Destroy()
	end
end)

describe("EnemyDespawner:Despawn", function()
	it("unregisters the enemy so it can no longer be found", function()
		despawner:Despawn(entity)

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
	end)

	it("stops simulating the enemy and destroys its controller", function()
		local controller = runInSimulation(entity)

		despawner:Despawn(entity)

		expect(simulation:FindControllerFor(entity)).toBeNil()
		expect(destroyedControllers).toEqual({ controller })
	end)

	it("removes the enemy's model and hurtbox", function()
		despawner:Despawn(entity)

		expect(models[1].Parent).toBeNil()
		expect(#hurtboxesInReach()).toBe(0)
	end)

	it("still removes an enemy that has no controller", function()
		despawner:Despawn(entity)

		expect(destroyedControllers).toEqual({})
		expect(models[1].Parent).toBeNil()
	end)

	it("can despawn the same enemy twice", function()
		despawner:Despawn(entity)

		expect(function()
			despawner:Despawn(entity)
		end).never.toThrow()
	end)
end)

describe("EnemyDespawner:Step", function()
	it("despawns an enemy the policy says to despawn", function()
		entitiesToDespawn[entity] = true

		despawner:Step(STEP)

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
	end)

	it("leaves a living enemy the policy wants kept", function()
		despawner:Step(STEP)

		expect(entityRegistry:FindById(entity.Id)).toBe(entity)
	end)

	it("despawns a dead enemy even though the policy would keep it", function()
		runInSimulation(entity)
		entity.Health:TakeDamage(MAX_HEALTH)

		despawner:Step(STEP)

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
		expect(simulation:FindControllerFor(entity)).toBeNil()
	end)

	it("despawns only the enemies that should go", function()
		local kept = makeEntity(SECOND_ID)
		entitiesToDespawn[entity] = true

		despawner:Step(STEP)

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
		expect(entityRegistry:FindById(kept.Id)).toBe(kept)
	end)
end)
