--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ShotFireValidationRules = require(ServerScriptService.Server.Gameplay.Combat.Data.ShotFireValidationRules)
local ShotFireValidator = require(ServerScriptService.Server.Gameplay.Combat.ShotFireValidator)
local ShotValidationVerdict = require(ServerScriptService.Server.Gameplay.Combat.Data.ShotValidationVerdict)

-- Players are only used as table keys here, so plain tables stand in for them.
local PLAYER_A = {}
local PLAYER_B = {}

local function makeValidator()
	local now = 0
	local usedShotIds = {}
	local registry = {
		FindShotByPlayerAndShotId = function(_, _, shotId)
			return usedShotIds[shotId]
		end,
	}
	local rules = ShotFireValidationRules.new(0.5, 2, 5)
	local validator = ShotFireValidator.new(registry, rules, function()
		return now
	end)
	local function advance(seconds)
		now += seconds
	end
	local function useShotId(shotId)
		usedShotIds[shotId] = true
	end
	return validator, advance, useShotId
end

local function makeClaim(overrides)
	local claim = {
		Player = PLAYER_A,
		ShotId = 1,
		Origin = Vector2.new(2, 0),
		Direction = Direction.Right,
		ShooterPosition = Vector2.zero,
	}
	for key, value in overrides or {} do
		claim[key] = value
	end
	return claim
end

describe("ShotFireValidator.JudgeShotFire", function()
	it("accepts an honest shot", function()
		local validator = makeValidator()

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.Accepted)
	end)

	it("rejects a direction other than left or right", function()
		local validator = makeValidator()
		local claim = makeClaim({ Direction = Vector3.yAxis })

		expect(validator:JudgeShotFire(claim)).toBe(ShotValidationVerdict.InvalidDirection)
	end)

	it("rejects a shot id already in use", function()
		local validator, _, useShotId = makeValidator()
		useShotId(1)

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.DuplicateShot)
	end)

	it("rejects a start position far from the shooter", function()
		local validator = makeValidator()
		local claim = makeClaim({ Origin = Vector2.new(6, 0) })

		expect(validator:JudgeShotFire(claim)).toBe(ShotValidationVerdict.TooFarFromShooter)
	end)

	it("rejects a shooter with no position", function()
		local validator = makeValidator()
		local claim = makeClaim()
		claim.ShooterPosition = nil

		expect(validator:JudgeShotFire(claim)).toBe(ShotValidationVerdict.TooFarFromShooter)
	end)

	it("lets bunched shots through up to the allowance", function()
		local validator = makeValidator()

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("refills one shot per cooldown", function()
		local validator, advance = makeValidator()
		validator:JudgeShotFire(makeClaim())
		validator:JudgeShotFire(makeClaim())
		advance(0.5)

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("never banks more than the allowance", function()
		local validator, advance = makeValidator()
		validator:JudgeShotFire(makeClaim())
		advance(60)

		validator:JudgeShotFire(makeClaim())
		validator:JudgeShotFire(makeClaim())

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("does not use the allowance on a rejected shot", function()
		local validator, _, useShotId = makeValidator()
		useShotId(1)
		validator:JudgeShotFire(makeClaim())
		validator:JudgeShotFire(makeClaim())

		expect(validator:JudgeShotFire(makeClaim({ ShotId = 2 }))).toBe(ShotValidationVerdict.Accepted)
	end)

	it("tracks each player separately", function()
		local validator = makeValidator()
		validator:JudgeShotFire(makeClaim())
		validator:JudgeShotFire(makeClaim())

		expect(validator:JudgeShotFire(makeClaim({ Player = PLAYER_B }))).toBe(ShotValidationVerdict.Accepted)
	end)
end)

describe("ShotFireValidator.ForgetPlayer", function()
	it("restores a full allowance", function()
		local validator = makeValidator()
		validator:JudgeShotFire(makeClaim())
		validator:JudgeShotFire(makeClaim())

		validator:ForgetPlayer(PLAYER_A)

		expect(validator:JudgeShotFire(makeClaim())).toBe(ShotValidationVerdict.Accepted)
	end)
end)
