--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local RKMNControllerFacade = require(RKMNControllerFolder.RKMNControllerFacade)

local DebugModuleFolder = script.Parent
local WidgetsFolder = DebugModuleFolder.Widgets
local PhysicsWidget = require(WidgetsFolder.PhysicsWidget)
local InputWidget = require(WidgetsFolder.InputWidget)
local PlayerMovementStateMachineWidget = require(WidgetsFolder.PlayerMovementStateMachineWidget)
local FlagsWidget = require(WidgetsFolder.FlagsWidget)
local CombatWidget = require(WidgetsFolder.CombatWidget)
local CombatRecorder = require(DebugModuleFolder.CombatRecorder)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)

local DebugUI = {}
DebugUI.__index = DebugUI

type PhysicsWidget = PhysicsWidget.PhysicsWidget
type InputWidget = InputWidget.InputWidget
type FlagsWidget = FlagsWidget.FlagsWidget
type CombatWidget = CombatWidget.CombatWidget
type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation
type PlayerMovementStateMachineWidget = PlayerMovementStateMachineWidget.PlayerMovementStateMachineWidget
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade

type DebugUIData = {
	_kinematicController: RKMNControllerFacade,
	_combatSimulation: CombatSimulation,
	_combatRecorder: CombatRecorder,
	_canvas: LayerCollector,
	_frame: Frame,
	physicsWidget: PhysicsWidget,
	inputWidget: InputWidget,
	playerMovementStateMachineWidget: PlayerMovementStateMachineWidget,
	flagsWidget: FlagsWidget,
	combatWidget: CombatWidget,
}

type DebugUIPrototype = typeof(DebugUI)

export type DebugUI = typeof(setmetatable(
	{} :: DebugUIData,
	{} :: DebugUIPrototype
))

function DebugUI.new(
	layerCollector: LayerCollector,
	kinematicController: RKMNControllerFacade,
	combatSimulation: CombatSimulation,
	combatRecorder: CombatRecorder
): DebugUI
	assert(kinematicController)

	local data = {
        _kinematicController = kinematicController,
        _combatSimulation = combatSimulation,
        _combatRecorder = combatRecorder,
        _canvas = layerCollector,
    } :: DebugUIData

	local self = setmetatable(data, DebugUI)
	self:_createFrame()
	self:_createAndMountSubwidgets()
	return self
end

function DebugUI._createFrame(self: DebugUI): ()
	local frame = Instance.new("Frame")
	frame.Name = "DebugUIFrame"
	frame.Size = UDim2.fromOffset(300, 500)
	frame.Position = UDim2.fromOffset(10, 10)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0.5
	frame.Parent = self._canvas
	self._frame = frame
	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = self._frame
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
	listLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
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
	self.physicsWidget:Render()
	self.flagsWidget:Render({})
	self.inputWidget:Render()
	self.playerMovementStateMachineWidget:Render()
	self.combatWidget:Render()
end

function DebugUI.Destroy(self: DebugUI)
	self.physicsWidget:Destroy()
	self.flagsWidget:Destroy()
	self.inputWidget:Destroy()
	self.playerMovementStateMachineWidget:Destroy()
	self.combatWidget:Destroy()

	if self._frame then
		self._frame:Destroy()
	end
end

function DebugUI._createAndMountPhysicsWidget(self: DebugUI): ()
	local physicsWidget: PhysicsWidget = PhysicsWidget.new(self._kinematicController.PhysicsResolver)
	self.physicsWidget = physicsWidget
	self.physicsWidget:MountTo(self._frame)
end

function DebugUI._createAndMountFlagWidget(self: DebugUI): ()
	local flagsWidget: FlagsWidget = FlagsWidget.new()
	self.flagsWidget = flagsWidget
	self.flagsWidget:MountTo(self._frame)
end

function DebugUI._createAndMountPlayerMovementStateMachineWidget(self: DebugUI): ()
	local playerMovementStateMachineWidget: PlayerMovementStateMachineWidget = PlayerMovementStateMachineWidget.new(self._kinematicController.PlayerMovementStateMachine)
	self.playerMovementStateMachineWidget = playerMovementStateMachineWidget
	self.playerMovementStateMachineWidget:MountTo(self._frame)
end

function DebugUI._createAndMountInputWidget(self: DebugUI): ()
	local inputWidget: InputWidget = InputWidget.new(self._kinematicController.PlayerInput)
	self.inputWidget = inputWidget
	self.inputWidget:MountTo(self._frame)
end

function DebugUI._createAndMountCombatWidget(self: DebugUI): ()
	local combatWidget: CombatWidget = CombatWidget.new(self._combatSimulation, self._combatRecorder)
	self.combatWidget = combatWidget
	self.combatWidget:MountTo(self._frame)
end

function DebugUI._createAndMountSubwidgets(self: DebugUI): ()
	self:_createAndMountFlagWidget()
	self:_createAndMountPhysicsWidget()
	self:_createAndMountPlayerMovementStateMachineWidget()
	self:_createAndMountInputWidget()
	self:_createAndMountCombatWidget()
end

table.freeze(DebugUI)

return DebugUI
