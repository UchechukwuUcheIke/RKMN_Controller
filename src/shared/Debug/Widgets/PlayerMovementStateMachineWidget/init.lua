--!strict
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PlayerMovementStateMachine = require(RKMNControllerFolder.PlayerMovementStateMachine)

local PlayerMovementStateMachineWidget = setmetatable({}, { __index = Widget })
PlayerMovementStateMachineWidget.__index = PlayerMovementStateMachineWidget

type PlayerMovementStateMachine = PlayerMovementStateMachine.PlayerMovementStateMachine
type DataRow = DataRow.DataRow

type PlayerMovementStateMachineWidgetData = Widget.WidgetData & {
    _stateMachine: PlayerMovementStateMachine,
    _currentStateRow: DataRow,
    _previousStateRow: DataRow
}

type PlayerMovementStateMachineWidgetPrototype = typeof(PlayerMovementStateMachineWidget)

export type PlayerMovementStateMachineWidget = typeof(setmetatable(
    {} :: PlayerMovementStateMachineWidgetData,
    {} :: PlayerMovementStateMachineWidgetPrototype
))

function PlayerMovementStateMachineWidget.new(stateMachine: PlayerMovementStateMachine): PlayerMovementStateMachineWidget
	local self = setmetatable(Widget.new("PlayerMovementStateMachineWidget", "MOVEMENT") :: any, PlayerMovementStateMachineWidget) :: PlayerMovementStateMachineWidget
	self._stateMachine = stateMachine
	self:_createDataRows()

	return self
end

function PlayerMovementStateMachineWidget.Render(self: PlayerMovementStateMachineWidget)
    local currentState: string = tostring(self._stateMachine.CurrentStateId)
    self._currentStateRow:UpdateValue(currentState)
    local previousState: string = tostring(self._stateMachine.Context.PreviousStateId or "None")
    self._previousStateRow:UpdateValue(previousState)
end

function PlayerMovementStateMachineWidget._createDataRows(self: PlayerMovementStateMachineWidget): ()
	self._currentStateRow = self:AddRow("Current State", "None")
	self._previousStateRow = self:AddRow("Previous State", "None")
end

table.freeze(PlayerMovementStateMachineWidget)

return PlayerMovementStateMachineWidget