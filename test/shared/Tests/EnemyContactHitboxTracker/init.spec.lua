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
local HitboxRegistry = require(CombatFolder.Hitbox.HitboxRegistry)

const ENEMY_ID = -1000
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
		registry = HitboxRegistry.new()
		tracker = EnemyContactHitboxTracker.new(registry)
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
		expect(hitbox.Damage).toBe(EnemyContactHitboxTracker.Damage)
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
