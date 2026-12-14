--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local jest = JestGlobals.jest

local DeathCutscene = require(ReplicatedStorage.Gameplay.Respawn.DeathCutscene)

const FRAME = 1 / 60
const HALF_HOLD = DeathCutscene.HoldSeconds / 2

describe("DeathCutscene", function()
	local isBurstFinished
	local isBlack
	local effectMock
	local fadeMock
	local messageMock
	local cutscene

	beforeEach(function()
		isBurstFinished = false
		isBlack = false
		effectMock = {
			BurstAndHideCharacter = jest.fn(),
			RestoreCharacter = jest.fn(),
			Step = jest.fn(),
			Destroy = jest.fn(),
			IsBurstFinished = function()
				return isBurstFinished
			end,
		}
		fadeMock = {
			FadeToBlack = jest.fn(),
			FadeBackIn = jest.fn(),
			Step = jest.fn(),
			Destroy = jest.fn(),
			IsBlack = function()
				return isBlack
			end,
		}
		messageMock = { Show = jest.fn(), Hide = jest.fn(), Destroy = jest.fn() }
		cutscene = DeathCutscene.new({ Effect = effectMock, Fade = fadeMock, Message = messageMock })
	end)

	local function playUntilFading(isGameOver)
		cutscene:Play(isGameOver == true)
		isBurstFinished = true
		cutscene:Step(DeathCutscene.HoldSeconds)
	end

	it("should open with the burst", function()
		cutscene:Play(false)

		expect(effectMock.BurstAndHideCharacter).toHaveBeenCalledTimes(1)
		expect(fadeMock.FadeToBlack).never.toHaveBeenCalled()
	end)

	it("should not fade while the burst is playing", function()
		cutscene:Play(false)

		cutscene:Step(DeathCutscene.HoldSeconds)

		expect(fadeMock.FadeToBlack).never.toHaveBeenCalled()
	end)

	it("should hold after the burst before fading", function()
		cutscene:Play(false)
		isBurstFinished = true

		cutscene:Step(HALF_HOLD)
		expect(fadeMock.FadeToBlack).never.toHaveBeenCalled()

		cutscene:Step(HALF_HOLD)
		expect(fadeMock.FadeToBlack).toHaveBeenCalledTimes(1)
	end)

	it("should finish once the screen is black", function()
		playUntilFading()
		expect(cutscene:IsFinished()).toBe(false)

		isBlack = true

		expect(cutscene:IsFinished()).toBe(true)
	end)

	it("should not count a screen still black from before as finished", function()
		isBlack = true

		cutscene:Play(false)

		expect(cutscene:IsFinished()).toBe(false)
	end)

	it("should restore the character and fade back in when ended", function()
		playUntilFading()

		cutscene:End()

		expect(effectMock.RestoreCharacter).toHaveBeenCalledTimes(1)
		expect(fadeMock.FadeBackIn).toHaveBeenCalledTimes(1)
	end)

	it("should show no game over message while lives remain", function()
		playUntilFading()
		isBlack = true

		cutscene:Step(FRAME)

		expect(messageMock.Show).never.toHaveBeenCalled()
	end)

	it("should wait for black before showing the game over message", function()
		playUntilFading(true)

		cutscene:Step(FRAME)

		expect(messageMock.Show).never.toHaveBeenCalled()
		expect(cutscene:IsFinished()).toBe(false)
	end)

	it("should hold the game over message before finishing", function()
		playUntilFading(true)
		isBlack = true

		cutscene:Step(DeathCutscene.GameOverSeconds / 2)
		expect(messageMock.Show).toHaveBeenCalled()
		expect(cutscene:IsFinished()).toBe(false)

		cutscene:Step(DeathCutscene.GameOverSeconds / 2)
		expect(cutscene:IsFinished()).toBe(true)
	end)

	it("should hide the game over message when ended", function()
		playUntilFading(true)

		cutscene:End()

		expect(messageMock.Hide).toHaveBeenCalledTimes(1)
	end)

	it("should step and destroy the effect and the fade", function()
		cutscene:Step(FRAME)
		cutscene:Destroy()

		for _, part in { effectMock, fadeMock } do
			expect(part.Step).toHaveBeenCalledTimes(1)
			expect(part.Destroy).toHaveBeenCalledTimes(1)
		end
		expect(messageMock.Destroy).toHaveBeenCalledTimes(1)
	end)
end)
