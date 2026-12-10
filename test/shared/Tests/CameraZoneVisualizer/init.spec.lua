--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local CameraZone = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZone)
local CameraZoneVisualizer = require(ReplicatedStorage.Debug.CameraZoneVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

local function visibleBoxes(folder)
	local visible = {}
	for _, box in folder:GetChildren() do
		if box.Visible then
			table.insert(visible, box)
		end
	end
	return visible
end

describe("CameraZoneVisualizer", function()
	local world
	local visualizer

	beforeEach(function()
		world = Instance.new("Folder")
		visualizer = CameraZoneVisualizer.new(world, {
			CameraZone.createRailCameraZone("Rail", Vector3.new(10, 5, 0), Vector3.new(20, 8, 4), Vector3.new(0, 4, 30)),
			CameraZone.createLockedCameraZone("Locked", Vector3.new(-40, 0, 0), Vector3.new(16, 12, 4), CFrame.new()),
			CameraZone.createRailCameraZone("Huge", Vector3.zero, Vector3.new(100000, 100000, 100000), Vector3.new(0, 4, 30)),
		})
	end)

	afterEach(function()
		visualizer:Destroy()
		world:Destroy()
	end)

	it("draws each zone's bounds with a color per zone type", function()
		visualizer:Render()

		local boxes = visibleBoxes(world.CameraZoneVisualizerFolder)
		expect(#boxes).toBe(2)
		expect(boxes[1].CFrame.Position.X).toBe(10)
		expect(boxes[1].CFrame.Position.Y).toBe(5)
		expect(boxes[1].Color3).toEqual(BoxColors.RailCameraZone)
		expect(boxes[2].Color3).toEqual(BoxColors.LockedCameraZone)
	end)

	it("does not draw catch-all zones", function()
		visualizer:Render()

		expect(#visibleBoxes(world.CameraZoneVisualizerFolder)).toBe(2)
	end)

	it("hides everything on Hide", function()
		visualizer:Render()
		visualizer:Hide()

		expect(#visibleBoxes(world.CameraZoneVisualizerFolder)).toBe(0)
	end)
end)
