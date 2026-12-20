--!strict

local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local RKMNControllerFacade = require(RKMNControllerFolder.RKMNControllerFacade)

local DebuggerFolder = script.Parent
local DebugInputHandler = require(DebuggerFolder.DebugInputHandler)
local DebugUI = require(DebuggerFolder.DebugUI)
local DebugWorldVisualizer = require(DebuggerFolder.DebugWorldVisualizer)
local CombatEventVisualizer = require(DebuggerFolder.CombatEventVisualizer)
local CombatRecorder = require(DebuggerFolder.CombatRecorder)
local HitboxVisualizer = require(DebuggerFolder.HitboxVisualizer)
local HurtboxVisualizer = require(DebuggerFolder.HurtboxVisualizer)
local TripwireVisualizer = require(DebuggerFolder.TripwireVisualizer)
local CheckpointVisualizer = require(DebuggerFolder.CheckpointVisualizer)
local EnemySpawnZoneVisualizer = require(DebuggerFolder.EnemySpawnZoneVisualizer)
local CameraZoneVisualizer = require(DebuggerFolder.CameraZoneVisualizer)
local CameraZoneRegistry = require(ReplicatedStorage.Gameplay.RKMNCamera.CameraZoneRegistry)
local DialogueTripwireRegistry = require(ReplicatedStorage.Gameplay.Dialogue.DialogueTripwireRegistry)
local CheckpointRegistry = require(ReplicatedStorage.Gameplay.Respawn.CheckpointRegistry)
local EnemySpawnZoneRegistry = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneRegistry)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local DiagnosticCollisionQuery = require(DebuggerFolder.DiagnosticCollisionQuery)
local StepRequester = require(DebuggerFolder.StepRequester)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)

type StepRequester = StepRequester.StepRequester
type PauseRequester = PauseRequester.PauseRequester
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade
type DebugInputHandler = DebugInputHandler.InputHandler
type DiagnosticCollisionQuery = DiagnosticCollisionQuery.DiagnosticCollisionQuery
type DebugUI = DebugUI.DebugUI
type DebugWorldVisualizer = DebugWorldVisualizer.DebugWorldVisualizer
type CombatEventVisualizer = CombatEventVisualizer.CombatEventVisualizer
type CombatRecorder = CombatRecorder.CombatRecorder
type HitboxVisualizer = HitboxVisualizer.HitboxVisualizer
type HurtboxVisualizer = HurtboxVisualizer.HurtboxVisualizer
type TripwireVisualizer = TripwireVisualizer.TripwireVisualizer
type CheckpointVisualizer = CheckpointVisualizer.CheckpointVisualizer
type EnemySpawnZoneVisualizer = EnemySpawnZoneVisualizer.EnemySpawnZoneVisualizer
type CameraZoneVisualizer = CameraZoneVisualizer.CameraZoneVisualizer
type CombatSimulation = CombatSimulation.CombatSimulation
type Connection = { Disconnect: (self: any) -> () }

local RENDER_BIND_NAME = "DebugKinematicLoop"

local DebugFacade = {}
DebugFacade.__index = DebugFacade
DebugFacade.ClassName = "DebugFacade"

type DebugFacadeData = {
	_isActive: boolean,
	_world: WorldRoot,
	_combatSimulation: CombatSimulation,
	_pauseRequester: PauseRequester,
	_stepRequester: StepRequester,
	_layerCollector: LayerCollector,
	_kinematicController: RKMNControllerFacade,
	_inputHandler: DebugInputHandler,
	_userInterface: DebugUI,
	_worldVisualizer: DebugWorldVisualizer,
	_hurtboxVisualizer: HurtboxVisualizer,
	_hitboxVisualizer: HitboxVisualizer,
	_tripwireVisualizer: TripwireVisualizer,
	_checkpointVisualizer: CheckpointVisualizer,
	_enemySpawnZoneVisualizer: EnemySpawnZoneVisualizer,
	_cameraZoneVisualizer: CameraZoneVisualizer,
	_combatRecorder: CombatRecorder,
	_combatEventVisualizer: CombatEventVisualizer,
	_connections: {Connection},
}

type DebugFacadePrototype = typeof({__index = DebugFacade})

export type DebugFacade = typeof(setmetatable(
	{} :: DebugFacadeData,
	{} :: DebugFacadePrototype
))

