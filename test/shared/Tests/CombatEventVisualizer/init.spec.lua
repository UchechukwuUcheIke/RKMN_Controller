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
local CombatEventVisualizer = require(ReplicatedStorage.Debug.CombatEventVisualizer)
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)
local HitResult = require(ReplicatedStorage.Gameplay.Combat.Hurtbox.HitResult)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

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
	local world
	local simulation
	local recorder
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		simulation = {
			HitDelivered = Signal.new(),
			Stepped = Signal.new(),
			Projectiles = { ProjectileDespawned = Signal.new() },
		}
		recorder = CombatRecorder.new(simulation, 0.5)
		visualizer = CombatEventVisualizer.new(world, recorder)
	end)

	afterEach(function()
		visualizer:Destroy()
		recorder:Destroy()
		world:Destroy()
	end)

	it("draws the swept ghost, the hitbox at contact and the struck hurtbox for a hit", function()
		simulation.HitDelivered:Fire(makeHit())
		visualizer:Render()

		local boxes = visibleBoxes(world.CombatEventVisualizerFolder)
		expect(#boxes).toBe(3)
		expect(boxes[2].CFrame.Position).toEqual(Vector3.new(5, 0, 0))
		expect(boxes[3].CFrame.Position).toEqual(Vector3.new(5, 0, 0))
		expect(boxes[3].Color3).toEqual(BoxColors.HitContact)
	end)

	it("draws a despawned projectile where it ended", function()
		local projectile = {
			Hitbox = {
				Size = Vector2.new(1, 1),
				GetCenter = function()
					return Vector2.new(7, 2)
				end,
			},
		}
		simulation.Projectiles.ProjectileDespawned:Fire(projectile, ProjectileStepOutcome.Blocked)
		visualizer:Render()

		local boxes = visibleBoxes(world.CombatEventVisualizerFolder)
		expect(#boxes).toBe(1)
		expect(boxes[1].CFrame.Position).toEqual(Vector3.new(7, 2, 0))
		expect(boxes[1].Color3).toEqual(BoxColors.Despawn)
	end)

	it("fades a record as it ages", function()
		simulation.HitDelivered:Fire(makeHit())
		visualizer:Render()
		local freshTransparency = visibleBoxes(world.CombatEventVisualizerFolder)[3].Transparency

		simulation.Stepped:Fire(0.25)
		visualizer:Render()
		local agedTransparency = visibleBoxes(world.CombatEventVisualizerFolder)[3].Transparency

		expect(agedTransparency).toBeGreaterThan(freshTransparency)
	end)

	it("hides everything once the records expire", function()
		simulation.HitDelivered:Fire(makeHit())
		simulation.Stepped:Fire(0.5)
		visualizer:Render()

		expect(#visibleBoxes(world.CombatEventVisualizerFolder)).toBe(0)
	end)

	it("hides everything on Hide", function()
		simulation.HitDelivered:Fire(makeHit())
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.CombatEventVisualizerFolder)).toBe(0)
	end)
end)
