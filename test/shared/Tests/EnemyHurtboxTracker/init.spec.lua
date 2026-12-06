--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local EnemyHurtboxTracker = require(ReplicatedStorage.Gameplay.Combat.EnemyHurtboxTracker)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)

local ENEMY_ID = -1000

local function makeModel()
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Size = Vector3.new(2, 4, 1)
	root.Position = Vector3.zero
	root.Parent = model
	model.PrimaryPart = root
	model:SetAttribute("EnemyId", ENEMY_ID)
	return model
end

local function setup()
	local registry = HurtboxRegistry.new()
	local tracker = EnemyHurtboxTracker.new(registry)
	local function findAt(x)
		return registry:Query(Bounds.new(Vector2.new(x, 0), Vector2.new(1, 1)), Team.Player)
	end
	return tracker, findAt
end

describe("EnemyHurtboxTracker", function()
	it("registers a hurtbox owned by the enemy's id", function()
		local tracker, findAt = setup()

		tracker:Track(makeModel())

		expect(#findAt(0)).toBe(1)
		expect(findAt(0)[1].OwnerId).toBe(ENEMY_ID)
	end)

	it("registers a model only once", function()
		local tracker, findAt = setup()
		local model = makeModel()

		tracker:Track(model)
		tracker:Track(model)

		expect(#findAt(0)).toBe(1)
	end)

	it("moves the hurtbox with the model", function()
		local tracker, findAt = setup()
		local model = makeModel()
		tracker:Track(model)

		model.PrimaryPart.Position = Vector3.new(20, 0, 0)
		tracker:UpdateHurtboxes()

		expect(#findAt(0)).toBe(0)
		expect(#findAt(20)).toBe(1)
	end)

	it("removes the hurtbox of an untracked model", function()
		local tracker, findAt = setup()
		local model = makeModel()
		tracker:Track(model)

		tracker:Untrack(model)

		expect(#findAt(0)).toBe(0)
	end)
end)
