--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DebugFolder = script.Parent
local DebugFacade = require(DebugFolder.DebugFacade)
local DebugInputHandler = require(DebugFolder.DebugInputHandler)
local DebugUI = require(DebugFolder.DebugUI)
local CombatRecorder = require(DebugFolder.CombatRecorder)
local VisualizersBuilder = require(DebugFolder.Visualizer.VisualizersBuilder)
local DiagnosticCollisionQuery = require(DebugFolder.DiagnosticCollisionQuery)
local StepRequester = require(DebugFolder.StepRequester)
local RKMNControllerFacade = require(ReplicatedStorage.Gameplay.RKMNController.RKMNControllerFacade)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

type DebugFacade = DebugFacade.DebugFacade
type DiagnosticCollisionQuery = DiagnosticCollisionQuery.DiagnosticCollisionQuery
type StepRequester = StepRequester.StepRequester
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade
type CombatSimulation = CombatSimulation.CombatSimulation
type PauseRequester = PauseRequester.PauseRequester

const RENDER_BIND_NAME = "DebugKinematicLoop"

local DebugBuilder = {}

function DebugBuilder.Build(
	world: WorldRoot,
	layerCollector: LayerCollector,
	kinematicController: RKMNControllerFacade,
	combatSimulation: CombatSimulation,
	pauseRequester: PauseRequester,
	stepRequester: StepRequester
): DebugFacade
	local combatRecorder = CombatRecorder.new(combatSimulation)
	local collisionQuery = (kinematicController.CollisionQuery :: any) :: DiagnosticCollisionQuery

	local debugFacade: DebugFacade
	local renderLoop = RunServiceAdapter.new(RENDER_BIND_NAME, RenderPriorities.Debug, function(deltaTime: number)
		debugFacade:Update(deltaTime)
	end)

	local visualizers = VisualizersBuilder.Build(world, combatSimulation, combatRecorder, collisionQuery)
	local debugUI = DebugUI.new(layerCollector, kinematicController, combatSimulation, combatRecorder)
	debugFacade = DebugFacade.new({
		InputHandler = DebugInputHandler.new(),
		CombatRecorder = combatRecorder,
		UserInterface = debugUI,
		Visualizers = visualizers,
		PauseRequester = pauseRequester,
		StepRequester = stepRequester,
		RenderLoop = renderLoop,
	})

	return debugFacade
end

return DebugBuilder
