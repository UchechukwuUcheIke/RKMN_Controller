--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local KillZoneDetector = require(ReplicatedStorage.Gameplay.Respawn.KillZoneDetector)

const PLAYER_SIZE = Vector2.new(2, 5)
const ZONE_SIZE = Vector2.new(10, 1)
const TOUCHING_DISTANCE_Y = (PLAYER_SIZE.Y + ZONE_SIZE.Y) / 2
const GAP = 0.1

const PLAYER_BOUNDS = Bounds.new(Vector2.zero, PLAYER_SIZE)

local function makeZoneBelowPlayer(distance)
	return Bounds.new(Vector2.new(0, -distance), ZONE_SIZE)
end

local function makeDetector(killZoneBounds)
	return KillZoneDetector.new(function()
		return PLAYER_BOUNDS
	end, function()
		return killZoneBounds
	end)
end

describe("KillZoneDetector", function()
	it("should not find the player when there are no kill zones", function()
		local detector = makeDetector({})

		expect(detector:IsPlayerInKillZone()).toBe(false)
	end)

	it("should find the player whose feet only touch a kill zone", function()
		local detector = makeDetector({ makeZoneBelowPlayer(TOUCHING_DISTANCE_Y) })

		expect(detector:IsPlayerInKillZone()).toBe(true)
	end)

	it("should not find the player just above a kill zone", function()
		local detector = makeDetector({ makeZoneBelowPlayer(TOUCHING_DISTANCE_Y + GAP) })

		expect(detector:IsPlayerInKillZone()).toBe(false)
	end)

	it("should check every kill zone", function()
		local farZone = makeZoneBelowPlayer(TOUCHING_DISTANCE_Y + GAP)
		local touchedZone = makeZoneBelowPlayer(TOUCHING_DISTANCE_Y)
		local detector = makeDetector({ farZone, touchedZone })

		expect(detector:IsPlayerInKillZone()).toBe(true)
	end)
end)
