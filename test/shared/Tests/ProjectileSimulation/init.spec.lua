--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)
local HitResolver = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitResolver)
local Hurtbox = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.Hurtbox)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local Projectile = require(ReplicatedStorage.Gameplay.Combat.Projectile.Projectile)
local ProjectileSimulation = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileSimulation)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)

local OWNER_ID = 1
local ORIGIN = Vector2.new(0, 0)

local function makeDefinition(overrides)
	local definition = {
		Id = "Buster",
		Speed = 100,
		Lifetime = 1,
		Size = Vector2.new(1, 1),
		Damage = {
			Amount = 3,
			Knockback = Vector2.new(5, 2),
			HitstopDuration = 0.05,
			Tags = { "Buster" },
		},
		TargetPenetrationLimit = 0,
	}
	for key, value in overrides or {} do
		definition[key] = value
	end
	return definition
end

local nextOwnerId = 100

-- A 2x2 target at (x, 0) that records every payload it receives.
local function makeTarget(x, team, result)
	nextOwnerId += 1
	local received = {}
	local hurtbox = Hurtbox.new({
		OwnerId = nextOwnerId,
		Team = team or Team.Enemy,
		Center = Vector2.new(x, 0),
		Size = Vector2.new(2, 2),
		Receive = function(payload)
			table.insert(received, payload)
			return result or HitResult.Applied
		end,
	})
	return hurtbox, received
end

