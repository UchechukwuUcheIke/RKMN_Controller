--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local SettingsScreen = require(ReplicatedStorage.Gameplay.Settings.SettingsScreen)
local SubtitleSize = require(ReplicatedStorage.Gameplay.Dialogue.Data.SubtitleSize)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makeScreen()
	local parent = Instance.new("Folder")
	local screen = SettingsScreen.new(parent)
	return screen, parent.SettingsScreen.Window
end

local function findDescendant(window, name)
	return window:FindFirstChild(name, true)
end

describe("SettingsScreen", function()
	it("starts hidden and shows on request", function()
		local screen, window = makeScreen()
		expect(window.Visible).toBe(false)

		screen:SetVisible(true)

		expect(window.Visible).toBe(true)
	end)

	it("shows the subtitle state on its buttons", function()
		local screen, window = makeScreen()

		screen:SetSubtitlesEnabled(false)
		screen:SetSubtitleSize(SubtitleSize.Large)

		expect(findDescendant(window, "Subtitles").Text).toBe("Subtitles: Off")
		expect(findDescendant(window, "SubtitleSize").Text).toBe("Subtitle size: Large")
	end)

	it("forwards button presses as signals", function()
		local screen, window = makeScreen()
		local toggled, cycled, closed = 0, 0, 0
		screen.OnSubtitlesToggleRequested:Connect(function()
			toggled += 1
		end)
		screen.OnSubtitleSizeCycleRequested:Connect(function()
			cycled += 1
		end)
		screen.OnCloseRequested:Connect(function()
			closed += 1
		end)

		findDescendant(window, "Subtitles"):Activate()
		findDescendant(window, "SubtitleSize"):Activate()
		findDescendant(window, "Close"):Activate()

		expect(toggled).toBe(1)
		expect(cycled).toBe(1)
		expect(closed).toBe(1)
	end)

	it("removes its screen when destroyed", function()
		local screen = makeScreen()
		local folder = Instance.new("Folder")
		local other = SettingsScreen.new(folder)

		other:Destroy()

		expect(folder:FindFirstChild("SettingsScreen")).toBeNil()
		screen:Destroy()
	end)
end)
