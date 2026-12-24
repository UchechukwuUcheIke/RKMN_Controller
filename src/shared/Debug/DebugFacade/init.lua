--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DebuggerFolder = script.Parent
local DebugInputHandler = require(DebuggerFolder.DebugInputHandler)
local DebugUI = require(DebuggerFolder.DebugUI)
local CombatRecorder = require(DebuggerFolder.CombatRecorder)
local VisualizerRenderer = require(DebuggerFolder.Visualizer.VisualizerRenderer)
local StepRequester = require(DebuggerFolder.StepRequester)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

type StepRequester = StepRequester.StepRequester
type PauseRequester = PauseRequester.PauseRequester
type DebugInputHandler = DebugInputHandler.InputHandler
type DebugUI = DebugUI.DebugUI
type CombatRecorder = CombatRecorder.CombatRecorder
type VisualizerRenderer = VisualizerRenderer.VisualizerRenderer
type RunServiceAdapter = RunServiceAdapter.RunServiceAdapter
type Connection = { Disconnect: (self: any) -> () }

export type DebugFacadeDependencies = {
	InputHandler: DebugInputHandler,
	CombatRecorder: CombatRecorder,
	UserInterface: DebugUI,
	Visualizers: { VisualizerRenderer },
	PauseRequester: PauseRequester,
	StepRequester: StepRequester,
	RenderLoop: RunServiceAdapter,
}

local DebugFacade = {}
DebugFacade.__index = DebugFacade
DebugFacade.ClassName = "DebugFacade"

type DebugFacadeData = {
	_isActive: boolean,
	_pauseRequester: PauseRequester,
	_stepRequester: StepRequester,
	_inputHandler: DebugInputHandler,
	_userInterface: DebugUI,
	_combatRecorder: CombatRecorder,
	_visualizers: { VisualizerRenderer },
	_renderLoop: RunServiceAdapter,
	_connections: {Connection},
}

type DebugFacadePrototype = typeof({__index = DebugFacade})

export type DebugFacade = typeof(setmetatable(
	{} :: DebugFacadeData,
	{} :: DebugFacadePrototype
))

function DebugFacade.new(dependencies: DebugFacadeDependencies): DebugFacade
	local data: DebugFacadeData = {
		_isActive = false,
		_pauseRequester = dependencies.PauseRequester,
		_stepRequester = dependencies.StepRequester,
		_inputHandler = dependencies.InputHandler,
		_userInterface = dependencies.UserInterface,
		_combatRecorder = dependencies.CombatRecorder,
		_visualizers = dependencies.Visualizers,
		_renderLoop = dependencies.RenderLoop,
		_connections = {},
	}

	local self = setmetatable(data, DebugFacade)
	self:_bindInputSignals()
	self._inputHandler:Enable()

	return self
end

function DebugFacade._handlePauseToggled(self: DebugFacade): ()
	if not self._isActive then
		return
	end

	self._pauseRequester:Toggle()
end

function DebugFacade._handleOnStepForward(self: DebugFacade): ()
	if not self._isActive then
		return
	end

	self._stepRequester:RequestStep()
end

function DebugFacade._bindInputSignals(self: DebugFacade): ()
	table.insert(self._connections, self._inputHandler.OnDebugToggled:Connect(function()
		self:Toggle()
	end))

	table.insert(self._connections, self._inputHandler.OnPauseToggled:Connect(function()
		self:_handlePauseToggled()
	end))

	table.insert(self._connections, self._inputHandler.OnStepForward:Connect(function()
		self:_handleOnStepForward()
	end))
end

function DebugFacade._unbindSignals(self: DebugFacade): ()
	for _, connection: Connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

function DebugFacade.Toggle(self: DebugFacade): ()
	if self._isActive then
		self:Disable()
	else
		self:Enable()
	end
end

function DebugFacade.IsActive(self: DebugFacade): boolean
	return self._isActive
end

function DebugFacade._enableSubmodules(self: DebugFacade): ()
	self._userInterface:Enable()
end

function DebugFacade.Enable(self: DebugFacade): ()
	if self._isActive then
		return
	end

	self._isActive = true
	self:_enableSubmodules()
	self._renderLoop:Start()
end

function DebugFacade._disableSubmodules(self: DebugFacade): ()
	self._userInterface:Disable()
	for _, visualizer in self._visualizers do
		visualizer:Hide()
	end
end

function DebugFacade.Disable(self: DebugFacade): ()
	if not self._isActive then
		return
	end

	self._isActive = false
	self._renderLoop:Stop()
	self:_disableSubmodules()
end

function DebugFacade.Update(self: DebugFacade, dt: number): ()
	self._userInterface:Render()
	for _, visualizer in self._visualizers do
		visualizer:Render()
	end
end

function DebugFacade.Destroy(self: DebugFacade)
	self:Disable()
	self:_unbindSignals()
	self._inputHandler:Destroy()
	self._userInterface:Destroy()
	for _, visualizer in self._visualizers do
		visualizer:Destroy()
	end
	self._combatRecorder:Destroy()
	self._renderLoop:Destroy()
end

return DebugFacade
