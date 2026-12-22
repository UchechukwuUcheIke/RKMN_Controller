--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNCameraFolder = ReplicatedStorage.Gameplay.RKMNCamera
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)
local CameraZone = require(RKMNCameraFolder.Data.CameraZone)
local CameraZoneRegistry = require(RKMNCameraFolder.CameraZoneRegistry)
local CameraZoneTracker = require(RKMNCameraFolder.CameraZoneTracker)
local CameraTargetSmoother = require(RKMNCameraFolder.CameraTargetSmoother)
local RKMNCameraFacade = require(RKMNCameraFolder.RKMNCameraFacade)

type CameraZone = CameraZone.CameraZone
type RKMNCameraFacade = RKMNCameraFacade.RKMNCameraFacade

local RKMNCameraBuilder = {}

local function indexById(zones: { CameraZone }): { [string]: CameraZone }
    local zonesById: { [string]: CameraZone } = {}
    for _, zone in zones do
        zonesById[zone.Id] = zone
    end
    return zonesById
end

function RKMNCameraBuilder.Build(camera: Camera): RKMNCameraFacade
    local tracker = CameraZoneTracker.new()
    local zones = indexById(CameraZoneRegistry)
    tracker:SetZones(zones)

    local smoother = CameraTargetSmoother.new()
    local facade = RKMNCameraFacade.new(camera, tracker, smoother)

    local runServiceAdapter = RunServiceAdapter.new("RKMNCamera", RenderPriorities.Camera, function(dt: number)
        facade:Step(dt)
    end)

    facade:Enable()
    runServiceAdapter:Start()

    return facade
end

return RKMNCameraBuilder
