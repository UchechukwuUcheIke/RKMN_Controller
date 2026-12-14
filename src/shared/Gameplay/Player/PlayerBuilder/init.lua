--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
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
local DeathEffect = require(GameplayFolder.Respawn.DeathEffect)
local ScreenFade = require(GameplayFolder.Respawn.ScreenFade)
local SFXIDs = require(GameplayFolder.SFXEmitter.SFXIDs)
local TripwireCrossingDetector = require(ReplicatedStorage.Core.TripwireCrossingDetector)
local SimulationLoop = require(GameplayFolder.SimulationLoop)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)

type Bounds = Bounds.Bounds
type CheckpointTracker = CheckpointTracker.CheckpointTracker
type CombatSimulation = CombatSimulation.CombatSimulation
type DeathPenalty = DeathPenalty.DeathPenalty
type DeathEffect = DeathEffect.DeathEffect
type ScreenFade = ScreenFade.ScreenFade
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

const FADE_OUT_SECONDS = 0.45
const FADE_IN_SECONDS = 0.3
-- The screen is fully black this long before the player moves.
const BLACK_MARGIN_SECONDS = 0.05
const FADE_OUT_DELAY_SECONDS = RespawnSequence.DelaySeconds - FADE_OUT_SECONDS - BLACK_MARGIN_SECONDS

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

local function presentDeaths(respawn: RespawnSequence, deathEffect: DeathEffect, screenFade: ScreenFade): ()
	respawn.PlayerDied:Connect(function()
		deathEffect:BurstAndHideCharacter()
		screenFade:FadeToBlackAfter(FADE_OUT_DELAY_SECONDS, FADE_OUT_SECONDS)
	end)

	respawn.PlayerRespawned:Connect(function()
		deathEffect:RestoreCharacter()
		screenFade:FadeBackIn(FADE_IN_SECONDS)
	end)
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
	local respawn = buildRespawn(dependencies, character, controller, dialogue, checkpoints)
	local deathEffect = DeathEffect.new(
		character,
		workspace,
		ReplicatedStorage.Assets.Effects.DeathBurst,
		dependencies.SimulationLoop
	)
	local screenFade = ScreenFade.new(Players.LocalPlayer.PlayerGui)
	presentDeaths(respawn, deathEffect, screenFade)
	controller.SFXEmitter:Bind(respawn.PlayerDied, SFXIDs.Death)

	return PlayerCharacter.new({
		Dialogue = dialogue,
		Combat = combat,
		Checkpoints = checkpoints,
		Respawn = respawn,
		DeathEffect = deathEffect,
		ScreenFade = screenFade,
	})
end

return PlayerBuilder
