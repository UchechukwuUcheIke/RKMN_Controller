--!strict
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DevPackages = ReplicatedStorage.DevPackages
local Signal = require(DevPackages.goodsignal)

local DebuggerFolder = script.Parent
local KeyBindings = require(DebuggerFolder.KeyBindings)

local DebugInput = {}
DebugInput.__index = DebugInput

type Signal = typeof(Signal)

type DebugInputData = {
	OnDebugToggled: Signal,
	OnPauseToggled: Signal,
    OnStepForward: Signal,
    _inputConnection: RBXScriptConnection?
}

type DebugInputPrototype = typeof(DebugInput)

type KeyBindings = KeyBindings.KeyBindings

export type DebugInput = typeof(setmetatable(
	{} :: DebugInputData,
	{} :: DebugInputPrototype
))

function DebugInput.new(): DebugInput
	local self = setmetatable({}, DebugInput)
	
	self.OnDebugToggled = Signal.new()
	self.OnPauseToggled = Signal.new()
	self.OnStepForward = Signal.new()
	self._inputConnection = nil :: RBXScriptConnection?
	
	return self
end

function checkIsKeyPressed(keyCode: Enum.KeyCode, keyBindings: KeyBindings): boolean
    return keyBindings[keyCode] ~= nil
end

function DebugInput._handleInputBegan(self: DebugInput, input: InputObject, gameProcessed: boolean): ()
    if gameProcessed then
        return
    end
		
	if checkIsKeyPressed(input.KeyCode, KeyBindings.ToggleDebug) then
		self.OnDebugToggled:Fire()
	elseif checkIsKeyPressed(input.KeyCode, KeyBindings.Pause) then
		self.OnPauseToggled:Fire()
	elseif checkIsKeyPressed(input.KeyCode, KeyBindings.StepForward) then
		self.OnStepForward:Fire()
	end
end

function DebugInput.Enable(self: DebugInput): ()
	if self._inputConnection then
        return
    end
	
	self._inputConnection = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		self:_handleInputBegan(input, gameProcessed)
	end)
end

function DebugInput.Disable(self: DebugInput): ()
	if not self._inputConnection then
		return
	end

    self._inputConnection:Disconnect()
	self._inputConnection = nil
end

function DebugInput.Destroy(self: DebugInput): ()
	self:Disable()
	self.OnDebugToggled:Destroy()
	self.OnPauseToggled:Destroy()
	self.OnStepForward:Destroy()
end

return DebugInput

