--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local CombatFolder = ReplicatedStorage.Gameplay.Combat
local EnemyContactHitboxTracker = require(CombatFolder.EnemyContactHitboxTracker)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local EnemyDefinition = require(CombatFolder.Enemy.EnemyDefinition)
local EnemyMovementType = require(CombatFolder.Enemy.EnemyMovementType)
local EnemyDefinitionRegistry = require(CombatFolder.Enemy.EnemyDefinitionRegistry)
local HitboxRegistry = require(CombatFolder.Hitbox.HitboxRegistry)

const ENEMY_ID = -1000
const ENEMY_TYPE = "TestEnemy"
const CONTACT_DAMAGE = 4
const START = Vector3.new(2, 3, 0)
const MOVED = Vector3.new(7, 3, 0)

describe("EnemyContactHitboxTracker", function()
	local model
	local body
	local registry
	local tracker

	beforeEach(function()
		model = Instance.new("Model")
		body = Instance.new("Part")
		body.Position = START
		body.Parent = model
		model.PrimaryPart = body
		model:SetAttribute(EnemyMarkers.IdAttribute, ENEMY_ID)
		model:SetAttribute(EnemyMarkers.TypeAttribute, ENEMY_TYPE)
		registry = HitboxRegistry.new()
		local definitions = EnemyDefinitionRegistry.new({
			EnemyDefinition.new({ Type = ENEMY_TYPE, MaxHealth = 1, ContactDamage = CONTACT_DAMAGE, Movement = EnemyMovementType.Grounded }),
		})
		tracker = EnemyContactHitboxTracker.new(registry, definitions)
	end)

	afterEach(function()
		model:Destroy()
	end)

	local function onlyHitbox()
		local hitboxes = registry:GetEnabledHitboxes()
		expect(#hitboxes).toBe(1)
		return hitboxes[1]
	end

	it("should give a tracked enemy one hitbox that hits repeatedly", function()
		tracker:Track(model)
		tracker:Track(model)

		local hitbox = onlyHitbox()
		expect(hitbox.OwnerId).toBe(ENEMY_ID)
		expect(hitbox.Damage.Amount).toBe(CONTACT_DAMAGE)
		expect(hitbox.HitsRepeatedly).toBe(true)
	end)

	it("should keep the hitbox on the enemy", function()
		tracker:Track(model)

		body.Position = MOVED
		tracker:UpdateHitboxes()

		expect(onlyHitbox():GetCenter()).toEqual(Vector2.new(MOVED.X, MOVED.Y))
	end)

	it("should remove the hitbox of an untracked enemy", function()
		tracker:Track(model)

		tracker:Untrack(model)

		expect(#registry:GetEnabledHitboxes()).toBe(0)
	end)
end)
