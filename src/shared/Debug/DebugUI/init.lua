--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local RKMNControllerFacade = require(RKMNControllerFolder.RKMNControllerFacade)

local DebugModuleFolder = script.Parent
local DebugPanel = require(DebugModuleFolder.DebugPanel)
local WidgetsFolder = DebugModuleFolder.Widgets
local PhysicsWidget = require(WidgetsFolder.PhysicsWidget)
local InputWidget = require(WidgetsFolder.InputWidget)
local PlayerMovementStateMachineWidget = require(WidgetsFolder.PlayerMovementStateMachineWidget)
local FlagsWidget = require(WidgetsFolder.FlagsWidget)
local CombatWidget = require(WidgetsFolder.CombatWidget)
local CameraWidget = require(WidgetsFolder.CameraWidget)
local RKMNCameraFacade = require(ReplicatedStorage.Gameplay.RKMNCamera.RKMNCameraFacade)
local CombatRecorder = require(DebugModuleFolder.CombatRecorder)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)

type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation
type RKMNCameraFacade = RKMNCameraFacade.RKMNCameraFacade
type DebugPanel = DebugPanel.DebugPanel
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade

const BOTTOM_LEFT = Vector2.new(0, 1)
const TOP_RIGHT = Vector2.new(1, 0)
const BOTTOM_RIGHT = Vector2.new(1, 1)

local DebugUI = {}
DebugUI.__index = DebugUI

type DebugUIData = {
	_canvas: LayerCollector,
	_panels: { DebugPanel },
}

export type DebugUI = typeof(setmetatable(
	{} :: DebugUIData,
	{} :: typeof(DebugUI)
))

local function buildControllerPanel(controller: RKMNControllerFacade): DebugPanel
	local panel = DebugPanel.new("ControllerPanel", BOTTOM_LEFT)
	panel:AddWidget(InputWidget.new(controller.PlayerInput))
	panel:AddWidget(PlayerMovementStateMachineWidget.new(controller.PlayerMovementStateMachine))
	panel:AddWidget(PhysicsWidget.new(controller.PhysicsResolver))
	panel:AddWidget(FlagsWidget.new(controller.PlayerMovementStateMachine.Context))

	return panel
end

local function buildCombatPanel(simulation: CombatSimulation, recorder: CombatRecorder): DebugPanel
	local panel = DebugPanel.new("CombatPanel", TOP_RIGHT)
	panel:AddWidget(CombatWidget.new(simulation, recorder))

	return panel
end

local function buildCameraPanel(camera: RKMNCameraFacade): DebugPanel
	local panel = DebugPanel.new("CameraPanel", BOTTOM_RIGHT)
	panel:AddWidget(CameraWidget.new(camera))

	return panel
end

function DebugUI.new(
	layerCollector: LayerCollector,
	kinematicController: RKMNControllerFacade,
	combatSimulation: CombatSimulation,
	combatRecorder: CombatRecorder,
	camera: RKMNCameraFacade
): DebugUI
	assert(kinematicController)

	local data: DebugUIData = {
		_canvas = layerCollector,
		_panels = {
			buildControllerPanel(kinematicController),
			buildCombatPanel(combatSimulation, combatRecorder),
			buildCameraPanel(camera),
		},
	}

	local self = setmetatable(data, DebugUI)
	self:_mountPanels()
	return self
end

function DebugUI._mountPanels(self: DebugUI): ()
	for _, panel in self._panels do
		panel:MountTo(self._canvas)
	end
end

function DebugUI.Enable(self: DebugUI): ()
	if self._canvas then
		self._canvas.Enabled = true
	end
end

function DebugUI.Disable(self: DebugUI): ()
	if self._canvas then
		self._canvas.Enabled = false
	end
end

function DebugUI.Render(self: DebugUI): ()
	for _, panel in self._panels do
		panel:Render()
	end
end

function DebugUI.Destroy(self: DebugUI): ()
	for _, panel in self._panels do
		panel:Destroy()
	end
	table.clear(self._panels)
end

table.freeze(DebugUI)

return DebugUI
