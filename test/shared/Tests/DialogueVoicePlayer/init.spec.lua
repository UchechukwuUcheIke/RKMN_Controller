--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local DialogueVoicePlayer = require(ReplicatedStorage.Gameplay.Dialogue.DialogueVoicePlayer)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local LINE = { VoiceAssetId = "hello" }

local function makeFakeSound()
	local sound = { Calls = {}, TimePosition = 5 }
	for _, name in { "Play", "Pause", "Resume", "Stop" } do
		sound[name] = function()
			table.insert(sound.Calls, name)
		end
	end
	return sound
end

local function makeVoicePlayer()
	local dialoguePlayer = { LineStarted = Signal.new(), LineEnded = Signal.new() }
	local sound = makeFakeSound()
	local voiceCache = {
		GetSound = function()
			return sound
		end,
	}
	local voicePlayer = DialogueVoicePlayer.new(dialoguePlayer, voiceCache)

	return voicePlayer, dialoguePlayer, sound
end

describe("DialogueVoicePlayer", function()
	it("plays a line's voice from the start and stops it when the line ends", function()
		local _, dialoguePlayer, sound = makeVoicePlayer()

		dialoguePlayer.LineStarted:Fire(LINE)
		dialoguePlayer.LineEnded:Fire(LINE)

		expect(sound.TimePosition).toBe(0)
		expect(sound.Calls).toEqual({ "Play", "Stop" })
	end)

	it("pauses and resumes with the game", function()
		local voicePlayer, dialoguePlayer, sound = makeVoicePlayer()
		dialoguePlayer.LineStarted:Fire(LINE)

		voicePlayer:SetGamePaused(true)
		voicePlayer:SetGamePaused(false)

		expect(sound.Calls).toEqual({ "Play", "Pause", "Resume" })
	end)

	it("stays paused until the game is resumed and the menu is closed", function()
		local voicePlayer, dialoguePlayer, sound = makeVoicePlayer()
		dialoguePlayer.LineStarted:Fire(LINE)

		voicePlayer:SetGamePaused(true)
		voicePlayer:SetMenuOpen(true)
		voicePlayer:SetMenuOpen(false)

		expect(table.find(sound.Calls, "Resume")).toBeNil()

		voicePlayer:SetGamePaused(false)

		expect(sound.Calls[#sound.Calls]).toBe("Resume")
	end)

	it("holds a line that starts under a menu until the menu closes", function()
		local voicePlayer, dialoguePlayer, sound = makeVoicePlayer()
		voicePlayer:SetMenuOpen(true)

		dialoguePlayer.LineStarted:Fire(LINE)
		expect(sound.Calls).toEqual({})

		voicePlayer:SetMenuOpen(false)
		expect(sound.Calls).toEqual({ "Play" })
	end)

	it("does nothing on pause changes between lines", function()
		local voicePlayer, dialoguePlayer, sound = makeVoicePlayer()
		dialoguePlayer.LineStarted:Fire(LINE)
		dialoguePlayer.LineEnded:Fire(LINE)

		voicePlayer:SetGamePaused(true)
		voicePlayer:SetGamePaused(false)

		expect(sound.Calls).toEqual({ "Play", "Stop" })
	end)

	it("stops the voice and stops listening when destroyed", function()
		local voicePlayer, dialoguePlayer, sound = makeVoicePlayer()
		dialoguePlayer.LineStarted:Fire(LINE)

		voicePlayer:Destroy()
		dialoguePlayer.LineStarted:Fire(LINE)

		expect(sound.Calls).toEqual({ "Play", "Stop" })
	end)
end)
