--!strict
local PlayerInputFacade = {}
PlayerInputFacade.__index = PlayerInputFacade

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerInputFolder = script.Parent
local Signal = require(ReplicatedStorage:WaitForChild("DevPackages"):WaitForChild("goodsignal"))

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local Timers = require(ReplicatedStorage.Gameplay.RKMNController.TimerIDs)
local TimerRegistry = require(ReplicatedStorage.Gameplay.RKMNController.TimerRegistry)
local InputAction = require(PlayerInputFolder.InputAction)

local InputActionMerger = require(PlayerInputFolder.InputActionMerger)
local InputBuffer = require(PlayerInputFolder.InputBuffer)
local DirectionResolver = require(PlayerInputFolder.DirectionResolver)
local DoubleTapDetector = require(PlayerInputFolder.DoubleTapDetector)

type Signal = typeof(Signal)
type Direction = Direction.Direction
type TimerRegistry = TimerRegistry.TimerRegistry
type ActionID = InputAction.ActionID
type InputBuffer = InputBuffer.InputBuffer
type DirectionResolver = DirectionResolver.DirectionResolver
type DoubleTapDetector = DoubleTapDetector.DoubleTapDetector
type InputActionMerger = InputActionMerger.InputActionMerger
type Connection = { Disconnect: (self: any) -> () }

type PlayerInputFacadeData = {
    _inputActionMerger: InputActionMerger,
    _jumpBuffer: InputBuffer,
    _dashBuffer: InputBuffer,
    _directionResolver: DirectionResolver,
    _doubleTapDetector: DoubleTapDetector,
    _dashTrigger: ActionID,

    _isEnabled: boolean,
    _isSuspended: boolean,
    _isMenuKeyDisabled: boolean,
    _isTriggerHeld: boolean,

    OnJumpPressed: Signal,
    OnDashPressed: Signal,
    OnTriggerPressed: Signal,
    OnTriggerReleased: Signal,
    OnMenuPressed: Signal,

    _actionConnectionBegan: Connection,
    _actionConnectionEnded: Connection
}

export type PlayerInputFacade = typeof(setmetatable({} :: PlayerInputFacadeData, PlayerInputFacade))

local BUFFER_DURATION = 0.1

function PlayerInputFacade.new(timerRegistry: TimerRegistry, inputActionMerger: InputActionMerger): PlayerInputFacade
    local self = setmetatable({}, PlayerInputFacade)

    self._isEnabled = false
    self._isSuspended = false
    self._isMenuKeyDisabled = false
    self._isTriggerHeld = false

    self._inputActionMerger = inputActionMerger
    self._jumpBuffer = InputBuffer.new(timerRegistry, Timers.JumpBuffer, BUFFER_DURATION)
    self._dashBuffer = InputBuffer.new(timerRegistry, Timers.DashBuffer, BUFFER_DURATION)
    self._directionResolver = DirectionResolver.new()
    self._doubleTapDetector = DoubleTapDetector.new(timerRegistry)
    self._dashTrigger = InputAction.Dash

    self.OnJumpPressed = Signal.new()
    self.OnDashPressed = Signal.new()
    self.OnTriggerPressed = Signal.new()
    self.OnTriggerReleased = Signal.new()
    self.OnMenuPressed = Signal.new()

    self._actionConnectionBegan = self._inputActionMerger.OnActionBegan:Connect(function(actionName: ActionID)
        self:_handleActionBegan(actionName)
    end)

    self._actionConnectionEnded = self._inputActionMerger.OnActionEnded:Connect(function(actionName: ActionID)
        self:_handleActionEnded(actionName)
    end)

    return self :: PlayerInputFacade
end

function PlayerInputFacade._handleMenuButtonPressed(self: PlayerInputFacade): ()
    if not self._isMenuKeyDisabled then
            self.OnMenuPressed:Fire()
    end
end

function PlayerInputFacade._handleJumpButtonPressed(self: PlayerInputFacade): ()
    self._jumpBuffer:Fill()
    self.OnJumpPressed:Fire()
end

function PlayerInputFacade._handleDashButtonPressed(self: PlayerInputFacade): ()
    self._dashTrigger = InputAction.Dash
    self._dashBuffer:Fill()
    self.OnDashPressed:Fire()
end

function PlayerInputFacade._handleDirectionButtonPressed(self: PlayerInputFacade, actionName: ActionID): ()
    if not self._doubleTapDetector:RegisterTap(actionName) then
        return
    end

    self._dashTrigger = actionName
    self._dashBuffer:Fill()
end

function PlayerInputFacade._handleTriggerButtonPressed(self: PlayerInputFacade): ()
    self._isTriggerHeld = true
    self.OnTriggerPressed:Fire()
end

function PlayerInputFacade._handleActionBegan(self: PlayerInputFacade, actionName: ActionID): ()
    if actionName == InputAction.Menu then
        self:_handleMenuButtonPressed()
        return
    end

    if not self:_isGameplayActive() then
        return
    end

    if actionName == InputAction.Jump then
        self:_handleJumpButtonPressed()
    elseif actionName == InputAction.Dash then
        self:_handleDashButtonPressed()
    elseif actionName == InputAction.Left or actionName == InputAction.Right then
        self:_handleDirectionButtonPressed(actionName)
    elseif actionName == InputAction.Shoot then
        self:_handleTriggerButtonPressed()
    end
end

function PlayerInputFacade._handleActionEnded(self: PlayerInputFacade, actionName: ActionID): ()
    if actionName == InputAction.Shoot then
        self:_releaseTrigger()
    end
