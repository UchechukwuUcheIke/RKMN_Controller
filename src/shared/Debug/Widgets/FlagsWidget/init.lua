--!strict
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local FlagsWidget = setmetatable({}, { __index = Widget })
FlagsWidget.__index = FlagsWidget

type DataRow = DataRow.DataRow

type FlagsWidgetData = Widget.WidgetData & {
    _flagRows: { [string]: DataRow }
}

type FlagsWidgetPrototype = typeof(FlagsWidget)

export type FlagsWidget = typeof(setmetatable(
    {} :: FlagsWidgetData,
    {} :: FlagsWidgetPrototype
))

function FlagsWidget.new(): FlagsWidget
	local self = setmetatable(Widget.new("FlagsWidget") :: any, FlagsWidget) :: FlagsWidget
	self._flagRows = {}

	return self
end

function FlagsWidget.Render(self: FlagsWidget, flags: { [string]: any })
    -- TODO
end

return FlagsWidget