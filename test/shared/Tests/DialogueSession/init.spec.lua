--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local DialogueSession = require(ReplicatedStorage.Gameplay.Dialogue.DialogueSession)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makeRecorder(calls, owner, names)
	local fake = {}
	for _, name in names do
		fake[name] = function(_, value)
			table.insert(calls, `{owner}.{name} {value}`)
		end
	end
	return fake
end

local function makeSession()
	local calls = {}
	local player = makeRecorder(calls, "player", { "Play", "Step", "SetPaused", "Destroy" })
	local voicePlayer = makeRecorder(calls, "voice", { "SetGamePaused", "SetMenuOpen", "Destroy" })
	local subtitleView = makeRecorder(calls, "subtitles", { "SetMenuOpen", "Destroy" })
	local tripwireDetector = makeRecorder(calls, "tripwires", { "Step", "Reset", "Destroy" })
	local simulationLoop = SimulationLoop.new()
	local session = DialogueSession.new(player, voicePlayer, subtitleView, tripwireDetector, simulationLoop)
	table.clear(calls)

	return session, simulationLoop, calls
end

describe("DialogueSession", function()
	it("passes play on to the player and steps the tripwires before it", function()
		local session, _, calls = makeSession()

		session:Play("Intro")
		session:Step(0.5)

		expect(calls).toEqual({ "player.Play Intro", "tripwires.Step nil", "player.Step 0.5" })
	end)

	it("resets the tripwires", function()
		local session, _, calls = makeSession()

		session:ResetTripwires()

		expect(calls).toEqual({ "tripwires.Reset nil" })
	end)

	it("pauses the voice with the game", function()
		local _, simulationLoop, calls = makeSession()

		simulationLoop:SetPaused(true)

		expect(calls).toEqual({ "voice.SetGamePaused true" })
	end)

	it("pauses the line and the voice and hides subtitles under a menu", function()
		local session, _, calls = makeSession()

		session:SetEntryVisible(false)

		expect(calls).toEqual({
			"player.SetPaused true",
			"voice.SetMenuOpen true",
			"subtitles.SetMenuOpen true",
		})
	end)

	it("stops following the game's pause once destroyed", function()
		local session, simulationLoop, calls = makeSession()
		session:Destroy()
		table.clear(calls)

		simulationLoop:SetPaused(true)

		expect(calls).toEqual({})
	end)
end)
