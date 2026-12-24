--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PhysicsResolverFacade = require(RKMNControllerFolder.PhysicsResolver.PhysicsResolverFacade)
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local PhysicsWidget = setmetatable({}, { __index = Widget })
PhysicsWidget.__index = PhysicsWidget

type PhysicsResolverFacade = PhysicsResolverFacade.PhysicsResolverFacade
type DataRow = DataRow.DataRow

type PhysicsWidgetData = Widget.WidgetData & {
	_physicsResolver: PhysicsResolverFacade,
	_positionRow: DataRow,
	_velocityRow: DataRow,
	_facingDirectionRow: DataRow
}

type PhysicsWidgetPrototype = typeof(PhysicsWidget)

export type PhysicsWidget = typeof(setmetatable(
	{} :: PhysicsWidgetData,
	{} :: PhysicsWidgetPrototype
))

function PhysicsWidget.new(physicsResolver: PhysicsResolverFacade): PhysicsWidget
	local self = setmetatable(Widget.new("PhysicsWidget", "PHYSICS") :: any, PhysicsWidget) :: PhysicsWidget
	self._physicsResolver = physicsResolver
	self:_createDataRows()

	return self
end

local function describeVector(vector: Vector2 | Vector3): string
	return string.format("%.2f, %.2f", (vector :: any).X, (vector :: any).Y)
end

function PhysicsWidget.Render(self: PhysicsWidget)
	local physicsResolver: PhysicsResolverFacade = self._physicsResolver
	self._positionRow:UpdateValue(describeVector(physicsResolver:GetPosition()))
	self._velocityRow:UpdateValue(describeVector(physicsResolver:GetVelocity()))
	self._facingDirectionRow:UpdateValue(tostring(physicsResolver:GetFacingDirection()))
end

function PhysicsWidget._createDataRows(self: PhysicsWidget): ()
	self._positionRow = self:AddRow("Position", "0.00, 0.00")
	self._velocityRow = self:AddRow("Velocity", "0.00, 0.00")
	self._facingDirectionRow = self:AddRow("Facing Direction", "")
end

table.freeze(PhysicsWidget)

return PhysicsWidget