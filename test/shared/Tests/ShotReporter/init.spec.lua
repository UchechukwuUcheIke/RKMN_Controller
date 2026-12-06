--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)
local Projectile = require(ReplicatedStorage.Gameplay.Combat.Projectile.Projectile)
local ProjectileSimulation = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileSimulation)
local ShotReporter = require(ReplicatedStorage.Gameplay.Combat.ShotReporter)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)
local XBusterLemon = require(ReplicatedStorage.Gameplay.Combat.Weapon.XBusterLemon)

local OWNER_ID = 1
local ENEMY_HURTBOX = { OwnerId = -1000 }

local function makePacket()
	local sent = {}
	local packet = {
		Fire = function(_, ...)
			table.insert(sent, { ... })
		end,
	}
	return packet, sent
end

local function setup()
	local simulation = ProjectileSimulation.new(HitboxRegistry.new(), {
		FindFractionToWall = function()
			return nil
		end,
	})
	local firedPacket, fired = makePacket()
	local hitPacket, hits = makePacket()
	ShotReporter.new(simulation, OWNER_ID, firedPacket, hitPacket)

	local function spawn(ownerId, direction)
		local projectile =
			Projectile.new(XBusterLemon, ownerId or OWNER_ID, Team.Player, Vector2.new(2, 3), direction or Direction.Right)
		simulation:Register(projectile)
		return projectile
	end

	return simulation, spawn, fired, hits
end

describe("ShotReporter", function()
	it("reports each fired shot with its own id, origin and facing", function()
		local _, spawn, fired = setup()

		spawn(OWNER_ID, Direction.Right)
		spawn(OWNER_ID, Direction.Left)

		expect(fired).toEqual({
			{ 1, Vector2.new(2, 3), true },
			{ 2, Vector2.new(2, 3), false },
		})
	end)

	it("reports a hit with the shot's id and the enemy's id", function()
		local simulation, spawn, _, hits = setup()
		spawn()
		local second = spawn()

		simulation.ProjectileHit:Fire(second, ENEMY_HURTBOX)

		expect(hits).toEqual({ { 2, -1000 } })
	end)

	it("reports nothing for another owner's projectile", function()
		local simulation, spawn, fired, hits = setup()

		local other = spawn(99)
		simulation.ProjectileHit:Fire(other, ENEMY_HURTBOX)

		expect(#fired).toBe(0)
		expect(#hits).toBe(0)
	end)

	it("forgets a shot once its projectile despawns", function()
		local simulation, spawn, _, hits = setup()
		local projectile = spawn()

		simulation.ProjectileDespawned:Fire(projectile)
		simulation.ProjectileHit:Fire(projectile, ENEMY_HURTBOX)

		expect(#hits).toBe(0)
	end)
end)
