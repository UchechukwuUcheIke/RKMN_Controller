--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DebuggerFolder = script.Parent
local DebugInput = require(DebuggerFolder.DebugInput)
local DebugUI = require(DebuggerFolder.DebugUI)
local CombatRecorder = require(DebuggerFolder.CombatRecorder)
local VisualizerRenderer = require(DebuggerFolder.Visualizer.VisualizerRenderer)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

type DebugInput = DebugInput.DebugInput
type DebugUI = DebugUI.DebugUI
type CombatRecorder = CombatRecorder.CombatRecorder
type VisualizerRenderer = VisualizerRenderer.VisualizerRenderer
type RunServiceAdapter = RunServiceAdapter.RunServiceAdapter
type Connection = { Disconnect: (self: any) -> () }

export type DebugFacadeDependencies = {
	DebugInput: DebugInput,
	CombatRecorder: CombatRecorder,
	UserInterface: DebugUI,
	Visualizers: { VisualizerRenderer },
	RenderLoop: RunServiceAdapter,
}

local DebugFacade = {}
DebugFacade.__index = DebugFacade
DebugFacade.ClassName = "DebugFacade"

type DebugFacadeData = {
	_isActive: boolean,
	_userInterface: DebugUI,
	_combatRecorder: CombatRecorder,
	_visualizers: { VisualizerRenderer },
	_renderLoop: RunServiceAdapter,
	_toggleConnection: Connection?,
}

type DebugFacadePrototype = typeof({__index = DebugFacade})

export type DebugFacade = typeof(setmetatable(
	{} :: DebugFacadeData,
	{} :: DebugFacadePrototype
))

function DebugFacade.new(dependencies: DebugFacadeDependencies): DebugFacade
	local data: DebugFacadeData = {
		_isActive = false,
		_userInterface = dependencies.UserInterface,
		_combatRecorder = dependencies.CombatRecorder,
		_visualizers = dependencies.Visualizers,
		_renderLoop = dependencies.RenderLoop,
		_toggleConnection = nil,
	}

	local self = setmetatable(data, DebugFacade)
	self:_bindToggleSignal(dependencies.DebugInput)

	return self
end

function DebugFacade._bindToggleSignal(self: DebugFacade, debugInput: DebugInput): ()
	self._toggleConnection = debugInput.OnDebugToggled:Connect(function()
		self:Toggle()
	end)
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
	if self._toggleConnection then
		self._toggleConnection:Disconnect()
	end
	self._userInterface:Destroy()
	for _, visualizer in self._visualizers do
		visualizer:Destroy()
	end
	self._combatRecorder:Destroy()
	self._renderLoop:Destroy()
end

return DebugFacade
