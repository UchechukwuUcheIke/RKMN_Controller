--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local StateMachineContext = require(RKMNControllerFolder.StateMachineContext)
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local FlagsWidget = setmetatable({}, { __index = Widget })
FlagsWidget.__index = FlagsWidget

type DataRow = DataRow.DataRow
type StateMachineContext = StateMachineContext.StateMachineContext

type FlagsWidgetData = Widget.WidgetData & {
	_context: StateMachineContext,
	_flagRows: { [string]: DataRow },
}

type FlagsWidgetPrototype = typeof(FlagsWidget)

export type FlagsWidget = typeof(setmetatable(
	{} :: FlagsWidgetData,
	{} :: FlagsWidgetPrototype
))

function FlagsWidget.new(context: StateMachineContext): FlagsWidget
	local self = setmetatable(Widget.new("FlagsWidget", "FLAGS") :: any, FlagsWidget) :: FlagsWidget
	self._context = context
	self._flagRows = {}

	return self
end

function FlagsWidget.Render(self: FlagsWidget): ()
	self:_addRowsForNewFlags()
	self:_updateFlagRows()
end

function FlagsWidget._addRowsForNewFlags(self: FlagsWidget): ()
	for _, flag in self._context:GetActiveFlags() do
		if not self._flagRows[flag] then
			self._flagRows[flag] = self:AddRow(flag, "true")
		end
	end
end

function FlagsWidget._updateFlagRows(self: FlagsWidget): ()
	for flag, row in self._flagRows do
		row:UpdateValue(tostring(self._context:HasFlag(flag)))
	end
end

table.freeze(FlagsWidget)

return FlagsWidget
