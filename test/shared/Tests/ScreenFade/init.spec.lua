--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local ScreenFade = require(ReplicatedStorage.Gameplay.Respawn.ScreenFade)

const DELAY_SECONDS = 1
const FADE_SECONDS = 0.5
const HALF_FADE = FADE_SECONDS / 2
const PRECISION = 3

describe("ScreenFade", function()
	local parent
	local screenFade

	beforeEach(function()
		parent = Instance.new("Folder")
		screenFade = ScreenFade.new(parent)
	end)

	afterEach(function()
		screenFade:Destroy()
		parent:Destroy()
	end)

	local function coverTransparency()
		return parent.ScreenFade.Cover.BackgroundTransparency
	end

	it("should start clear", function()
		expect(coverTransparency()).toBe(1)
	end)

	it("should stay clear until the delay has passed", function()
		screenFade:FadeToBlackAfter(DELAY_SECONDS, FADE_SECONDS)

		screenFade:Step(DELAY_SECONDS)

		expect(coverTransparency()).toBe(1)
	end)

	it("should darken gradually to black", function()
		screenFade:FadeToBlackAfter(0, FADE_SECONDS)

		screenFade:Step(HALF_FADE)
		expect(coverTransparency()).toBeCloseTo(0.5, PRECISION)

		screenFade:Step(FADE_SECONDS)
		expect(coverTransparency()).toBe(0)
	end)

	it("should fade back in", function()
		screenFade:FadeToBlackAfter(0, FADE_SECONDS)
		screenFade:Step(FADE_SECONDS)

		screenFade:FadeBackIn(FADE_SECONDS)
		screenFade:Step(FADE_SECONDS)

		expect(coverTransparency()).toBe(1)
	end)
end)
