--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)
local visualizeCombatEvents = require(ReplicatedStorage.Debug.Visualizers.CombatEventVisualizer)
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)

const LINGER_SECONDS = 0.5

local function makeHit()
	return DeliveredHit.new(
		Vector2.zero,
		Vector2.new(10, 0),
		Vector2.new(2, 2),
		0.5,
		Bounds.new(Vector2.new(5, 0), Vector2.new(4, 6)),
		HitResult.Applied
	)
end

describe("CombatEventVisualizer", function()
	local simulation
	local recorder

	beforeEach(function()
		simulation = {
			HitDelivered = Signal.new(),
			Stepped = Signal.new(),
			Projectiles = { ProjectileDespawned = Signal.new() },
		}
		recorder = CombatRecorder.new(simulation, LINGER_SECONDS)
	end)

	afterEach(function()
		recorder:Destroy()
	end)

	it("boxes the swept ghost, the hitbox at contact and the struck hurtbox for a hit", function()
		simulation.HitDelivered:Fire(makeHit())

		local boxes = visualizeCombatEvents(recorder)

		expect(#boxes).toBe(3)
		expect(boxes[2].Center).toEqual(Vector2.new(5, 0))
		expect(boxes[3].Center).toEqual(Vector2.new(5, 0))
		expect(boxes[3].Color).toEqual(BoxColors.HitContact)
	end)

	it("boxes a despawned projectile where it ended", function()
		local endCenter = Vector2.new(7, 2)
		local projectile = {
			Hitbox = {
				Size = Vector2.new(1, 1),
				GetCenter = function()
					return endCenter
				end,
			},
		}
		simulation.Projectiles.ProjectileDespawned:Fire(projectile, ProjectileStepOutcome.Blocked)

		local boxes = visualizeCombatEvents(recorder)

		expect(#boxes).toBe(1)
		expect(boxes[1].Center).toEqual(endCenter)
		expect(boxes[1].Color).toEqual(BoxColors.Despawn)
	end)

	it("fades a record as it ages", function()
		simulation.HitDelivered:Fire(makeHit())
		local freshTransparency = visualizeCombatEvents(recorder)[3].Transparency

		simulation.Stepped:Fire(LINGER_SECONDS / 2)
		local agedTransparency = visualizeCombatEvents(recorder)[3].Transparency

		expect(agedTransparency).toBeGreaterThan(freshTransparency)
	end)

	it("boxes nothing once the records expire", function()
		simulation.HitDelivered:Fire(makeHit())
		simulation.Stepped:Fire(LINGER_SECONDS)

		expect(#visualizeCombatEvents(recorder)).toBe(0)
	end)
end)
