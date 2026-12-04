--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Direction = require(ReplicatedStorage.Data.Direction)
local ShotFireValidator = require(ServerScriptService.Server.Combat.ShotFireValidator)
local ShotValidationVerdict = require(ServerScriptService.Server.Combat.Data.ShotValidationVerdict)

-- Players are only used as table keys here, so plain tables stand in for them.
local PLAYER_A = {}
local PLAYER_B = {}

local function makeValidator()
	local now = 0
	local rules = { Cooldown = 0.5, Allowance = 2, MaxOriginDistance = 5 }
	local validator = ShotFireValidator.new(rules, function()
		return now
	end)
	local function advance(seconds)
		now += seconds
	end
	return validator, advance
end

local function makeClaim(overrides)
	local claim = {
		Player = PLAYER_A,
		Origin = Vector2.new(2, 0),
		Direction = Direction.Right,
		ShooterPosition = Vector2.zero,
		IsShotIdInUse = false,
	}
	for key, value in overrides or {} do
		claim[key] = value
	end
	return claim
end

describe("ShotFireValidator.Judge", function()
	it("accepts an honest shot", function()
		local validator = makeValidator()

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
	end)

	it("rejects a direction other than left or right", function()
		local validator = makeValidator()
		local claim = makeClaim({ Direction = Vector3.yAxis })

		expect(validator:Judge(claim)).toBe(ShotValidationVerdict.InvalidDirection)
	end)

	it("rejects a shot id already in use", function()
		local validator = makeValidator()
		local claim = makeClaim({ IsShotIdInUse = true })

		expect(validator:Judge(claim)).toBe(ShotValidationVerdict.DuplicateShot)
	end)

	it("rejects a start position far from the shooter", function()
		local validator = makeValidator()
		local claim = makeClaim({ Origin = Vector2.new(6, 0) })

		expect(validator:Judge(claim)).toBe(ShotValidationVerdict.TooFarFromShooter)
	end)

	it("rejects a shooter with no position", function()
		local validator = makeValidator()
		local claim = makeClaim()
		claim.ShooterPosition = nil

		expect(validator:Judge(claim)).toBe(ShotValidationVerdict.TooFarFromShooter)
	end)

	it("lets bunched shots through up to the allowance", function()
		local validator = makeValidator()

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("refills one shot per cooldown", function()
		local validator, advance = makeValidator()
		validator:Judge(makeClaim())
		validator:Judge(makeClaim())
		advance(0.5)

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("never banks more than the allowance", function()
		local validator, advance = makeValidator()
		validator:Judge(makeClaim())
		advance(60)

		validator:Judge(makeClaim())
		validator:Judge(makeClaim())

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.FiredTooSoon)
	end)

	it("does not use the allowance on a rejected shot", function()
		local validator = makeValidator()
		validator:Judge(makeClaim({ IsShotIdInUse = true }))
		validator:Judge(makeClaim({ IsShotIdInUse = true }))

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
	end)

	it("tracks each player separately", function()
		local validator = makeValidator()
		validator:Judge(makeClaim())
		validator:Judge(makeClaim())

		expect(validator:Judge(makeClaim({ Player = PLAYER_B }))).toBe(ShotValidationVerdict.Accepted)
	end)
end)

describe("ShotFireValidator.ForgetPlayer", function()
	it("restores a full allowance", function()
		local validator = makeValidator()
		validator:Judge(makeClaim())
		validator:Judge(makeClaim())

		validator:ForgetPlayer(PLAYER_A)

		expect(validator:Judge(makeClaim())).toBe(ShotValidationVerdict.Accepted)
	end)
end)
