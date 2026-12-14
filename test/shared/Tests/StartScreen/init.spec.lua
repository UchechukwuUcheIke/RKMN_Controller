--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local StartScreen = require(ReplicatedStorage.Gameplay.Menu.StartScreen)

describe("StartScreen", function()
	local parent
	local startScreen

	beforeEach(function()
		parent = Instance.new("Folder")
		startScreen = StartScreen.new(parent)
	end)

	afterEach(function()
		parent:Destroy()
	end)

	local function isShown()
		return parent.StartScreen.Enabled
	end

	it("should be shown when created", function()
		expect(isShown()).toBe(true)
	end)

	it("should hide", function()
		startScreen:Hide()

		expect(isShown()).toBe(false)
	end)

	it("should remove itself from the screen when destroyed", function()
		startScreen:Destroy()

		expect(parent:FindFirstChild("StartScreen")).toBeNil()
	end)
end)
