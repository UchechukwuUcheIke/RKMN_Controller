--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ShotRegistry = require(ServerScriptService.Server.Gameplay.Combat.ShotRegistry)
local XBusterLemon = require(ReplicatedStorage.Gameplay.Combat.Weapon.XBusterLemon)

-- Players are only used as table keys here, so plain tables stand in for them.
local PLAYER_A = {}
local PLAYER_B = {}

local function makeRegistry()
	local now = 0
	local registry = ShotRegistry.new(1, function()
		return now
	end)
	local function advance(seconds)
		now += seconds
	end
	return registry, advance
end

local function makeShot(shotId)
	return {
		ShotId = shotId,
		Definition = XBusterLemon,
		Origin = Vector2.zero,
		Direction = Direction.Right,
	}
end

describe("ShotRegistry.RegisterShot", function()
	it("records a shot with the time it arrived and no hits", function()
		local registry, advance = makeRegistry()
		advance(3)

		expect(registry:RegisterShot(PLAYER_A, makeShot(1))).toBe(true)

		local shot = registry:FindShotByPlayerAndShotId(PLAYER_A, 1)
		expect(shot.FiredAt).toBe(3)
		expect(shot.HitCount).toBe(0)
	end)

	it("refuses an id the player is already using", function()
		local registry = makeRegistry()
		registry:RegisterShot(PLAYER_A, makeShot(1))

		expect(registry:RegisterShot(PLAYER_A, makeShot(1))).toBe(false)
	end)

	it("keeps each player's ids separate", function()
		local registry = makeRegistry()
		registry:RegisterShot(PLAYER_A, makeShot(1))

		expect(registry:RegisterShot(PLAYER_B, makeShot(1))).toBe(true)
	end)
end)

describe("ShotRegistry.FindShotByPlayerAndShotId", function()
	it("returns nil for a shot that was never fired", function()
		local registry = makeRegistry()

		expect(registry:FindShotByPlayerAndShotId(PLAYER_A, 1)).toBeNil()
	end)

	it("keeps a shot until its lifetime plus the slack has passed", function()
		local registry, advance = makeRegistry()
		registry:RegisterShot(PLAYER_A, makeShot(1))
		advance(XBusterLemon.Lifetime + 0.9)

		expect(registry:FindShotByPlayerAndShotId(PLAYER_A, 1)).never.toBeNil()

		advance(0.2)

		expect(registry:FindShotByPlayerAndShotId(PLAYER_A, 1)).toBeNil()
	end)
end)

describe("ShotRegistry.RecordHit", function()
	it("counts the hit and remembers the enemy", function()
		local registry = makeRegistry()
		registry:RegisterShot(PLAYER_A, makeShot(1))

		registry:RecordHit(PLAYER_A, 1, 7)

		local shot = registry:FindShotByPlayerAndShotId(PLAYER_A, 1)
		expect(shot.HitCount).toBe(1)
		expect(shot.HitEnemyIds[7]).toBe(true)
	end)
end)

describe("ShotRegistry.ForgetPlayer", function()
	it("drops a player's shots", function()
		local registry = makeRegistry()
		registry:RegisterShot(PLAYER_A, makeShot(1))

		registry:ForgetPlayer(PLAYER_A)

		expect(registry:FindShotByPlayerAndShotId(PLAYER_A, 1)).toBeNil()
	end)
end)
