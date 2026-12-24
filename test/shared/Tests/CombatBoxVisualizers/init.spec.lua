--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local DamageTemplate = require(ReplicatedStorage.Gameplay.Combat.Data.DamageTemplate)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local Hitbox = require(ReplicatedStorage.Gameplay.Combat.Hitbox.Hitbox)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)
local Hurtbox = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.Hurtbox)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local visualizeHitboxes = require(ReplicatedStorage.Debug.Visualizers.HitboxVisualizer)
local visualizeHurtboxes = require(ReplicatedStorage.Debug.Visualizers.HurtboxVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)
local Team = require(ReplicatedStorage.Gameplay.Combat.Data.Team)

local function makeHurtbox(team, center)
	return Hurtbox.new({
		OwnerId = 1,
		Team = team,
		Center = center,
		Size = Vector2.new(4, 6),
		Receive = function()
			return HitResult.Applied
		end,
	})
end

local function makeHitbox(team, center)
	return Hitbox.new({
		OwnerId = 1,
		Team = team,
		Center = center,
		Size = Vector2.new(2, 2),
		Damage = DamageTemplate.new({ Amount = 1 }),
		Direction = Direction.Right,
	})
end

describe("HurtboxVisualizer", function()
	local registry

	beforeEach(function()
		registry = HurtboxRegistry.new()
	end)

	it("boxes each enabled hurtbox in the hurtbox color", function()
		local center = Vector2.new(5, 1)
		registry:Register(makeHurtbox(Team.Enemy, center))

		local boxes = visualizeHurtboxes(registry)

		expect(#boxes).toBe(1)
		expect(boxes[1].Center).toEqual(center)
		expect(boxes[1].Size).toEqual(Vector2.new(4, 6))
		expect(boxes[1].Color).toEqual(BoxColors.Hurtbox)
	end)

	it("uses the same color for player and enemy hurtboxes", function()
		registry:Register(makeHurtbox(Team.Enemy, Vector2.new(5, 1)))
		registry:Register(makeHurtbox(Team.Player, Vector2.zero))

		for _, box in visualizeHurtboxes(registry) do
			expect(box.Color).toEqual(BoxColors.Hurtbox)
		end
	end)

	it("skips disabled hurtboxes", function()
		local hurtbox = makeHurtbox(Team.Enemy, Vector2.zero)
		hurtbox.Enabled = false
		registry:Register(hurtbox)

		expect(#visualizeHurtboxes(registry)).toBe(0)
	end)

	it("follows a hurtbox as it moves", function()
		local destination = Vector2.new(9, 2)
		local hurtbox = makeHurtbox(Team.Enemy, Vector2.zero)
		registry:Register(hurtbox)
		hurtbox:MoveTo(destination)

		expect(visualizeHurtboxes(registry)[1].Center).toEqual(destination)
	end)
end)

describe("HitboxVisualizer", function()
	local registry

	beforeEach(function()
		registry = HitboxRegistry.new()
	end)

	it("boxes each enabled hitbox in the hitbox color", function()
		local center = Vector2.new(2, 3)
		registry:Register(makeHitbox(Team.Player, center))

		local boxes = visualizeHitboxes(registry)

		expect(#boxes).toBe(1)
		expect(boxes[1].Center).toEqual(center)
		expect(boxes[1].Color).toEqual(BoxColors.Hitbox)
	end)

	it("skips disabled hitboxes", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		hitbox.Enabled = false
		registry:Register(hitbox)

		expect(#visualizeHitboxes(registry)).toBe(0)
	end)

	it("adds a swept box when the hitbox moved this step", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		registry:Register(hitbox)
		hitbox:MoveTo(Vector2.new(10, 0))

		expect(#visualizeHitboxes(registry)).toBe(2)
	end)

	it("adds no swept box for a hitbox that did not move", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		registry:Register(hitbox)
		hitbox:Teleport(Vector2.new(10, 0))

		expect(#visualizeHitboxes(registry)).toBe(1)
	end)
end)
