--!strict
local DoubleTapDetector = {}
DoubleTapDetector.__index = DoubleTapDetector

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local RKMNControllerFolder = GameplayFolder.RKMNController
local TimerRegistryModule = require(RKMNControllerFolder.TimerRegistry)
local TimerID = require(RKMNControllerFolder.TimerIDs)
local MovementConfig = require(RKMNControllerFolder.MovementConfig)
type TimerRegistry = TimerRegistryModule.TimerRegistry

type DoubleTapDetectorData = {
    _timerRegistry: TimerRegistry,
    _lastTappedAction: string?
}

export type DoubleTapDetector = typeof(setmetatable({} :: DoubleTapDetectorData, DoubleTapDetector))

function DoubleTapDetector.new(timerRegistry: TimerRegistry): DoubleTapDetector
    local self = setmetatable({}, DoubleTapDetector)

    self._timerRegistry = timerRegistry
    self._lastTappedAction = nil

    return self :: DoubleTapDetector
end

function DoubleTapDetector._isSecondTap(self: DoubleTapDetector, actionName: string): boolean
    local isWindowOpen = not self._timerRegistry:IsComplete(TimerID.DoubleTapWindow)
    return isWindowOpen and self._lastTappedAction == actionName
end

function DoubleTapDetector._openWindow(self: DoubleTapDetector, actionName: string): ()
    self._lastTappedAction = actionName
    self._timerRegistry:StartTimer(TimerID.DoubleTapWindow, MovementConfig.DoubleTapWindow)
end

function DoubleTapDetector.RegisterTap(self: DoubleTapDetector, actionName: string): boolean
    if self:_isSecondTap(actionName) then
        self:Reset()
        return true
    end

    self:_openWindow(actionName)
    return false
end

function DoubleTapDetector.Reset(self: DoubleTapDetector): ()
    self._lastTappedAction = nil
    self._timerRegistry:Cancel(TimerID.DoubleTapWindow)
end

function DoubleTapDetector.Destroy(self: DoubleTapDetector): ()
    self:Reset()
    setmetatable(self :: any, nil)
    table.freeze(self)
end

table.freeze(DoubleTapDetector)
return DoubleTapDetector
