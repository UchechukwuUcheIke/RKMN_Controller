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
local DamagePayload = require(CombatFolder.Data.DamagePayload)
local DamageTemplate = require(CombatFolder.Data.DamageTemplate)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local Team = require(CombatFolder.Data.Team)
local EntityFolder = ServerScriptService.Server.Gameplay.Entity
local EnemyFactory = require(EntityFolder.EnemyFactory)
local EntityIdMint = require(EntityFolder.EntityIdMint)
local EntityRegistry = require(EntityFolder.EntityRegistry)

const FIRST_ID = -1000
const ENEMY_TYPE = "TestEnemy"
const MAX_HEALTH = 2
const POSITION = Vector3.new(10, 5, 0)

local hurtboxes
local entityRegistry
local factory
local definition
local models

local function makeModel()
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Position = POSITION
	root.Parent = model
	model.PrimaryPart = root
	table.insert(models, model)
	return model
end

local function hurtboxesInReach()
	return hurtboxes:Query(Bounds.new(Vector2.new(POSITION.X, POSITION.Y), Vector2.new(1, 1)), Team.Player)
end

local function lethalDamage()
	local template = DamageTemplate.new({ Amount = MAX_HEALTH })
	return DamagePayload.fromTemplate(template, 1, Team.Player, Direction.Right)
end

beforeEach(function()
	models = {}
	hurtboxes = HurtboxRegistry.new()
	entityRegistry = EntityRegistry.new()
	factory = EnemyFactory.new({
		HurtboxRegistry = hurtboxes,
		IdMint = EntityIdMint.new(FIRST_ID),
		Registry = entityRegistry,
	})
	definition = EnemyDefinition.new({ Type = ENEMY_TYPE, MaxHealth = MAX_HEALTH, ContactDamage = 1 })
end)

afterEach(function()
	for _, model in models do
		model:Destroy()
	end
end)

describe("EnemyFactory:BuildEnemy", function()
	it("builds an enemy of the definition's type and health", function()
		local entity = factory:BuildEnemy(makeModel(), definition)

		expect(entity.Type).toBe(ENEMY_TYPE)
		expect(entity.Team).toBe(Team.Enemy)
		expect(entity.Health.Max).toBe(MAX_HEALTH)
	end)

	it("gives each enemy its own id", function()
		local first = factory:BuildEnemy(makeModel(), definition)
		local second = factory:BuildEnemy(makeModel(), definition)

		expect(first.Id).toBe(FIRST_ID)
		expect(second.Id).never.toBe(first.Id)
	end)

	it("registers the enemy so it can be found by id", function()
		local entity = factory:BuildEnemy(makeModel(), definition)

		expect(entityRegistry:FindById(entity.Id)).toBe(entity)
	end)

	it("marks the model so clients can find the enemy and its type", function()
		local model = makeModel()
		local entity = factory:BuildEnemy(model, definition)

		expect(model:GetAttribute(EnemyMarkers.IdAttribute)).toBe(entity.Id)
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

	it("unregisters the enemy when it dies", function()
		local entity = factory:BuildEnemy(makeModel(), definition)

		hurtboxesInReach()[1].Receive(lethalDamage())

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
	end)
end)

describe("EnemyFactory:DestroyEntity", function()
	it("unregisters the enemy and removes its model and hurtbox", function()
		local model = makeModel()
		local entity = factory:BuildEnemy(model, definition)

		factory:DestroyEntity(entity)

		expect(entityRegistry:FindById(entity.Id)).toBeNil()
		expect(model.Parent).toBeNil()
		expect(#hurtboxesInReach()).toBe(0)
	end)
end)
