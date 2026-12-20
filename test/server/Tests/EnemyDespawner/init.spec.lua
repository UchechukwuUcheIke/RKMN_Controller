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
local Enemy = require(GameplayFolder.Enemy.Enemy)
local EnemyRegistry = require(GameplayFolder.Enemy.EnemyRegistry)

const FIRST_ID = -1000
const SECOND_ID = -1001
const POSITION = Vector3.new(10, 5, 0)
const STEP = 0.1
const MAX_HEALTH = 2

local hurtboxes
local enemyRegistry
local despawner
local enemy
local models
local simulation
local controllersByEnemy
local destroyedControllers
local enemiesToDespawn

local function makeEnemy(id)
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Position = POSITION
	root.Parent = model
	model.PrimaryPart = root
	model.Parent = workspace
	table.insert(models, model)

	local newEnemy = Enemy.new({
		Id = id,
		Team = Team.Enemy,
		Type = EnemyTypeIDs.Dummy,
		Model = model,
		MaxHealth = MAX_HEALTH,
		HurtboxRegistry = hurtboxes,
	})
	enemyRegistry:Register(newEnemy)
	return newEnemy
end

local function hurtboxesInReach()
	return hurtboxes:Query(Bounds.new(Vector2.new(POSITION.X, POSITION.Y), Vector2.new(1, 1)), Team.Player)
end

local function runInSimulation(runningEnemy)
	local controller = {
		Enemy = runningEnemy,
		Destroy = function(self)
			table.insert(destroyedControllers, self)
		end,
	}
	controllersByEnemy[runningEnemy] = controller
	return controller
end

beforeEach(function()
	models = {}
	controllersByEnemy = {}
	destroyedControllers = {}
	enemiesToDespawn = {}
	simulation = {
		FindControllerFor = function(_, runningEnemy)
			return controllersByEnemy[runningEnemy]
		end,
		Unregister = function(_, controller)
			controllersByEnemy[controller.Enemy] = nil
		end,
	}
	local policy = {
		ShouldDespawn = function(_, candidate)
			return enemiesToDespawn[candidate] == true
		end,
	}
	hurtboxes = HurtboxRegistry.new()
	enemyRegistry = EnemyRegistry.new()
	despawner = EnemyDespawner.new({ EnemyDespawnPolicy = policy, EnemyRegistry = enemyRegistry, EnemySimulation = simulation })
	enemy = makeEnemy(FIRST_ID)
end)

afterEach(function()
	for _, model in models do
		model:Destroy()
	end
end)

describe("EnemyDespawner:Despawn", function()
	it("unregisters the enemy so it can no longer be found", function()
		despawner:Despawn(enemy)

		expect(enemyRegistry:FindById(enemy.Id)).toBeNil()
	end)

	it("stops simulating the enemy and destroys its controller", function()
		local controller = runInSimulation(enemy)

		despawner:Despawn(enemy)

		expect(simulation:FindControllerFor(enemy)).toBeNil()
		expect(destroyedControllers).toEqual({ controller })
	end)

	it("removes the enemy's model and hurtbox", function()
		despawner:Despawn(enemy)

		expect(models[1].Parent).toBeNil()
		expect(#hurtboxesInReach()).toBe(0)
	end)

	it("still removes an enemy that has no controller", function()
		despawner:Despawn(enemy)

		expect(destroyedControllers).toEqual({})
		expect(models[1].Parent).toBeNil()
	end)

	it("can despawn the same enemy twice", function()
		despawner:Despawn(enemy)

		expect(function()
			despawner:Despawn(enemy)
		end).never.toThrow()
	end)
end)

describe("EnemyDespawner:Step", function()
	it("despawns an enemy the policy says to despawn", function()
		enemiesToDespawn[enemy] = true

		despawner:Step(STEP)

		expect(enemyRegistry:FindById(enemy.Id)).toBeNil()
	end)

	it("leaves a living enemy the policy wants kept", function()
		despawner:Step(STEP)

		expect(enemyRegistry:FindById(enemy.Id)).toBe(enemy)
	end)

	it("despawns a dead enemy even though the policy would keep it", function()
		runInSimulation(enemy)
		enemy.Health:TakeDamage(MAX_HEALTH)

		despawner:Step(STEP)

		expect(enemyRegistry:FindById(enemy.Id)).toBeNil()
		expect(simulation:FindControllerFor(enemy)).toBeNil()
	end)

	it("despawns only the enemies that should go", function()
		local kept = makeEnemy(SECOND_ID)
		enemiesToDespawn[enemy] = true

		despawner:Step(STEP)

		expect(enemyRegistry:FindById(enemy.Id)).toBeNil()
		expect(enemyRegistry:FindById(kept.Id)).toBe(kept)
	end)
end)
