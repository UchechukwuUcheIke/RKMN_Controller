--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local DamagePayload = require(ReplicatedStorage.Gameplay.Combat.Data.DamagePayload)
local DamageTemplate = require(ReplicatedStorage.Gameplay.Combat.Data.DamageTemplate)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local Entity = require(ServerScriptService.Server.Gameplay.Entity.Entity)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)

local ENTITY_ID = -1000
local ENEMY_TYPE = "TestEnemy"
local MAX_HEALTH = 3
local POSITION = Vector3.new(10, 5, 0)

local registry
local folder
local model
local entity

local function makeModel()
	local newModel = Instance.new("Model")
	local root = Instance.new("Part")
	root.Size = Vector3.new(2, 4, 1)
	root.Position = POSITION
	root.Parent = newModel
	newModel.PrimaryPart = root
	return newModel
end

local function hurtboxesInReach()
	return registry:Query(Bounds.new(Vector2.new(10, 5), Vector2.new(1, 1)), Team.Player)
end

local function damage(amount)
	local template = DamageTemplate.new({ Amount = amount })
	return DamagePayload.fromTemplate(template, 1, Team.Player, Direction.Right)
end

beforeEach(function()
	registry = HurtboxRegistry.new()
	folder = Instance.new("Folder")
	model = makeModel()
	model.Parent = folder
	entity = Entity.new({
		Id = ENTITY_ID,
		Team = Team.Enemy,
		Type = ENEMY_TYPE,
		Model = model,
		MaxHealth = MAX_HEALTH,
		HurtboxRegistry = registry,
	})
end)

describe("Entity.new", function()
	it("registers a hurtbox the size of the model that players can hit", function()
		local hurtboxes = hurtboxesInReach()

		expect(#hurtboxes).toBe(1)
		expect(hurtboxes[1].OwnerId).toBe(ENTITY_ID)
		expect(hurtboxes[1].Team).toBe(Team.Enemy)
		expect(hurtboxes[1]:GetBounds().Size).toEqual(Vector2.new(2, 4))
		expect(hurtboxes[1]:GetBounds().Center).toEqual(Vector2.new(10, 5))
	end)

	it("starts at full health", function()
		expect(entity.Health.Current).toBe(MAX_HEALTH)
	end)

	it("keeps its id, team and type", function()
		expect(entity.Id).toBe(ENTITY_ID)
		expect(entity.Team).toBe(Team.Enemy)
		expect(entity.Type).toBe(ENEMY_TYPE)
	end)
end)

describe("when an Entity is hit", function()
	it("takes the damage and stays while it has health left", function()
		local hurtbox = hurtboxesInReach()[1]

		local result = hurtbox.Receive(damage(1))

		expect(result).toBe(HitResult.Applied)
		expect(entity.Health.Current).toBe(2)
		expect(model.Parent).toBe(folder)
		expect(#hurtboxesInReach()).toBe(1)
	end)

	it("is destroyed by the hit that empties its health", function()
		local hurtbox = hurtboxesInReach()[1]

		hurtbox.Receive(damage(2))
		local result = hurtbox.Receive(damage(1))

		expect(result).toBe(HitResult.Killed)
		expect(model.Parent).toBeNil()
		expect(#hurtboxesInReach()).toBe(0)
	end)

	it("announces its death once, with itself", function()
		local diedEntities = {}
		entity.Died:Connect(function(diedEntity)
			table.insert(diedEntities, diedEntity)
		end)
		local hurtbox = hurtboxesInReach()[1]

		hurtbox.Receive(damage(MAX_HEALTH))
		hurtbox.Receive(damage(1))

		expect(#diedEntities).toBe(1)
		expect(diedEntities[1]).toBe(entity)
	end)

	it("has no living hurtbox once dead", function()
		hurtboxesInReach()[1].Receive(damage(MAX_HEALTH))

		expect(entity:GetLivingHurtbox()).toBeNil()
	end)

	it("ignores hits once it is dead", function()
		local hurtbox = hurtboxesInReach()[1]
		hurtbox.Receive(damage(MAX_HEALTH))

		expect(hurtbox.Receive(damage(1))).toBe(HitResult.Ignored)
	end)
end)

describe("Entity:GetPosition", function()
	it("is where the model is", function()
		expect(entity:GetPosition()).toEqual(POSITION)
	end)

	it("follows the model when it moves", function()
		local movedTo = Vector3.new(30, 5, 0)
		model:PivotTo(CFrame.new(movedTo))

		expect(entity:GetPosition()).toEqual(movedTo)
	end)
end)

describe("Entity:Destroy", function()
	it("removes the hurtbox and the model", function()
		entity:Destroy()

		expect(#hurtboxesInReach()).toBe(0)
		expect(model.Parent).toBeNil()
	end)

	it("is safe to call after the entity has already died", function()
		hurtboxesInReach()[1].Receive(damage(MAX_HEALTH))

		expect(function()
			entity:Destroy()
		end).never.toThrow()
	end)
end)
