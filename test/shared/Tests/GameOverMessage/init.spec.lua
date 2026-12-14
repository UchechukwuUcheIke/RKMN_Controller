--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local GameOverMessage = require(ReplicatedStorage.Gameplay.Respawn.GameOverMessage)

describe("GameOverMessage", function()
	local parent
	local message

	beforeEach(function()
		parent = Instance.new("Folder")
		message = GameOverMessage.new(parent)
	end)

	afterEach(function()
		parent:Destroy()
	end)

	local function isShown()
		return parent.GameOverMessage.Enabled
	end

	it("should start hidden", function()
		expect(isShown()).toBe(false)
	end)

	it("should show and hide", function()
		message:Show()
		expect(isShown()).toBe(true)

		message:Hide()
		expect(isShown()).toBe(false)
	end)

	it("should remove itself from the screen when destroyed", function()
		message:Destroy()

		expect(parent:FindFirstChild("GameOverMessage")).toBeNil()
	end)
end)
