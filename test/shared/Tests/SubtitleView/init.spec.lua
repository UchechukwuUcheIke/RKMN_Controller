--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local DialogueFolder = ReplicatedStorage.Gameplay.Dialogue
local SubtitleView = require(DialogueFolder.SubtitleView)
local SubtitlePreferences = require(DialogueFolder.SubtitlePreferences)
local SubtitleSize = require(DialogueFolder.Data.SubtitleSize)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local LINE = { Speaker = "Roll", Text = "Watch out" }

local function makeView()
	local parent = Instance.new("Folder")
	local dialoguePlayer = { LineStarted = Signal.new(), LineEnded = Signal.new() }
	local preferences = SubtitlePreferences.new()
	local view = SubtitleView.new(parent, dialoguePlayer, preferences)

	return view, dialoguePlayer, preferences, parent.Subtitles.Panel, parent
end

describe("SubtitleView", function()
	it("shows the speaker and text while a line plays", function()
		local _, dialoguePlayer, _, panel = makeView()
		expect(panel.Visible).toBe(false)

		dialoguePlayer.LineStarted:Fire(LINE)

		expect(panel.Visible).toBe(true)
		expect(panel.Speaker.Text).toBe("Roll")
		expect(panel.Text.Text).toBe("Watch out")

		dialoguePlayer.LineEnded:Fire(LINE)
		expect(panel.Visible).toBe(false)
	end)

	it("stays hidden when subtitles are turned off", function()
		local _, dialoguePlayer, preferences, panel = makeView()
		preferences:SetEnabled(false)

		dialoguePlayer.LineStarted:Fire(LINE)

		expect(panel.Visible).toBe(false)

		preferences:SetEnabled(true)
		expect(panel.Visible).toBe(true)
	end)

	it("resizes the text when the preferred size changes", function()
		local _, _, preferences, panel = makeView()
		local mediumSize = panel.Text.TextSize

		preferences:SetSize(SubtitleSize.Large)

		expect(panel.Text.TextSize).toBeGreaterThan(mediumSize)
	end)

	it("hides while a menu is open", function()
		local view, dialoguePlayer, _, panel = makeView()
		dialoguePlayer.LineStarted:Fire(LINE)

		view:SetMenuOpen(true)
		expect(panel.Visible).toBe(false)

		view:SetMenuOpen(false)
		expect(panel.Visible).toBe(true)
	end)

	it("removes its screen when destroyed", function()
		local view, _, _, _, parent = makeView()

		view:Destroy()

		expect(parent:FindFirstChild("Subtitles")).toBeNil()
	end)
end)
