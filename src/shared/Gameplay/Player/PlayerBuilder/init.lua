--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameplayFolder = ReplicatedStorage.Gameplay
local Bounds = require(GameplayFolder.Combat.Data.Bounds)
local CombatSimulation = require(GameplayFolder.Combat.CombatSimulation)
local PlayerCombatSetup = require(GameplayFolder.Combat.PlayerCombatSetup)
local DialogueBuilder = require(GameplayFolder.Dialogue.DialogueBuilder)
local DialogueSession = require(GameplayFolder.Dialogue.DialogueSession)
local DialogueVoiceCache = require(GameplayFolder.Dialogue.DialogueVoiceCache)
local KinematicSimulation = require(GameplayFolder.KinematicSimulation)
local PauseRequester = require(GameplayFolder.Pause.PauseRequester)
local PlayerCharacter = require(GameplayFolder.Player.PlayerCharacter)
local RKMNCameraFacade = require(GameplayFolder.RKMNCamera.RKMNCameraFacade)
local RKMNControllerFacade = require(GameplayFolder.RKMNController.RKMNControllerFacade)
local RKMNControllerSetup = require(GameplayFolder.RKMNControllerSetup)
local RespawnSetup = require(GameplayFolder.Respawn.RespawnSetup)
local RespawnSequence = require(GameplayFolder.Respawn.RespawnSequence)
local CheckpointRegistry = require(GameplayFolder.Respawn.CheckpointRegistry)
local CheckpointTracker = require(GameplayFolder.Respawn.CheckpointTracker)
local DeathPenalty = require(GameplayFolder.Respawn.DeathPenalty)
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local SimulationLoop = require(GameplayFolder.SimulationLoop)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)

type Bounds = Bounds.Bounds
type CheckpointTracker = CheckpointTracker.CheckpointTracker
type CombatSimulation = CombatSimulation.CombatSimulation
type DeathPenalty = DeathPenalty.DeathPenalty
type DialogueSession = DialogueSession.DialogueSession
type DialogueVoiceCache = DialogueVoiceCache.DialogueVoiceCache
type KinematicSimulation = KinematicSimulation.KinematicSimulation
type PauseRequester = PauseRequester.PauseRequester
type PlayerCharacter = PlayerCharacter.PlayerCharacter
type RKMNCameraFacade = RKMNCameraFacade.RKMNCameraFacade
type RKMNControllerFacade = RKMNControllerFacade.RKMNControllerFacade
type RespawnSequence = RespawnSequence.RespawnSequence
type SimulationLoop = SimulationLoop.SimulationLoop
type StepRequester = StepRequester.StepRequester
type TripwireCrossingDetector = TripwireCrossingDetector.TripwireCrossingDetector

export type PlayerBuilderDependencies = {
	SimulationLoop: SimulationLoop,
	KinematicSimulation: KinematicSimulation,
	CombatSimulation: CombatSimulation,
	PauseRequester: PauseRequester,
	StepRequester: StepRequester,
	Camera: RKMNCameraFacade,
	VoiceCache: DialogueVoiceCache,
	Preferences: RKMNControllerSetup.Preferences,
	CheckpointTracker: CheckpointTracker,
	DeathPenalty: DeathPenalty,
	-- NOTE: keeping this temporarily. Would prefer some unified KillZone hitbox system
	GetKillZoneBounds: () -> { Bounds },
}

local PlayerBuilder = {}

local function buildDialogue(dependencies: PlayerBuilderDependencies, character: Model): DialogueSession
	return DialogueBuilder.Build(
		dependencies.SimulationLoop,
		dependencies.VoiceCache,
		dependencies.Preferences.SubtitlePreferences,
		character
	)
end

local function buildController(
	dependencies: PlayerBuilderDependencies,
	character: Model,
	dialogue: DialogueSession
): RKMNControllerFacade
	return RKMNControllerSetup.Setup(
		character,
		dependencies.KinematicSimulation,
		dependencies.CombatSimulation,
		dependencies.PauseRequester,
		dependencies.StepRequester,
		dialogue,
		dependencies.Preferences
	)
end

local function buildCheckpointDetector(tracker: CheckpointTracker, character: Model): TripwireCrossingDetector
	return TripwireCrossingDetector.new(
		CheckpointRegistry,
		TripwireCrossingDetector.makeCharacterXCoordinateGetter(character),
		function(checkpoint)
			tracker:UpdateFurthestCheckpoint(checkpoint)
		end
	)
end

local function buildRespawn(
	dependencies: PlayerBuilderDependencies,
	character: Model,
	controller: RKMNControllerFacade,
	dialogue: DialogueSession,
	checkpoints: TripwireCrossingDetector
): RespawnSequence
	local respawn = RespawnSetup.Setup(character, dependencies.GetKillZoneBounds, dependencies.CheckpointTracker, {
		Controller = controller,
		KinematicSimulation = dependencies.KinematicSimulation,
	})

	respawn.PlayerDied:Connect(function()
		dependencies.DeathPenalty:TakeLifeForDeath()
	end)

	respawn.PlayerRespawned:Connect(function()
		dependencies.Camera:SnapToPlayer()
		dialogue:ResetTripwires()
		checkpoints:Reset()
	end)

	return respawn
end

function PlayerBuilder.Build(dependencies: PlayerBuilderDependencies, character: Model): PlayerCharacter
	local dialogue = buildDialogue(dependencies, character)
	local controller = buildController(dependencies, character, dialogue)
	local combat = PlayerCombatSetup.Setup(
		dependencies.CombatSimulation,
		controller,
		character,
		dependencies.PauseRequester
	)
	dependencies.Camera:SetPlayerTarget(character)
	local checkpoints = buildCheckpointDetector(dependencies.CheckpointTracker, character)

	return PlayerCharacter.new({
		Dialogue = dialogue,
		Combat = combat,
		Checkpoints = checkpoints,
		Respawn = buildRespawn(dependencies, character, controller, dialogue, checkpoints),
	})
end

return PlayerBuilder
