--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local CameraZone = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZone)
local visualizeCameraZones = require(ReplicatedStorage.Debug.Visualizers.CameraZoneVisualizer)
local BoxColors = require(ReplicatedStorage.Debug.Data.BoxColors)

describe("CameraZoneVisualizer", function()
	local boxes

	beforeEach(function()
		boxes = visualizeCameraZones({
			CameraZone.createRailCameraZone("Rail", Vector3.new(10, 5, 0), Vector3.new(20, 8, 4), Vector3.new(0, 4, 30)),
			CameraZone.createLockedCameraZone("Locked", Vector3.new(-40, 0, 0), Vector3.new(16, 12, 4), CFrame.new()),
			CameraZone.createRailCameraZone("Huge", Vector3.zero, Vector3.new(100000, 100000, 100000), Vector3.new(0, 4, 30)),
		})
	end)

	it("boxes each zone's bounds with a color per zone type", function()
		expect(boxes[1].Center).toEqual(Vector2.new(10, 5))
		expect(boxes[1].Color).toEqual(BoxColors.RailCameraZone)
		expect(boxes[2].Color).toEqual(BoxColors.LockedCameraZone)
	end)

	it("leaves out catch-all zones", function()
		expect(#boxes).toBe(2)
	end)
end)
