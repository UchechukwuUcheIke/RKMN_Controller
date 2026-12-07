--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local DamageTemplate = require(ReplicatedStorage.Gameplay.Combat.Data.DamageTemplate)
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local Hitbox = require(ReplicatedStorage.Gameplay.Combat.Hitbox.Hitbox)
local HitboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hitbox.HitboxRegistry)
local HitboxVisualizer = require(ReplicatedStorage.Debug.HitboxVisualizer)
local Hurtbox = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.Hurtbox)
local HurtboxRegistry = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HurtboxRegistry)
local HurtboxVisualizer = require(ReplicatedStorage.Debug.HurtboxVisualizer)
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

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("HurtboxVisualizer", function()
	local world
	local registry
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		registry = HurtboxRegistry.new()
		visualizer = HurtboxVisualizer.new(world, registry)
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws each enabled hurtbox in the hurtbox color regardless of team", function()
		registry:Register(makeHurtbox(Team.Enemy, Vector2.new(5, 1)))
		visualizer:Render()

		local boxes = visibleBoxes(world.HurtboxVisualizerFolder)
		expect(#boxes).toBe(1)
		expect(boxes[1].CFrame.Position).toEqual(Vector3.new(5, 1, 0))
		expect(boxes[1].Size.X).toBe(4)
		expect(boxes[1].Size.Y).toBe(6)
		expect(boxes[1].Color3).toEqual(BoxColors.Hurtbox)
	end)

	it("uses the same color for player and enemy hurtboxes", function()
		registry:Register(makeHurtbox(Team.Enemy, Vector2.new(5, 1)))
		registry:Register(makeHurtbox(Team.Player, Vector2.zero))
		visualizer:Render()

		for _, box in visibleBoxes(world.HurtboxVisualizerFolder) do
			expect(box.Color3).toEqual(BoxColors.Hurtbox)
		end
	end)

	it("skips disabled hurtboxes", function()
		local hurtbox = makeHurtbox(Team.Enemy, Vector2.zero)
		hurtbox.Enabled = false
		registry:Register(hurtbox)
		visualizer:Render()

		expect(#visibleBoxes(world.HurtboxVisualizerFolder)).toBe(0)
	end)

	it("follows a hurtbox as it moves", function()
		local hurtbox = makeHurtbox(Team.Enemy, Vector2.zero)
		registry:Register(hurtbox)
		visualizer:Render()
		hurtbox:MoveTo(Vector2.new(9, 2))
		visualizer:Render()

		local boxes = visibleBoxes(world.HurtboxVisualizerFolder)
		expect(boxes[1].CFrame.Position).toEqual(Vector3.new(9, 2, 0))
	end)

	it("hides everything on Hide", function()
		registry:Register(makeHurtbox(Team.Enemy, Vector2.zero))
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.HurtboxVisualizerFolder)).toBe(0)
	end)
end)

describe("HitboxVisualizer", function()
	local world
	local registry
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		registry = HitboxRegistry.new()
		visualizer = HitboxVisualizer.new(world, registry)
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws each enabled hitbox in the hitbox color regardless of team", function()
		registry:Register(makeHitbox(Team.Player, Vector2.new(2, 3)))
		visualizer:Render()

		local boxes = visibleBoxes(world.HitboxVisualizerFolder)
		expect(#boxes).toBe(1)
		expect(boxes[1].CFrame.Position).toEqual(Vector3.new(2, 3, 0))
		expect(boxes[1].Color3).toEqual(BoxColors.Hitbox)
	end)

	it("skips disabled hitboxes", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		hitbox.Enabled = false
		registry:Register(hitbox)
		visualizer:Render()

		expect(#visibleBoxes(world.HitboxVisualizerFolder)).toBe(0)
	end)

	it("adds a swept box when the hitbox moved this step", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		registry:Register(hitbox)
		hitbox:MoveTo(Vector2.new(10, 0))
		visualizer:Render()

		expect(#visibleBoxes(world.HitboxVisualizerFolder)).toBe(2)
	end)

	it("draws no swept box for a hitbox that did not move", function()
		local hitbox = makeHitbox(Team.Player, Vector2.zero)
		registry:Register(hitbox)
		hitbox:Teleport(Vector2.new(10, 0))
		visualizer:Render()

		expect(#visibleBoxes(world.HitboxVisualizerFolder)).toBe(1)
	end)

	it("hides everything on Hide", function()
		registry:Register(makeHitbox(Team.Player, Vector2.zero))
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.HitboxVisualizerFolder)).toBe(0)
	end)
end)
