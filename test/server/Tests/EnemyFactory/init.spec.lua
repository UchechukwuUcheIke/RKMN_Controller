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
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local EnemyMovementType = require(CombatFolder.Enemy.EnemyMovementType)
local EnemyTypeIDs = require(CombatFolder.Enemy.EnemyTypeIDs)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local EnemyFolder = ServerScriptService.Server.Gameplay.Enemy
local EnemyFactory = require(EnemyFolder.EnemyFactory)
local EnemyIdMint = require(EnemyFolder.EnemyIdMint)
local EnemyRegistry = require(EnemyFolder.EnemyRegistry)
local PlayerPositionStore = require(ServerScriptService.Server.Gameplay.Player.PlayerPositionStore)

const FIRST_ID = -1000
const IDLE = "Idle"
const ENEMY_TYPE = EnemyTypeIDs.Dummy
const TYPE_WITHOUT_STATES = "NoStates"
const MAX_HEALTH = 2
const POSITION = Vector3.new(10, 5, 0)

local hurtboxes
local enemyRegistry
local factory
local definition
local models
local runningControllers

local function makeModel()
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Position = POSITION
	root.Parent = model
	model.PrimaryPart = root
	table.insert(models, model)
	return model
end

beforeEach(function()
	models = {}
	runningControllers = {}
	local simulation = {
		Register = function(_, controller)
			table.insert(runningControllers, controller)
		end,
		Unregister = function(_, controller)
			table.remove(runningControllers, table.find(runningControllers, controller))
		end,
	}
	definition = EnemyDefinition.new({
		Type = ENEMY_TYPE,
		MaxHealth = MAX_HEALTH,
		ContactDamage = 1,
		Movement = EnemyMovementType.Grounded,
	})
	hurtboxes = HurtboxRegistry.new()
	enemyRegistry = EnemyRegistry.new()
	factory = EnemyFactory.new({
		Definitions = EnemyDefinitionRegistry.new({ definition }),
		HurtboxRegistry = hurtboxes,
		IdMint = EnemyIdMint.new(FIRST_ID),
		PlayerPositionStore = PlayerPositionStore.new(),
		Registry = enemyRegistry,
		Simulation = simulation,
		World = workspace,
	})
end)

afterEach(function()
	for _, model in models do
		model:Destroy()
	end
	for _, enemy in enemyRegistry:Snapshot() do
		enemy:Destroy()
	end
end)

describe("EnemyFactory:BuildEnemy", function()
	it("builds an enemy of the definition's type and health", function()
		local enemy = factory:BuildEnemy(makeModel(), definition)

		expect(enemy.Type).toBe(ENEMY_TYPE)
		expect(enemy.Team).toBe(Team.Enemy)
		expect(enemy.Health.Max).toBe(MAX_HEALTH)
	end)

	it("gives each enemy its own id", function()
		local first = factory:BuildEnemy(makeModel(), definition)
		local second = factory:BuildEnemy(makeModel(), definition)

		expect(first.Id).toBe(FIRST_ID)
		expect(second.Id).never.toBe(first.Id)
	end)

	it("registers the enemy so it can be found by id", function()
		local enemy = factory:BuildEnemy(makeModel(), definition)

		expect(enemyRegistry:FindById(enemy.Id)).toBe(enemy)
	end)

	it("marks the model so clients can find the enemy and its type", function()
		local model = makeModel()
		local enemy = factory:BuildEnemy(model, definition)

		expect(model:GetAttribute(EnemyMarkers.IdAttribute)).toBe(enemy.Id)
		expect(model:GetAttribute(EnemyMarkers.TypeAttribute)).toBe(ENEMY_TYPE)
		expect(model:HasTag(EnemyMarkers.Tag)).toBe(true)
	end)

	it("makes the model something the player can pass through", function()
		local model = makeModel()
		factory:BuildEnemy(model, definition)

		local root = model.PrimaryPart
		expect(root.CanCollide).toBe(false)
		expect(root.CanQuery).toBe(false)
		expect(root.Anchored).toBe(true)
	end)

	it("runs the enemy in the simulation, starting in its initial state", function()
		factory:BuildEnemy(makeModel(), definition)

		expect(#runningControllers).toBe(1)
		expect(runningControllers[1].StateMachine.CurrentStateId).toBe(IDLE)
	end)

	it("remembers where the enemy spawned for its states", function()
		factory:BuildEnemy(makeModel(), definition)

		expect(runningControllers[1].StateMachine.Context.SpawnPosition).toEqual(POSITION)
	end)

	it("gives a grounded enemy a collision query", function()
		factory:BuildEnemy(makeModel(), definition)

		expect(runningControllers[1].CollisionQuery).never.toBeNil()
	end)

	it("gives a flying enemy no collision query", function()
		local flyingDefinition = EnemyDefinition.new({
			Type = ENEMY_TYPE,
			MaxHealth = MAX_HEALTH,
			ContactDamage = 1,
			Movement = EnemyMovementType.Flying,
		})

		factory:BuildEnemy(makeModel(), flyingDefinition)

		expect(runningControllers[1].CollisionQuery).toBeNil()
	end)

	it("refuses an enemy type that has no state set", function()
		local definitionWithoutStates = EnemyDefinition.new({ Type = TYPE_WITHOUT_STATES, MaxHealth = 1, ContactDamage = 1, Movement = EnemyMovementType.Grounded })

		expect(function()
			factory:BuildEnemy(makeModel(), definitionWithoutStates)
		end).toThrow()
	end)

	it("refuses a model with no PrimaryPart", function()
		local model = Instance.new("Model")
		table.insert(models, model)

		expect(function()
			factory:BuildEnemy(model, definition)
		end).toThrow()
	end)
end)

describe("EnemyFactory:BuildEnemyAt", function()
	it("builds an enemy of the requested type", function()
		local enemy = factory:BuildEnemyAt(ENEMY_TYPE, POSITION)

		expect(enemy.Type).toBe(ENEMY_TYPE)
		expect(enemy.Health.Max).toBe(MAX_HEALTH)
		expect(enemyRegistry:FindById(enemy.Id)).toBe(enemy)
	end)

	it("places the enemy's model at the position, in the world", function()
		local enemy = factory:BuildEnemyAt(ENEMY_TYPE, POSITION)

		expect(enemy:GetPosition()).toBe(POSITION)
		expect(workspace:FindFirstChild(ENEMY_TYPE)).never.toBeNil()
	end)

	it("refuses an enemy type with no definition", function()
		expect(function()
			factory:BuildEnemyAt(TYPE_WITHOUT_STATES, POSITION)
		end).toThrow()
	end)
end)
