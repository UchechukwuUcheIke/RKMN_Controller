--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Health = require(CombatFolder.Health)
local HitResult = require(CombatFolder.Hurtbox.HitResult)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local PlayerHurtbox = require(ReplicatedStorage.Gameplay.Player.PlayerHurtbox)

const OWNER_ID = 1
const MAX_HEALTH = 5
const DAMAGE = 2
const LETHAL_DAMAGE = MAX_HEALTH
const START = Vector3.new(2, 3, 0)
const MOVED = Vector3.new(7, 3, 0)
const HALF_INVINCIBILITY = PlayerHurtbox.InvincibilitySeconds / 2

describe("PlayerHurtbox", function()
	local character
	local body
	local health
	local registry
	local playerHurtbox

	beforeEach(function()
		character = Instance.new("Model")
		body = Instance.new("Part")
		body.Position = START
		body.Parent = character
		character.PrimaryPart = body
		health = Health.new(MAX_HEALTH)
		registry = HurtboxRegistry.new()
		playerHurtbox = PlayerHurtbox.new(character, OWNER_ID, health, registry)
	end)

	afterEach(function()
		character:Destroy()
	end)

	local function hurtbox()
		return registry:GetEnabledHurtboxes()[1]
	end

	local function hit(amount)
		return hurtbox().Receive({ Amount = amount })
	end

	it("should take damage from a hit", function()
		expect(hit(DAMAGE)).toBe(HitResult.Applied)

		expect(health.Current).toBe(MAX_HEALTH - DAMAGE)
	end)

	it("should announce a hit the player survives", function()
		local hurtCount = 0
		playerHurtbox.Hurt:Connect(function()
			hurtCount += 1
		end)

		hit(DAMAGE)

		expect(hurtCount).toBe(1)
		expect(playerHurtbox:IsInvincible()).toBe(true)
	end)

	it("should not announce a lethal hit as a hurt", function()
		local hurtCount = 0
		playerHurtbox.Hurt:Connect(function()
			hurtCount += 1
		end)

		hit(LETHAL_DAMAGE)

		expect(hurtCount).toBe(0)
	end)

	it("should be out of reach until the invincibility ends", function()
		hit(DAMAGE)

		playerHurtbox:Step(HALF_INVINCIBILITY)
		expect(hurtbox()).toBeNil()

		playerHurtbox:Step(HALF_INVINCIBILITY)
		expect(hurtbox()).toBeDefined()
	end)

	it("should report a lethal hit and stay out of reach", function()
		expect(hit(LETHAL_DAMAGE)).toBe(HitResult.Killed)

		playerHurtbox:Step(PlayerHurtbox.InvincibilitySeconds)

		expect(playerHurtbox:IsHealthDepleted()).toBe(true)
		expect(hurtbox()).toBeNil()
	end)

	it("should stay disabled even if invincibility was running", function()
		hit(DAMAGE)

		playerHurtbox:Disable()
		playerHurtbox:Step(PlayerHurtbox.InvincibilitySeconds)

		expect(hurtbox()).toBeNil()
	end)

	it("should revive with full health where the character now is", function()
		hit(LETHAL_DAMAGE)
		body.Position = MOVED

		playerHurtbox:Revive()

		expect(health.Current).toBe(MAX_HEALTH)
		expect(hurtbox():GetBounds().Center).toEqual(Vector2.new(MOVED.X, MOVED.Y))
	end)

	it("should leave the registry when destroyed", function()
		playerHurtbox:Destroy()

		expect(hurtbox()).toBeNil()
	end)
end)
