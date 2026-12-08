--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialoguePlayer = require(DialogueFolder.DialoguePlayer)
local DialogueLine = require(DialogueFolder.Data.DialogueLine)
local DialogueSequence = require(DialogueFolder.Data.DialogueSequence)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local GAP = 0.25

local VOICE_LENGTHS = {
	hello = 1,
	goodbye = 2,
	watchOut = 1,
}

local function getVoiceLength(voiceAssetId: string): number
	return VOICE_LENGTHS[voiceAssetId]
end

local function makePlayer()
	local player = DialoguePlayer.new({
		Intro = DialogueSequence.new("Intro", {
			DialogueLine.new("First", "Roll", "Hello", "hello"),
			DialogueLine.new("Second", "Roll", "Goodbye", "goodbye"),
		}),
		Warning = DialogueSequence.new("Warning", {
			DialogueLine.new("Watch", "Roll", "Watch out", "watchOut"),
		}),
	}, getVoiceLength)

	local events = {}
	local function record(name, signal)
		signal:Connect(function(value)
			local id = if type(value) == "string" then value else value.Id
			table.insert(events, `{name} {id}`)
		end)
	end

	record("LineStarted", player.LineStarted)
	record("LineEnded", player.LineEnded)
	record("SequenceStarted", player.SequenceStarted)
	record("SequenceExited", player.SequenceExited)
	record("SequenceCompleted", player.SequenceCompleted)

	return player, events
end

describe("DialoguePlayer", function()
	it("shows each line for its voice length, with a gap between them", function()
		local player, events = makePlayer()

		player:Play("Intro")
		player:Step(1)
		player:Step(GAP)
		player:Step(2)

		expect(events).toEqual({
			"SequenceStarted Intro",
			"LineStarted First",
			"LineEnded First",
			"LineStarted Second",
			"LineEnded Second",
			"SequenceCompleted Intro",
		})
	end)

	it("plays a sequence only once", function()
		local player, events = makePlayer()
		player:Play("Warning")
		player:Step(1)
		table.clear(events)

		player:Play("Warning")

		expect(events).toEqual({})
	end)

	it("interrupts the current sequence with a new one", function()
		local player, events = makePlayer()
		player:Play("Intro")
		table.clear(events)

		player:Play("Warning")

		expect(events).toEqual({
			"LineEnded First",
			"SequenceExited Intro",
			"SequenceStarted Warning",
			"LineStarted Watch",
		})
	end)

	it("does not advance while paused", function()
		local player, events = makePlayer()
		player:Play("Warning")
		table.clear(events)

		player:SetPaused(true)
		player:Step(10)
		expect(events).toEqual({})

		player:SetPaused(false)
		player:Step(1)
		expect(events).toEqual({ "LineEnded Watch", "SequenceCompleted Warning" })
	end)

	it("exits the current sequence when destroyed", function()
		local player, events = makePlayer()
		player:Play("Warning")
		table.clear(events)

		player:Destroy()

		expect(events).toEqual({ "LineEnded Watch", "SequenceExited Warning" })
	end)

	it("rejects an unknown sequence", function()
		local player = makePlayer()

		expect(function()
			player:Play("Missing")
		end).toThrow("No dialogue sequence named Missing")
	end)
end)

describe("dialogue data", function()
	it("rejects a line with no voice asset", function()
		expect(function()
			DialogueLine.new("Silent", "Roll", "", "")
		end).toThrow("needs a VoiceAssetId")
	end)

	it("rejects a sequence with no lines", function()
		expect(function()
			DialogueSequence.new("Empty", {})
		end).toThrow("at least one line")
	end)
end)
