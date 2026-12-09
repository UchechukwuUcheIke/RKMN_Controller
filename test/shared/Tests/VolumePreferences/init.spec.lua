--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

describe("VolumePreferences", function()
	it("starts at full dialogue volume", function()
		expect(VolumePreferences.new():GetDialogueVolume()).toBe(1)
	end)

	it("stores the dialogue volume and announces the change", function()
		local preferences = VolumePreferences.new()
		local changeCount = 0
		preferences.Changed:Connect(function()
			changeCount += 1
		end)

		preferences:SetDialogueVolume(0.4)

		expect(preferences:GetDialogueVolume()).toBe(0.4)
		expect(changeCount).toBe(1)
	end)

	it("keeps the dialogue volume between 0 and 1", function()
		local preferences = VolumePreferences.new()

		preferences:SetDialogueVolume(5)
		expect(preferences:GetDialogueVolume()).toBe(1)

		preferences:SetDialogueVolume(-1)
		expect(preferences:GetDialogueVolume()).toBe(0)
	end)
end)
