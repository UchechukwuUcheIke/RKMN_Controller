--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local SettingsPresenter = require(ReplicatedStorage.Gameplay.Settings.SettingsPresenter)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)
local SubtitlePreferences = require(ReplicatedStorage.Gameplay.Dialogue.SubtitlePreferences)
local SubtitleSize = require(ReplicatedStorage.Gameplay.Dialogue.Data.SubtitleSize)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makeScreen()
	return {
		OnSubtitlesToggleRequested = Signal.new(),
		OnSubtitleSizeCycleRequested = Signal.new(),
		OnDialogueVolumeChanged = Signal.new(),
		OnCloseRequested = Signal.new(),
		Visible = false,
		SubtitlesEnabled = nil,
		SubtitleSize = nil,
		DialogueVolume = nil,
		SetVisible = function(self, isVisible)
			self.Visible = isVisible
		end,
		Destroy = function(self)
			self.IsDestroyed = true
		end,
		SetSubtitlesEnabled = function(self, isEnabled)
			self.SubtitlesEnabled = isEnabled
		end,
		SetSubtitleSize = function(self, size)
			self.SubtitleSize = size
		end,
		SetDialogueVolume = function(self, volume)
			self.DialogueVolume = volume
		end,
	}
end

local function makePresenter()
	local screen = makeScreen()
	local subtitles = SubtitlePreferences.new()
	local volume = VolumePreferences.new()
	local log = {}
	local playerInput = {
		SuspendGameplayInput = function()
			table.insert(log, "suspend")
		end,
		ResumeGameplayInput = function()
			table.insert(log, "resume")
		end,
	}
	local presenter = SettingsPresenter.new({
		Screen = screen,
		SubtitlePreferences = subtitles,
		VolumePreferences = volume,
		PlayerInput = playerInput,
	})

	return presenter, screen, subtitles, volume, log
end

describe("SettingsPresenter", function()
	it("shows the current preferences on the screen", function()
		local _, screen = makePresenter()

		expect(screen.SubtitlesEnabled).toBe(true)
		expect(screen.SubtitleSize).toBe(SubtitleSize.Medium)
		expect(screen.DialogueVolume).toBe(1)
	end)

	it("toggles subtitles from the screen", function()
		local _, screen, subtitles = makePresenter()

		screen.OnSubtitlesToggleRequested:Fire()

		expect(subtitles:IsEnabled()).toBe(false)
		expect(screen.SubtitlesEnabled).toBe(false)
	end)

	it("cycles the subtitle size and wraps around", function()
		local _, screen, subtitles = makePresenter()

		screen.OnSubtitleSizeCycleRequested:Fire()
		expect(subtitles:GetSize()).toBe(SubtitleSize.Large)

		screen.OnSubtitleSizeCycleRequested:Fire()
		expect(subtitles:GetSize()).toBe(SubtitleSize.Small)
	end)

	it("sets the dialogue volume from the screen", function()
		local _, screen, _, volume = makePresenter()

		screen.OnDialogueVolumeChanged:Fire(0.25)

		expect(volume:GetDialogueVolume()).toBe(0.25)
	end)

	it("suspends gameplay input while open and resumes on close", function()
		local presenter, screen, _, _, log = makePresenter()

		presenter:Open()
		expect(screen.Visible).toBe(true)
		expect(presenter:IsOpen()).toBe(true)

		screen.OnCloseRequested:Fire()
		expect(screen.Visible).toBe(false)
		expect(log).toEqual({ "suspend", "resume" })
	end)

	it("destroys its screen when destroyed", function()
		local presenter, screen = makePresenter()

		presenter:Destroy()

		expect(screen.IsDestroyed).toBe(true)
	end)

	it("refuses to open while another screen is open", function()
		local presenter = makePresenter()
		presenter:SetOpenAllowed(false)

		presenter:Open()

		expect(presenter:IsOpen()).toBe(false)
	end)
end)
