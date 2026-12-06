--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ShotHitValidator = require(ServerScriptService.Server.Gameplay.Combat.ShotHitValidator)
local XBusterLemon = require(ReplicatedStorage.Gameplay.Combat.Weapon.XBusterLemon)

local ShotValidationVerdict = require(ServerScriptService.Server.Gameplay.Combat.Data.ShotValidationVerdict)
local ENEMY_ID = 7

-- The lemon flies 60 studs a second and is 1 stud wide; the enemy is 3 wide.
local function judge(options)
	local walls = {
		FindFractionToWall = function()
			return options.WallFraction
		end,
	}
	local validator = ShotHitValidator.new(walls, { Time = 0.1, Distance = 1 }, function()
		return options.Elapsed or 0.5
	end)

	local shot = {
		ShotId = 1,
		Definition = XBusterLemon,
		Origin = Vector2.zero,
		Direction = options.Direction or Direction.Right,
		FiredAt = 0,
		HitCount = options.HitCount or 0,
		HitEnemyIds = options.HitEnemyIds or {},
	}

	return validator:JudgeClaim({
		Shot = if options.NoShot then nil else shot,
		EnemyId = ENEMY_ID,
		EnemyBounds = if options.NoEnemy
			then nil
			else Bounds.new(options.EnemyCenter or Vector2.new(20, 0), Vector2.new(3, 3)),
	})
end

describe("ShotHitValidator.JudgeClaim", function()
	it("accepts a hit the shot could have made", function()
		expect(judge({})).toBe(ShotValidationVerdict.Accepted)
	end)

	it("accepts a hit to the left", function()
		local verdict = judge({ Direction = Direction.Left, EnemyCenter = Vector2.new(-20, 0) })

		expect(verdict).toBe(ShotValidationVerdict.Accepted)
	end)

	it("rejects a shot that was never fired", function()
		expect(judge({ NoShot = true })).toBe(ShotValidationVerdict.UnknownShot)
	end)

	it("rejects an enemy that does not exist", function()
		expect(judge({ NoEnemy = true })).toBe(ShotValidationVerdict.UnknownEnemy)
	end)

	it("rejects the same enemy twice", function()
		expect(judge({ HitCount = 1, HitEnemyIds = { [ENEMY_ID] = true } })).toBe(ShotValidationVerdict.AlreadyHit)
	end)

	it("rejects a second enemy when the shot cannot pierce", function()
		expect(judge({ HitCount = 1, HitEnemyIds = { [99] = true } })).toBe(ShotValidationVerdict.ShotUsedUp)
	end)

	it("rejects an enemy behind the shooter", function()
		expect(judge({ EnemyCenter = Vector2.new(-20, 0) })).toBe(ShotValidationVerdict.OutOfReach)
	end)

	it("rejects an enemy off the shot's line", function()
		expect(judge({ EnemyCenter = Vector2.new(20, 4) })).toBe(ShotValidationVerdict.OutOfReach)
	end)

	it("rejects a hit reported before the shot could have arrived", function()
		expect(judge({ Elapsed = 0.1 })).toBe(ShotValidationVerdict.OutOfReach)
	end)

	it("rejects an enemy beyond the shot's whole range", function()
		expect(judge({ EnemyCenter = Vector2.new(80, 0), Elapsed = 2 })).toBe(ShotValidationVerdict.OutOfReach)
	end)

	it("rejects a hit through a wall", function()
		expect(judge({ WallFraction = 0.5 })).toBe(ShotValidationVerdict.BehindWall)
	end)
end)
