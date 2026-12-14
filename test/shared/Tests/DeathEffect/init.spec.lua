--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local DeathEffect = require(ReplicatedStorage.Gameplay.Respawn.DeathEffect)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

const CHARACTER_POSITION = Vector3.new(4, 8, 0)
const BODY_TRANSPARENCY = 0.25
const HALF_DURATION = DeathEffect.DurationSeconds / 2

describe("DeathEffect", function()
	local parent
	local character
	local body
	local emitterTemplate
	local simulationLoop
	local deathEffect

	beforeEach(function()
		parent = Instance.new("Folder")
		character = Instance.new("Model")
		body = Instance.new("Part")
		body.Position = CHARACTER_POSITION
		body.Transparency = BODY_TRANSPARENCY
		body.Parent = character
		character.PrimaryPart = body
		emitterTemplate = Instance.new("ParticleEmitter")
		simulationLoop = SimulationLoop.new()
		deathEffect = DeathEffect.new(character, parent, emitterTemplate, simulationLoop)
	end)

	afterEach(function()
		deathEffect:Destroy()
		character:Destroy()
		emitterTemplate:Destroy()
		parent:Destroy()
	end)

	local function burstEmitter()
		return parent:FindFirstChildWhichIsA("ParticleEmitter", true)
	end

	it("should hide the character and emit from where they were", function()
		deathEffect:BurstAndHideCharacter()

		expect(body.Transparency).toBe(1)
		expect(burstEmitter().Parent.Position).toEqual(CHARACTER_POSITION)
	end)

	it("should keep the burst until it is over", function()
		deathEffect:BurstAndHideCharacter()

		deathEffect:Step(HALF_DURATION)
		expect(burstEmitter()).toBeDefined()
		expect(deathEffect:IsBurstFinished()).toBe(false)

		deathEffect:Step(HALF_DURATION)
		expect(burstEmitter()).toBeNil()
		expect(deathEffect:IsBurstFinished()).toBe(true)
		expect(body.Transparency).toBe(1)
	end)

	it("should freeze the particles while the game is paused", function()
		deathEffect:BurstAndHideCharacter()

		simulationLoop:SetPaused(true)
		expect(burstEmitter().TimeScale).toBe(0)

		simulationLoop:SetPaused(false)
		expect(burstEmitter().TimeScale).toBe(1)
	end)

	it("should restore the character as they were", function()
		deathEffect:BurstAndHideCharacter()

		deathEffect:RestoreCharacter()

		expect(body.Transparency).toBeCloseTo(BODY_TRANSPARENCY, 3)
		expect(burstEmitter()).toBeNil()
	end)
end)
