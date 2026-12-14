--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local InvincibilityBlink = require(ReplicatedStorage.Gameplay.Player.InvincibilityBlink)

const HIDDEN = 1
const SHOWN = 0

describe("InvincibilityBlink", function()
	local isInvincible
	local character
	local body
	local blink

	beforeEach(function()
		isInvincible = true
		character = Instance.new("Model")
		body = Instance.new("Part")
		body.Parent = character
		blink = InvincibilityBlink.new(character, function()
			return isInvincible
		end)
	end)

	afterEach(function()
		character:Destroy()
	end)

	local function step()
		blink:Step(InvincibilityBlink.PhaseSeconds)
	end

	it("should alternate between hidden and shown while invincible", function()
		step()
		expect(body.LocalTransparencyModifier).toBe(HIDDEN)

		step()
		expect(body.LocalTransparencyModifier).toBe(SHOWN)

		step()
		expect(body.LocalTransparencyModifier).toBe(HIDDEN)
	end)

	it("should show the character once invincibility ends", function()
		step()
		isInvincible = false

		step()

		expect(body.LocalTransparencyModifier).toBe(SHOWN)
	end)

	it("should leave the character shown when destroyed", function()
		step()

		blink:Destroy()

		expect(body.LocalTransparencyModifier).toBe(SHOWN)
	end)
end)
