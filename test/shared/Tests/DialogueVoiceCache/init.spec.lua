--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local DialogueVoiceCache = require(DialogueFolder.DialogueVoiceCache)
local DialogueLine = require(DialogueFolder.Data.DialogueLine)
local DialogueSequence = require(DialogueFolder.Data.DialogueSequence)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local FALLBACK_SECONDS = 3

local FAKE_SOUNDS = {
	loaded = { IsLoaded = true, TimeLength = 1.5 },
	loading = { IsLoaded = false, TimeLength = 0 },
}

local function makeCache()
	local created = {}

	local function createSound(voiceAssetId)
		local sound = table.clone(FAKE_SOUNDS[voiceAssetId])
		sound.Destroy = function(self)
			self.IsDestroyed = true
		end
		table.insert(created, sound)
		return sound
	end

	local cache = DialogueVoiceCache.new({
		Intro = DialogueSequence.new("Intro", {
			DialogueLine.new("First", "Roll", "Hello", "loaded"),
			DialogueLine.new("Second", "Roll", "Hello again", "loaded"),
			DialogueLine.new("Third", "Roll", "Goodbye", "loading"),
		}),
	}, createSound)

	return cache, created
end

describe("DialogueVoiceCache", function()
	it("creates one sound for each voice asset", function()
		local _, created = makeCache()

		expect(#created).toBe(2)
	end)

	it("reports the length of a loaded clip", function()
		local cache = makeCache()

		expect(cache:GetVoiceLength("loaded")).toBe(1.5)
	end)

	it("falls back when a clip has not loaded", function()
		local cache = makeCache()

		expect(cache:GetVoiceLength("loading")).toBe(FALLBACK_SECONDS)
	end)

	it("rejects an unknown voice asset", function()
		local cache = makeCache()

		expect(function()
			cache:GetSound("missing")
		end).toThrow("No dialogue clip for missing")
	end)

	it("destroys its sounds", function()
		local cache, created = makeCache()

		cache:Destroy()

		for _, sound in created do
			expect(sound.IsDestroyed).toBe(true)
		end
	end)
end)
