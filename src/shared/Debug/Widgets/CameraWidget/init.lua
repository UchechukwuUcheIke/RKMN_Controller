--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNCameraFolder = ReplicatedStorage.Gameplay.RKMNCamera
local RKMNCameraFacade = require(RKMNCameraFolder.RKMNCameraFacade)
local CameraZone = require(RKMNCameraFolder.Data.CameraZone)
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local CameraWidget = setmetatable({}, { __index = Widget })
CameraWidget.__index = CameraWidget

type RKMNCameraFacade = RKMNCameraFacade.RKMNCameraFacade
type CameraZone = CameraZone.CameraZone
type DataRow = DataRow.DataRow

const NONE_TEXT = "None"

type CameraWidgetData = Widget.WidgetData & {
	_camera: RKMNCameraFacade,
	_zoneRow: DataRow,
	_zoneTypeRow: DataRow,
	_verticalFollowRow: DataRow,
	_positionRow: DataRow,
}

type CameraWidgetPrototype = typeof(CameraWidget)

export type CameraWidget = typeof(setmetatable(
	{} :: CameraWidgetData,
	{} :: CameraWidgetPrototype
))

function CameraWidget.new(camera: RKMNCameraFacade): CameraWidget
	local self = setmetatable(Widget.new("CameraWidget", "CAMERA") :: any, CameraWidget) :: CameraWidget
	self._camera = camera
	self:_createDataRows()

	return self
end

local function findActiveZone(camera: RKMNCameraFacade): CameraZone?
	local tracker = camera.CameraZoneTracker
	local zoneId = tracker:GetActiveCameraZoneId()
	if not zoneId then
		return nil
	end

	return tracker:GetCameraZone(zoneId)
end

local function describeVerticalFollow(zone: CameraZone?): string
	local railConstraints = zone and (zone :: any).RailConstraints
	if not railConstraints then
		return NONE_TEXT
	end

	return railConstraints.VerticalFollow
end

function CameraWidget.Render(self: CameraWidget): ()
	local zone = findActiveZone(self._camera)
	local position = self._camera:GetPosition()

	self._zoneRow:UpdateValue(if zone then zone.Id else NONE_TEXT)
	self._zoneTypeRow:UpdateValue(if zone then zone.Type else NONE_TEXT)
	self._verticalFollowRow:UpdateValue(describeVerticalFollow(zone))
	self._positionRow:UpdateValue(string.format("%.2f, %.2f", position.X, position.Y))
end

function CameraWidget._createDataRows(self: CameraWidget): ()
	self._zoneRow = self:AddRow("Zone", NONE_TEXT)
	self._zoneTypeRow = self:AddRow("Zone Type", NONE_TEXT)
	self._verticalFollowRow = self:AddRow("Vertical Follow", NONE_TEXT)
	self._positionRow = self:AddRow("Position", "0.00, 0.00")
end

table.freeze(CameraWidget)

return CameraWidget