end

function PlayerInputFacade._releaseTrigger(self: PlayerInputFacade): ()
    if not self._isTriggerHeld then
        return
    end

    self._isTriggerHeld = false
    self.OnTriggerReleased:Fire()
end

function PlayerInputFacade._resolveMovement(self: PlayerInputFacade): ()
    local isLeft = self._inputActionMerger:IsActionHeld(InputAction.Left)
    local isRight = self._inputActionMerger:IsActionHeld(InputAction.Right)
    self._directionResolver:Resolve(isLeft, isRight)
end

function PlayerInputFacade._isGameplayActive(self: PlayerInputFacade): boolean
    return self._isEnabled and not self._isSuspended
end

function PlayerInputFacade._clearGameplayState(self: PlayerInputFacade): ()
    self._jumpBuffer:Consume()
    self._dashBuffer:Consume()
    self._doubleTapDetector:Reset()
    self._dashTrigger = InputAction.Dash
    self._directionResolver:Resolve(false, false)
    self:_releaseTrigger()
end

function PlayerInputFacade.Poll(self: PlayerInputFacade, _deltaTime: number): ()
    if not self:_isGameplayActive() then
        return
    end

    self:_resolveMovement()
end

-- TODO: SetEnabled and SuspendGameplayInput both gate gameplay input, kept as separate flags so the game
-- (hurt, dead, stunned) and the menu cannot re-enable each other. If more event-driven sources appear
-- (cutscenes, dialogue), replace the suspended flag with a count of suspensions, so input resumes only
-- when every Suspend has had its Resume. Callers would not change.

-- The game-state gate (hurt, dead, stunned), set from player state. The menu uses SuspendGameplayInput.
function PlayerInputFacade.SetEnabled(self: PlayerInputFacade, isEnabled: boolean): ()
    self._isEnabled = isEnabled
    if not isEnabled then
        self:_clearGameplayState()
    end
end

function PlayerInputFacade.SuspendGameplayInput(self: PlayerInputFacade): ()
    self._isSuspended = true
    self:_clearGameplayState()
end

function PlayerInputFacade.ResumeGameplayInput(self: PlayerInputFacade): ()
    self._isSuspended = false
end

function PlayerInputFacade.DisableMenuKey(self: PlayerInputFacade): ()
    self._isMenuKeyDisabled = true
end

function PlayerInputFacade.EnableMenuKey(self: PlayerInputFacade): ()
    self._isMenuKeyDisabled = false
end

function PlayerInputFacade.BindVirtualButton(self: PlayerInputFacade, actionName: ActionID, button: GuiButton): ()
    self._inputActionMerger:BindVirtualButton(actionName, button)
end

function PlayerInputFacade.UnbindVirtualButton(self: PlayerInputFacade, actionName: ActionID): ()
    self._inputActionMerger:UnbindVirtualButton(actionName)
end

function PlayerInputFacade.ReleaseVirtualHolds(self: PlayerInputFacade): ()
    self._inputActionMerger:ReleaseAllVirtual()
end

function PlayerInputFacade.GetMoveDirection(self: PlayerInputFacade): Direction
    return self._directionResolver:GetDirection()
end

function PlayerInputFacade.HasBufferedJump(self: PlayerInputFacade): boolean
    return self._jumpBuffer:IsFilled()
end

function PlayerInputFacade.HasBufferedDash(self: PlayerInputFacade): boolean
    return self._dashBuffer:IsFilled()
end

function PlayerInputFacade.IsHoldingJump(self: PlayerInputFacade): boolean
    return self:_isGameplayActive() and self._inputActionMerger:IsActionHeld(InputAction.Jump)
end

function PlayerInputFacade.IsHoldingDash(self: PlayerInputFacade): boolean
    return self:_isGameplayActive() and self._inputActionMerger:IsActionHeld(InputAction.Dash)
end

function PlayerInputFacade.IsHoldingDashTrigger(self: PlayerInputFacade): boolean
    return self:_isGameplayActive() and self._inputActionMerger:IsActionHeld(self._dashTrigger)
end

function PlayerInputFacade.IsCharging(self: PlayerInputFacade): boolean
    return self:_isGameplayActive() and self._inputActionMerger:IsActionHeld(InputAction.Shoot)
end

function PlayerInputFacade.ConsumeJumpBuffer(self: PlayerInputFacade): ()
    self._jumpBuffer:Consume()
end

function PlayerInputFacade.ConsumeDashBuffer(self: PlayerInputFacade): ()
    self._dashBuffer:Consume()
end

function PlayerInputFacade._destroySubcomponents(self: PlayerInputFacade): ()
    self._jumpBuffer:Destroy()
    self._dashBuffer:Destroy()
    self._directionResolver:Destroy()
    self._doubleTapDetector:Destroy()
end

function PlayerInputFacade._unbindEvents(self: PlayerInputFacade): ()
    self._actionConnectionBegan:Disconnect()
    self._actionConnectionEnded:Disconnect()
    self.OnJumpPressed:DisconnectAll()
    self.OnDashPressed:DisconnectAll()
    self.OnTriggerPressed:DisconnectAll()
    self.OnTriggerReleased:DisconnectAll()
    self.OnMenuPressed:DisconnectAll()
end

function PlayerInputFacade.Destroy(self: PlayerInputFacade): ()
    self:_destroySubcomponents()
    self:_unbindEvents()
    setmetatable(self :: any, nil)
    table.freeze(self)
end

table.freeze(PlayerInputFacade)
return PlayerInputFacade
