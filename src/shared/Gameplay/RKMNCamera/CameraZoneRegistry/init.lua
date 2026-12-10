--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CameraZone = require(ReplicatedStorage.Gameplay.RKMNCamera.Data.CameraZone)

type CameraZone = CameraZone.CameraZone

const DEFAULT_ZONE_SIZE = Vector3.new(100000, 100000, 100000)
const DEFAULT_CAMERA_OFFSET = Vector3.new(0, 4, 30)

local CameraZoneRegistry: { CameraZone } = {
	CameraZone.createRailCameraZone("Default", Vector3.zero, DEFAULT_ZONE_SIZE, DEFAULT_CAMERA_OFFSET),
}

return table.freeze(CameraZoneRegistry)
