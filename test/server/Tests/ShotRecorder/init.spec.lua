--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local CombatServer = ServerScriptService.Server.Gameplay.Combat
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ShotFireValidator = require(CombatServer.ShotFireValidator)
local ShotRecorder = require(CombatServer.ShotRecorder)
local ShotRegistry = require(CombatServer.ShotRegistry)
local ShotValidationVerdict = require(CombatServer.Data.ShotValidationVerdict)
local XBusterLemon = require(ReplicatedStorage.Gameplay.Combat.Weapon.XBusterLemon)

local PLAYER = { UserId = 1 }

local function makeRecorder()
	local clock = function()
		return 0
	end
	local registry = ShotRegistry.new(1, clock)
	local validator = ShotFireValidator.new(registry, { Cooldown = 0.5, Allowance = 2, MaxOriginDistance = 5 }, clock)
	local recorder = ShotRecorder.new(registry, validator, XBusterLemon, function()
		return Vector2.zero
	end)

	return recorder, registry
end

describe("ShotRecorder.RecordShot", function()
	it("registers an accepted shot", function()
		local recorder, registry = makeRecorder()

		local verdict = recorder:RecordShot(PLAYER, 1, Vector2.zero, Direction.Right)

		expect(verdict).toBe(ShotValidationVerdict.Accepted)
		expect(registry:FindShotByPlayerAndShotId(PLAYER, 1)).never.toBeNil()
	end)

	it("does not register a rejected shot", function()
		local recorder, registry = makeRecorder()

		local verdict = recorder:RecordShot(PLAYER, 1, Vector2.new(50, 0), Direction.Right)

		expect(verdict).toBe(ShotValidationVerdict.TooFarFromShooter)
		expect(registry:FindShotByPlayerAndShotId(PLAYER, 1)).toBeNil()
	end)
end)

describe("ShotRecorder.ForgetPlayer", function()
	it("drops the player's shots", function()
		local recorder, registry = makeRecorder()
		recorder:RecordShot(PLAYER, 1, Vector2.zero, Direction.Right)

		recorder:ForgetPlayer(PLAYER)

		expect(registry:FindShotByPlayerAndShotId(PLAYER, 1)).toBeNil()
	end)
end)
