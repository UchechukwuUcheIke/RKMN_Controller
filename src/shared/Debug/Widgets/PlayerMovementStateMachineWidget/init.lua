--!strict
local PlayerMovementStateMachineWidget = {}
PlayerMovementStateMachineWidget.__index = PlayerMovementStateMachineWidget

local WidgetsFolder = script.Parent
local DataRow = require(WidgetsFolder.DataRow)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local PlayerMovementStateMachine = require(RKMNControllerFolder.PlayerMovementStateMachine)

type PlayerMovementStateMachine = PlayerMovementStateMachine.PlayerMovementStateMachine
type DataRow = DataRow.DataRow

type PlayerMovementStateMachineWidgetData = {
    IsMounted: boolean,
    _stateMachine: PlayerMovementStateMachine,
    _canvas: Frame,
    _currentStateRow: DataRow,
    _previousStateRow: DataRow
}

type PlayerMovementStateMachineWidgetPrototype = typeof(PlayerMovementStateMachineWidget)

export type PlayerMovementStateMachineWidget = typeof(setmetatable(
    {} :: PlayerMovementStateMachineWidgetData,
    {} :: PlayerMovementStateMachineWidgetPrototype
))

function PlayerMovementStateMachineWidget.new(stateMachine: PlayerMovementStateMachine): PlayerMovementStateMachineWidget

    local data = {
        IsMounted = false,
        _stateMachine = stateMachine,
    } :: PlayerMovementStateMachineWidgetData

    local self = setmetatable(data, PlayerMovementStateMachineWidget)
    self:_createUI()

    return self
end

function PlayerMovementStateMachineWidget.MountTo(self: PlayerMovementStateMachineWidget, layerCollector: Instance): ()
    self._canvas.Parent = layerCollector
    self.IsMounted = true
end

function PlayerMovementStateMachineWidget.Dismount(self: PlayerMovementStateMachineWidget): ()
    self._canvas.Parent = nil
    self.IsMounted = false
end

function PlayerMovementStateMachineWidget.Render(self: PlayerMovementStateMachineWidget)
    local currentState: string = tostring(self._stateMachine.CurrentStateId)
    self._currentStateRow:UpdateValue(currentState)
    local previousState: string = tostring(self._stateMachine.Context.PreviousStateId or "None")
    self._previousStateRow:UpdateValue(previousState)
end

function PlayerMovementStateMachineWidget:Destroy()
    self._currentStateRow:Destroy()
    self._previousStateRow:Destroy()
    self._canvas:Destroy()
    setmetatable(self :: any, nil)
    table.freeze(self)
end

function PlayerMovementStateMachineWidget._createDataRows(self: PlayerMovementStateMachineWidget): ()
    self._currentStateRow = DataRow.new("Current State", "None")
    self._currentStateRow:MountTo(self._canvas)
    
    self._previousStateRow = DataRow.new("Previous State", "None")
    self._previousStateRow:MountTo(self._canvas)
end

function PlayerMovementStateMachineWidget._createCanvas(self: PlayerMovementStateMachineWidget): ()
    self._canvas = Instance.new("Frame")
    self._canvas.Name = "PlayerMovementStateMachineWidget"
    self._canvas.BackgroundTransparency = 1
end

function PlayerMovementStateMachineWidget._createListLayout(self: PlayerMovementStateMachineWidget): ()
    local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = self._canvas
    listLayout.FillDirection = Enum.FillDirection.Vertical
    listLayout.ItemLineAlignment = Enum.ItemLineAlignment.Automatic
    listLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
	listLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
end

function PlayerMovementStateMachineWidget._createUI(self: PlayerMovementStateMachineWidget): ()
    self:_createCanvas()
    self:_createListLayout()
    self:_createDataRows()
end

table.freeze(PlayerMovementStateMachineWidget)

return PlayerMovementStateMachineWidget