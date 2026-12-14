--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local DialogueTripwire = require(DialogueFolder.Data.DialogueTripwire)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makeDetector(startXCoordinate)
	local player = { xCoordinate = startXCoordinate }
	local crossed = {}

	local detector = TripwireCrossingDetector.new({
		DialogueTripwire.new(5, "Five"),
		DialogueTripwire.new(8, "Eight"),
	}, function()
		return player.xCoordinate
	end, function(tripwire)
		table.insert(crossed, tripwire.SequenceId)
	end)

	return detector, player, crossed
end

describe("TripwireCrossingDetector", function()
	it("fires when the player crosses a line moving right", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = 6
		detector:Step()

		expect(crossed).toEqual({ "Five" })
	end)

	it("fires when the player crosses a line moving left", function()
		local detector, player, crossed = makeDetector(7)

		player.xCoordinate = 4
		detector:Step()

		expect(crossed).toEqual({ "Five" })
	end)

	it("does not fire before a line is reached", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = 4.9
		detector:Step()

		expect(crossed).toEqual({})
	end)

	it("fires once, not on every step beyond the line", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = 6
		detector:Step()
		player.xCoordinate = 7
		detector:Step()

		expect(crossed).toEqual({ "Five" })
	end)

	it("catches a line skipped within a single step", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = 100
		detector:Step()

		expect(crossed).toEqual({ "Five", "Eight" })
	end)

	it("fires when the player lands exactly on a line coming from the left", function()
		local detector, player, crossed = makeDetector(4)

		player.xCoordinate = 5
		detector:Step()

		expect(crossed).toEqual({ "Five" })
	end)

	it("skips a step while the player has no position", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = nil
		detector:Step()
		player.xCoordinate = 6
		detector:Step()

		expect(crossed).toEqual({ "Five" })
	end)

	it("ignores a jump across a line after a reset", function()
		local detector, player, crossed = makeDetector(0)

		player.xCoordinate = 50
		detector:Reset()
		detector:Step()

		expect(crossed).toEqual({})
	end)
end)
