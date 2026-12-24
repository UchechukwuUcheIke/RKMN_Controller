--!strict
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerInputFacade = require(ReplicatedStorage.Gameplay.Input.PlayerInput.PlayerInputFacade)

local InputWidget = setmetatable({}, { __index = Widget })
InputWidget.__index = InputWidget

type PlayerInputFacade = PlayerInputFacade.PlayerInputFacade
type DataRow = DataRow.DataRow

type InputWidgetData = Widget.WidgetData & {
    _playerInput: PlayerInputFacade,
    _moveDirectionRow: DataRow,
    _isHoldingJumpRow: DataRow
}

type InputWidgetPrototype = typeof(InputWidget)

export type InputWidget = typeof(setmetatable(
    {} :: InputWidgetData,
    {} :: InputWidgetPrototype
))

function InputWidget.new(playerInput: PlayerInputFacade): InputWidget
	local self = setmetatable(Widget.new("InputWidget", "INPUT") :: any, InputWidget) :: InputWidget
	self._playerInput = playerInput
	self:_createDataRows()

	return self
end

function InputWidget.Render(self: InputWidget)
    self._moveDirectionRow:UpdateValue(tostring(self._playerInput:GetMoveDirection()))
    self._isHoldingJumpRow:UpdateValue(tostring(self._playerInput:IsHoldingJump()))
end

function InputWidget._createDataRows(self: InputWidget): ()
	self._moveDirectionRow = self:AddRow("Move Direction", "0")
	self._isHoldingJumpRow = self:AddRow("Holding Jump", "false")
end

table.freeze(InputWidget)

return InputWidget