describe("ProjectileSimulation", function()
	local registry
	local hitboxes
	local wallT
	local simulation
	local resolver

	beforeEach(function()
		registry = HurtboxRegistry.new()
		hitboxes = HitboxRegistry.new()
		wallT = nil
		simulation = ProjectileSimulation.new(hitboxes, {
			FindFractionToWall = function()
				return wallT
			end,
		})
		resolver = HitResolver.new(hitboxes, registry)
	end)

	-- One frame: move the shots, deliver their hits, commit their moves.
	local function step(dt)
		simulation:AdvanceProjectiles(dt)
		simulation:CommitProjectileMoves(resolver:Resolve())
	end

	local function spawn(definition, direction, ownerId)
		local projectile = Projectile.new(definition or makeDefinition(), ownerId or OWNER_ID, Team.Player, ORIGIN, direction or Direction.Right)
		simulation:Register(projectile)
		return projectile
	end

	local function recordDespawns()
		local reasons = {}
		simulation.ProjectileDespawned:Connect(function(_, reason)
			table.insert(reasons, reason)
		end)
		return reasons
	end

	describe("registering", function()
		it("tracks the projectile and fires ProjectileRegistered", function()
			local spawned = {}
			simulation.ProjectileRegistered:Connect(function(projectile)
				table.insert(spawned, projectile)
			end)

			local projectile = spawn()
			expect(#simulation:GetActiveProjectiles()).toBe(1)
			expect(spawned[1]).toBe(projectile)
		end)

		it("rejects a projectile that is already registered", function()
			local projectile = spawn()

			expect(function()
				simulation:Register(projectile)
			end).toThrow()
		end)
	end)

	describe("hitboxes", function()
		it("registers a hitbox for each projectile, owned by the shooter", function()
			local projectile = spawn()

			local registered = hitboxes:GetEnabledHitboxes()
			expect(#registered).toBe(1)
			expect(registered[1]).toBe(projectile.Hitbox)
			expect(projectile.Hitbox.OwnerId).toBe(OWNER_ID)
			expect(projectile.Hitbox.Team).toBe(Team.Player)
		end)

		it("takes the hitbox back out when the projectile despawns", function()
			spawn(makeDefinition({ Lifetime = 0.5 }))

			step(1)

			expect(#hitboxes:GetEnabledHitboxes()).toBe(0)
		end)

		it("takes the hitboxes of live projectiles out when destroyed", function()
			spawn()

			simulation:Destroy()

			expect(#hitboxes:GetEnabledHitboxes()).toBe(0)
		end)

		it("leaves a projectile spawned mid-frame alone until the next frame", function()
			local first = spawn()
			simulation:AdvanceProjectiles(0.1)
			local late = spawn()

			resolver:Resolve()
			simulation:CommitProjectileMoves({})

			expect(first.Position.X).toBeCloseTo(10, 5)
			expect(late.Position.X).toBe(0)
			expect(#simulation:GetActiveProjectiles()).toBe(2)
		end)
	end)

	describe("movement", function()
		it("moves right by speed times dt", function()
			local projectile = spawn(makeDefinition(), Direction.Right)
			step(0.1)
			expect(projectile.Position.X).toBeCloseTo(10, 5)
		end)

		it("moves left when fired left", function()
			local projectile = spawn(makeDefinition(), Direction.Left)
			step(0.1)
			expect(projectile.Position.X).toBeCloseTo(-10, 5)
		end)

		it("despawns as Expired once its lifetime runs out", function()
			local reasons = recordDespawns()
			local projectile = spawn(makeDefinition({ Lifetime = 1 }))
			step(0.6)
			expect(#reasons).toBe(0)
			step(0.6)
			expect(reasons).toEqual({ ProjectileStepOutcome.Expired })
			expect(#simulation:GetActiveProjectiles()).toBe(0)
			-- It only travels for the lifetime it had left, not the whole second step.
			expect(projectile.Position.X).toBeCloseTo(100, 5)
		end)
	end)

	describe("hits", function()
		it("delivers a payload to the first enemy in the path and despawns as Hit", function()
			local reasons = recordDespawns()
			local target, received = makeTarget(50)
			registry:Register(target)

			local projectile = spawn()
			step(1)

			expect(#received).toBe(1)
			expect(reasons).toEqual({ ProjectileStepOutcome.HitPenetrationExhausted })
			-- Stops where the shot first touches the target: 50 - 1 (target) - 0.5 (shot)
			expect(projectile.Position.X).toBeCloseTo(48.5, 5)
		end)

		it("fills the payload from the definition and the owner", function()
			local target, received = makeTarget(50)
			registry:Register(target)

			spawn()
			step(1)

			local payload = received[1]
			expect(payload.Amount).toBe(3)
			expect(payload.SourceOwnerId).toBe(OWNER_ID)
			expect(payload.Team).toBe(Team.Player)
			expect(payload.HitstopDuration).toBe(0.05)
			expect(payload.Tags).toEqual({ "Buster" })
			expect(payload.Knockback).toBe(Vector2.new(5, 2))
		end)

		it("mirrors knockback for a shot flying left", function()
			local target, received = makeTarget(-50)
			registry:Register(target)

			spawn(makeDefinition(), Direction.Left)
			step(1)

			expect(received[1].Knockback).toBe(Vector2.new(-5, 2))
		end)

		it("hits a thin target even with a huge step", function()
			local target, received = makeTarget(500)
			target:Resize(Vector2.new(0.1, 2))
			registry:Register(target)

			spawn(makeDefinition({ Speed = 10000, Lifetime = 5 }))
			step(1)

			expect(#received).toBe(1)
		end)

		it("misses a target outside the path", function()
			local target, received = makeTarget(50)
			target:MoveTo(Vector2.new(50, 20))
			registry:Register(target)

			spawn()
			step(1)

			expect(#received).toBe(0)
		end)

		it("does not hit a target the shot has not reached yet", function()
			local target, received = makeTarget(50)
			registry:Register(target)

			spawn()
			step(0.1)

			expect(#received).toBe(0)
			expect(#simulation:GetActiveProjectiles()).toBe(1)
		end)

		it("does not hit hurtboxes of a team it cannot hurt", function()
			local ally, received = makeTarget(50, Team.Player)
			registry:Register(ally)

			spawn()
			step(1)

			expect(#received).toBe(0)
		end)

		it("does not hit its own owner", function()
			local own, received = makeTarget(50, Team.Enemy)
			own.OwnerId = OWNER_ID
			registry:Register(own)

			spawn()
			step(1)

			expect(#received).toBe(0)
		end)

		it("hits only the nearest target when it cannot penetrate", function()
			local far, farReceived = makeTarget(80)
			local near, nearReceived = makeTarget(30)
			registry:Register(far)
			registry:Register(near)

			spawn()
			step(1)

			expect(#nearReceived).toBe(1)
			expect(#farReceived).toBe(0)
		end)
	end)

	describe("penetration", function()
		it("goes through targets until it exceeds its TargetPenetrationLimit", function()
			local reasons = recordDespawns()
			local first, firstReceived = makeTarget(20)
			local second, secondReceived = makeTarget(40)
			local third, thirdReceived = makeTarget(60)
			registry:Register(first)
			registry:Register(second)
			registry:Register(third)

			spawn(makeDefinition({ TargetPenetrationLimit = 1 }))
			step(1)

			expect(#firstReceived).toBe(1)
			expect(#secondReceived).toBe(1)
			expect(#thirdReceived).toBe(0)
			expect(reasons).toEqual({ ProjectileStepOutcome.HitPenetrationExhausted })
		end)

		it("keeps flying after a hit while it still has penetration left", function()
			local target, received = makeTarget(20)
			registry:Register(target)

			spawn(makeDefinition({ TargetPenetrationLimit = 1 }))
			step(0.5)

			expect(#received).toBe(1)
			expect(#simulation:GetActiveProjectiles()).toBe(1)
		end)

		it("never hits the same target twice", function()
			local target, received = makeTarget(0)
			target:MoveTo(Vector2.new(20, 0))
			target:Resize(Vector2.new(60, 2))
			registry:Register(target)

			spawn(makeDefinition({ TargetPenetrationLimit = 5 }))
			step(0.1)
			step(0.1)
			step(0.1)

			expect(#received).toBe(1)
		end)
	end)

	describe("hit results", function()
		it("flies through a target that ignores the hit and hits the one behind it", function()
			local ignoring, ignoredReceived = makeTarget(20, Team.Enemy, HitResult.Ignored)
			local solid, solidReceived = makeTarget(40)
			registry:Register(ignoring)
			registry:Register(solid)

			spawn()
			step(1)

			expect(#ignoredReceived).toBe(1)
			expect(#solidReceived).toBe(1)
		end)

		it("tries an ignoring target again on a later step", function()
			local ignoring, received = makeTarget(0, Team.Enemy, HitResult.Ignored)
			ignoring:MoveTo(Vector2.new(20, 0))
			ignoring:Resize(Vector2.new(60, 2))
			registry:Register(ignoring)

			spawn()
			step(0.1)
			step(0.1)

			expect(#received).toBe(2)
		end)

		it("is consumed by a target that blocks, even with penetration left", function()
			local reasons = recordDespawns()
			local blocker = makeTarget(20, Team.Enemy, HitResult.Blocked)
			local behind, behindReceived = makeTarget(40)
			registry:Register(blocker)
			registry:Register(behind)

			spawn(makeDefinition({ TargetPenetrationLimit = 5 }))
			step(1)

			expect(reasons).toEqual({ ProjectileStepOutcome.Blocked })
			expect(#behindReceived).toBe(0)
		end)

		it("goes through a target that was killed like any other hit", function()
			local killed = makeTarget(20, Team.Enemy, HitResult.Killed)
			local behind, behindReceived = makeTarget(40)
			registry:Register(killed)
			registry:Register(behind)

			spawn(makeDefinition({ TargetPenetrationLimit = 1 }))
			step(1)

			expect(#behindReceived).toBe(1)
		end)
	end)

	describe("ProjectileHit", function()
		it("fires with the projectile and the hurtbox, before the despawn", function()
			local events = {}
			simulation.ProjectileHit:Connect(function(projectile, hurtbox)
				table.insert(events, { "hit", projectile, hurtbox })
			end)
			simulation.ProjectileDespawned:Connect(function()
				table.insert(events, { "despawn" })
			end)
			local target = makeTarget(50)
			registry:Register(target)

			local projectile = spawn()
			step(1)

			expect(#events).toBe(2)
			expect(events[1][1]).toBe("hit")
			expect(events[1][2]).toBe(projectile)
			expect(events[1][3]).toBe(target)
			expect(events[2][1]).toBe("despawn")
		end)

		it("fires once for a piercing shot that stays inside a target", function()
			local hits = 0
			simulation.ProjectileHit:Connect(function()
				hits += 1
			end)
			local target = makeTarget(20)
			target:Resize(Vector2.new(60, 2))
			registry:Register(target)

			spawn(makeDefinition({ TargetPenetrationLimit = 5 }))
			step(0.1)
			step(0.1)

			expect(hits).toBe(1)
		end)

		it("does not fire for an ignored hit", function()
			local hits = 0
			simulation.ProjectileHit:Connect(function()
				hits += 1
			end)
			registry:Register(makeTarget(20, Team.Enemy, HitResult.Ignored))

			spawn()
			step(1)

			expect(hits).toBe(0)
		end)
	end)

	describe("walls", function()
		it("despawns as Wall at the point of obstruction", function()
			local reasons = recordDespawns()
			wallT = 0.2

			local projectile = spawn()
			step(1)

			expect(reasons).toEqual({ ProjectileStepOutcome.HitWall })
			expect(projectile.Position.X).toBeCloseTo(20, 5)
		end)

		it("protects a target that is behind the wall", function()
			local target, received = makeTarget(50)
			registry:Register(target)
			wallT = 0.2

			spawn()
			step(1)

			expect(#received).toBe(0)
		end)

		it("still hits a target that is in front of the wall", function()
			local reasons = recordDespawns()
			local target, received = makeTarget(30)
			registry:Register(target)
			wallT = 0.9

			spawn()
			step(1)

			expect(#received).toBe(1)
			expect(reasons).toEqual({ ProjectileStepOutcome.HitPenetrationExhausted })
		end)
	end)

	describe("Destroy", function()
		it("tears the simulation down so it can't be used afterwards", function()
			spawn()
			simulation:Destroy()
			expect(function()
				simulation:GetActiveProjectiles()
			end).toThrow()
		end)
	end)
end)
