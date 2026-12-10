--!strict
local PhysicsWidget = {}
PhysicsWidget.__index = PhysicsWidget

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PhysicsResolverFacade = require(RKMNControllerFolder.PhysicsResolver.PhysicsResolverFacade)
local WidgetsFolder = script.Parent
local DataRow = require(WidgetsFolder.DataRow)

type PhysicsResolverFacade = PhysicsResolverFacade.PhysicsResolverFacade
type DataRow = DataRow.DataRow

type PhysicsWidgetData = {
	IsMounted: boolean,
	_physicsResolver: PhysicsResolverFacade,
	_canvas: Frame,
	_positionXRow: DataRow,
	_positionYRow: DataRow,
	_velocityXRow: DataRow,
	_velocityYRow: DataRow,
	_facingDirectionRow: DataRow
}

type PhysicsWidgetPrototype = typeof(PhysicsWidget)

export type PhysicsWidget = typeof(setmetatable(
	{} :: PhysicsWidgetData,
	{} :: PhysicsWidgetPrototype
))

function PhysicsWidget.new(physicsResolver: PhysicsResolverFacade): PhysicsWidget
	local data = {
		IsMounted = false,
		_physicsResolver = physicsResolver,
	} :: PhysicsWidgetData

	local self = setmetatable(data, PhysicsWidget)
	self:_createUI()

	return self
end

function PhysicsWidget.MountTo(self: PhysicsWidget, layerCollector: LayerCollector)
	self._canvas.Parent = layerCollector
	self.IsMounted = true
end

function PhysicsWidget.Render(self: PhysicsWidget)
	local physicsResolver: PhysicsResolverFacade = self._physicsResolver
	self._positionXRow:UpdateValue(string.format("%.2f", physicsResolver:GetPosition().X))
	self._positionYRow:UpdateValue(string.format("%.2f", physicsResolver:GetPosition().Y))
	self._velocityXRow:UpdateValue(string.format("%.2f", physicsResolver:GetVelocity().X))
	self._velocityYRow:UpdateValue(string.format("%.2f", physicsResolver:GetVelocity().Y))
	self._facingDirectionRow:UpdateValue(tostring(physicsResolver:GetFacingDirection()))
end

function PhysicsWidget:Destroy()
	self._canvas:Destroy()
    setmetatable(self :: any, nil)
    table.freeze(self)
end

function PhysicsWidget._createDataRows(self: PhysicsWidget): ()
	self._positionXRow = DataRow.new("Position X", "0.00")
    self._positionXRow:MountTo(self._canvas)
	self._positionYRow = DataRow.new("Position Y", "0.00")
	self._positionYRow:MountTo(self._canvas)
	self._velocityXRow = DataRow.new("Velocity X", "0.00")
    self._velocityXRow:MountTo(self._canvas)
    self._velocityYRow = DataRow.new("Velocity Y", "0.00")
    self._velocityYRow:MountTo(self._canvas)
	self._facingDirectionRow = DataRow.new("Facing Direction", "")
	self._facingDirectionRow:MountTo(self._canvas)
end

function PhysicsWidget._createCanvas(self: PhysicsWidget): ()
    self._canvas = Instance.new("Frame")
    self._canvas.Name = "PhysicsWidget"
    self._canvas.BackgroundTransparency = 1
end

function PhysicsWidget._createListLayout(self: PhysicsWidget): ()
	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = self._canvas
    listLayout.FillDirection = Enum.FillDirection.Vertical
    listLayout.ItemLineAlignment = Enum.ItemLineAlignment.Automatic
    listLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
	listLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
end

function PhysicsWidget._createUI(self: PhysicsWidget): ()
	self:_createCanvas()
	self:_createListLayout()
	self:_createDataRows()
end

table.freeze(PhysicsWidget)

return PhysicsWidget