--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)

local LINGER_SECONDS = 0.5

local function makeFakeSimulation()
	return {
		HitDelivered = Signal.new(),
		Stepped = Signal.new(),
		Projectiles = { ProjectileDespawned = Signal.new() },
	}
end

local function makeHit()
	return DeliveredHit.new(
		Vector2.zero,
		Vector2.new(10, 0),
		Vector2.new(2, 2),
		0.5,
		Bounds.new(Vector2.new(5, 0), Vector2.new(4, 6)),
		HitResult.Applied
	)
end

local function makeProjectile(center)
	return {
		Hitbox = {
			Size = Vector2.new(1, 1),
			GetCenter = function()
				return center
			end,
		},
	}
end

describe("CombatRecorder", function()
	local simulation
	local recorder

	beforeEach(function()
		simulation = makeFakeSimulation()
		recorder = CombatRecorder.new(simulation, LINGER_SECONDS)
	end)

	afterEach(function()
		recorder:Destroy()
	end)

	it("records a delivered hit", function()
		local hit = makeHit()
		simulation.HitDelivered:Fire(hit)

		local hits = recorder:GetHits()
		expect(#hits).toBe(1)
		expect(hits[1].Hit).toBe(hit)
		expect(hits[1].Age).toBe(0)
	end)

	it("records where and how a projectile despawned", function()
		local projectile = makeProjectile(Vector2.new(3, 4))
		simulation.Projectiles.ProjectileDespawned:Fire(projectile, ProjectileStepOutcome.HitWall)

		local despawns = recorder:GetDespawns()
		expect(#despawns).toBe(1)
		expect(despawns[1].Center).toEqual(Vector2.new(3, 4))
		expect(despawns[1].Outcome).toBe(ProjectileStepOutcome.HitWall)
	end)

	it("ages records by the simulation's step time", function()
		simulation.HitDelivered:Fire(makeHit())

		simulation.Stepped:Fire(0.1)
		simulation.Stepped:Fire(0.1)

		expect(recorder:GetHits()[1].Age).toBeCloseTo(0.2, 5)
	end)

	it("keeps records while the simulation does not step", function()
		simulation.HitDelivered:Fire(makeHit())

		expect(#recorder:GetHits()).toBe(1)
		expect(recorder:GetHits()[1].Age).toBe(0)
	end)

	it("drops records once they have lingered long enough", function()
		simulation.HitDelivered:Fire(makeHit())
		simulation.Projectiles.ProjectileDespawned:Fire(makeProjectile(Vector2.zero), ProjectileStepOutcome.Expired)

		simulation.Stepped:Fire(LINGER_SECONDS)

		expect(#recorder:GetHits()).toBe(0)
		expect(#recorder:GetDespawns()).toBe(0)
	end)

	it("remembers the last hit and despawn outcome after their records expire", function()
		local hit = makeHit()
		simulation.HitDelivered:Fire(hit)
		simulation.Projectiles.ProjectileDespawned:Fire(makeProjectile(Vector2.zero), ProjectileStepOutcome.Expired)

		simulation.Stepped:Fire(LINGER_SECONDS)

		expect(recorder:GetLastHit()).toBe(hit)
		expect(recorder:GetLastDespawnOutcome()).toBe(ProjectileStepOutcome.Expired)
	end)

	it("has no last hit or despawn before anything happened", function()
		expect(recorder:GetLastHit()).toBeNil()
		expect(recorder:GetLastDespawnOutcome()).toBeNil()
	end)

	it("stops recording after Destroy", function()
		recorder:Destroy()

		expect(function()
			simulation.HitDelivered:Fire(makeHit())
		end).never.toThrow()
	end)
end)
