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
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local CombatWidget = require(ReplicatedStorage.Debug.Widgets.CombatWidget)
local DamageTemplate = require(ReplicatedStorage.Gameplay.Combat.Data.DamageTemplate)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local Hitbox = require(ReplicatedStorage.Gameplay.Combat.Hitbox.Hitbox)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)
local Hurtbox = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.Hurtbox)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)

local function valueOf(widgetCanvas, rowLabel)
	return widgetCanvas["DataRow_" .. rowLabel].ValueLabel.Text
end

local function makeHitbox()
	return Hitbox.new({
		OwnerId = 1,
		Team = Team.Player,
		Center = Vector2.zero,
		Size = Vector2.new(2, 2),
		Damage = DamageTemplate.new({ Amount = 1 }),
		Direction = Direction.Right,
	})
end

local function makeHurtbox()
	return Hurtbox.new({
		OwnerId = 2,
		Team = Team.Enemy,
		Center = Vector2.zero,
		Size = Vector2.new(4, 6),
		Receive = function()
			return HitResult.Applied
		end,
	})
end

describe("CombatWidget", function()
	local simulation
	local recorder
	local widget
	local parent
	local activeProjectiles

	beforeEach(function()
		activeProjectiles = {}
		simulation = {
			HitboxRegistry = HitboxRegistry.new(),
			HurtboxRegistry = HurtboxRegistry.new(),
			HitDelivered = Signal.new(),
			Stepped = Signal.new(),
			Projectiles = {
				ProjectileDespawned = Signal.new(),
				GetActiveProjectiles = function()
					return activeProjectiles
				end,
			},
		}
		recorder = CombatRecorder.new(simulation, 0.5)
		widget = CombatWidget.new(simulation, recorder)
		parent = Instance.new("Frame")
		widget:MountTo(parent)
	end)

	afterEach(function()
		widget:Destroy()
		recorder:Destroy()
		parent:Destroy()
	end)

	it("starts with empty counts and no results", function()
		widget:Render()

		local canvas = parent.CombatWidget
		expect(valueOf(canvas, "Hitboxes")).toBe("0")
		expect(valueOf(canvas, "Hurtboxes")).toBe("0")
		expect(valueOf(canvas, "Projectiles")).toBe("0")
		expect(valueOf(canvas, "Last Hit")).toBe("None")
		expect(valueOf(canvas, "Last Despawn")).toBe("None")
	end)

	it("counts enabled hitboxes, enabled hurtboxes and active projectiles", function()
		simulation.HitboxRegistry:Register(makeHitbox())
		simulation.HurtboxRegistry:Register(makeHurtbox())
		simulation.HurtboxRegistry:Register(makeHurtbox())
		activeProjectiles = { {} }

		widget:Render()

		local canvas = parent.CombatWidget
		expect(valueOf(canvas, "Hitboxes")).toBe("1")
		expect(valueOf(canvas, "Hurtboxes")).toBe("2")
		expect(valueOf(canvas, "Projectiles")).toBe("1")
	end)

	it("shows the last hit's result and contact fraction", function()
		simulation.HitDelivered:Fire(DeliveredHit.new(
			Vector2.zero,
			Vector2.new(10, 0),
			Vector2.new(2, 2),
			0.5,
			Bounds.new(Vector2.new(5, 0), Vector2.new(4, 6)),
			HitResult.Killed
		))

		widget:Render()

		expect(valueOf(parent.CombatWidget, "Last Hit")).toBe("Killed @ 0.50")
	end)

	it("shows the last despawn outcome", function()
		local projectile = {
			Hitbox = {
				Size = Vector2.one,
				GetCenter = function()
					return Vector2.zero
				end,
			},
		}
		simulation.Projectiles.ProjectileDespawned:Fire(projectile, ProjectileStepOutcome.HitWall)

		widget:Render()

		expect(valueOf(parent.CombatWidget, "Last Despawn")).toBe("HitWall")
	end)

	it("keeps showing the last result after its record has expired", function()
		simulation.HitDelivered:Fire(DeliveredHit.new(
			Vector2.zero,
			Vector2.new(10, 0),
			Vector2.new(2, 2),
			0.25,
			Bounds.new(Vector2.new(5, 0), Vector2.new(4, 6)),
			HitResult.Blocked
		))
		simulation.Stepped:Fire(1)

		widget:Render()

		expect(#recorder:GetHits()).toBe(0)
		expect(valueOf(parent.CombatWidget, "Last Hit")).toBe("Blocked @ 0.25")
	end)
end)