function DebugFacade.new(world: WorldRoot, layerCollector: LayerCollector, kinematicController: RKMNControllerFacade, combatSimulation: CombatSimulation, pauseRequester: PauseRequester, stepRequester: StepRequester): DebugFacade
	local self = setmetatable({}, DebugFacade)

	self._world = world
	self._combatSimulation = combatSimulation
	self._pauseRequester = pauseRequester
	self._stepRequester = stepRequester
	self._kinematicController = kinematicController
	self._layerCollector = layerCollector
	self._isActive = false
	self._connections = {}

	self:_instantiateSubModules()
	self:_bindInputSignals()
	self._inputHandler:Enable()

	return self
end

function DebugFacade._instantiateSubModules(self: DebugFacade): ()
	self._inputHandler = DebugInputHandler.new()
	self._combatRecorder = CombatRecorder.new(self._combatSimulation)
	self._userInterface = DebugUI.new(self._layerCollector, self._kinematicController, self._combatSimulation, self._combatRecorder)

	local collisionQuery: DiagnosticCollisionQuery = (self._kinematicController.CollisionQuery :: any) :: DiagnosticCollisionQuery
	self._worldVisualizer = DebugWorldVisualizer.new(self._world, collisionQuery)
	self._hurtboxVisualizer = HurtboxVisualizer.new(self._world, self._combatSimulation.HurtboxRegistry)
	self._hitboxVisualizer = HitboxVisualizer.new(self._world, self._combatSimulation.HitboxRegistry)
	self._combatEventVisualizer = CombatEventVisualizer.new(self._world, self._combatRecorder)
	self._tripwireVisualizer = TripwireVisualizer.new(self._world, DialogueTripwireRegistry)
	self._checkpointVisualizer = CheckpointVisualizer.new(self._world, CheckpointRegistry)
	self._enemySpawnZoneVisualizer = EnemySpawnZoneVisualizer.new(self._world, EnemySpawnZoneRegistry)
	self._cameraZoneVisualizer = CameraZoneVisualizer.new(self._world, CameraZoneRegistry)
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
	self._worldVisualizer:Enable()
end

function DebugFacade._bindRenderStep(self: DebugFacade): ()
	RunService:BindToRenderStep(RENDER_BIND_NAME, RenderPriorities.Debug, function(deltaTime: number)
		self:Update(deltaTime)
	end)
end

function DebugFacade.Enable(self: DebugFacade): ()
	if self._isActive then
		return
	end

	self._isActive = true
	self:_enableSubmodules()
	self:_bindRenderStep()
end

function DebugFacade._disableSubmodules(self: DebugFacade): ()
	self._userInterface:Disable()
	self._worldVisualizer:Disable()
	self._hurtboxVisualizer:Hide()
	self._hitboxVisualizer:Hide()
	self._combatEventVisualizer:Hide()
	self._tripwireVisualizer:Hide()
	self._checkpointVisualizer:Hide()
	self._enemySpawnZoneVisualizer:Hide()
	self._cameraZoneVisualizer:Hide()
end

function DebugFacade.Disable(self: DebugFacade): ()
	if not self._isActive then
		return
	end

	self._isActive = false
	RunService:UnbindFromRenderStep(RENDER_BIND_NAME)
	self:_disableSubmodules()
end

function DebugFacade.Update(self: DebugFacade, dt: number): ()
	self._userInterface:Render()
	self._worldVisualizer:Render()
	self._hurtboxVisualizer:Render()
	self._hitboxVisualizer:Render()
	self._combatEventVisualizer:Render()
	self._tripwireVisualizer:Render()
	self._checkpointVisualizer:Render()
	self._enemySpawnZoneVisualizer:Render()
	self._cameraZoneVisualizer:Render()
end

function DebugFacade.Destroy(self: DebugFacade)
	self:Disable()
	self:_unbindSignals()
	self._inputHandler:Destroy()
	self._userInterface:Destroy()
	self._worldVisualizer:Destroy()
	self._hurtboxVisualizer:Destroy()
	self._hitboxVisualizer:Destroy()
	self._combatEventVisualizer:Destroy()
	self._tripwireVisualizer:Destroy()
	self._checkpointVisualizer:Destroy()
	self._enemySpawnZoneVisualizer:Destroy()
	self._cameraZoneVisualizer:Destroy()
	self._combatRecorder:Destroy()
end

return DebugFacade
