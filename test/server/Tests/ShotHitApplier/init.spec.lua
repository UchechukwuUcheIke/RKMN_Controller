--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local CombatServer = ServerScriptService.Server.Gameplay.Combat
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local Hurtbox = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.Hurtbox)
local ShotHitApplier = require(CombatServer.ShotHitApplier)
local ShotHitValidator = require(CombatServer.ShotHitValidator)
local ShotRegistry = require(CombatServer.ShotRegistry)
local ShotValidationVerdict = require(CombatServer.Data.ShotValidationVerdict)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)
local XBusterLemon = require(ReplicatedStorage.Gameplay.Combat.Weapon.XBusterLemon)

local PLAYER = { UserId = 1 }
local ENEMY_ID = -1000

local function makeApplier()
	local now = 0
	local clock = function()
		return now
	end
	local received = {}
	local hurtbox = Hurtbox.new({
		OwnerId = ENEMY_ID,
		Team = Team.Enemy,
		Center = Vector2.new(20, 0),
		Size = Vector2.new(3, 3),
		Receive = function(damage)
			table.insert(received, damage)
			return "Applied"
		end,
	})
	local noWalls = {
		FindFractionToWall = function()
			return nil
		end,
	}

	local registry = ShotRegistry.new(1, clock)
	registry:RegisterShot(PLAYER, {
		ShotId = 1,
		Definition = XBusterLemon,
		Origin = Vector2.zero,
		Direction = Direction.Right,
	})
	local validator = ShotHitValidator.new(noWalls, { Time = 0.1, Distance = 1 }, clock)
	local applier = ShotHitApplier.new(registry, validator, function(enemyId)
		return if enemyId == ENEMY_ID then hurtbox else nil
	end)
	now = 0.5

	return applier, received
end

describe("ShotHitApplier.ApplyHit", function()
	it("damages the enemy for an accepted hit", function()
		local applier, received = makeApplier()

		expect(applier:ApplyHit(PLAYER, 1, ENEMY_ID)).toBe(ShotValidationVerdict.Accepted)
		expect(#received).toBe(1)
		expect(received[1].Amount).toBe(XBusterLemon.Damage.Amount)
	end)

	it("damages once when the same hit is reported twice", function()
		local applier, received = makeApplier()
		applier:ApplyHit(PLAYER, 1, ENEMY_ID)

		expect(applier:ApplyHit(PLAYER, 1, ENEMY_ID)).toBe(ShotValidationVerdict.AlreadyHit)
		expect(#received).toBe(1)
	end)

	it("damages nothing for a shot that was never fired", function()
		local applier, received = makeApplier()

		expect(applier:ApplyHit(PLAYER, 2, ENEMY_ID)).toBe(ShotValidationVerdict.UnknownShot)
		expect(#received).toBe(0)
	end)
end)
