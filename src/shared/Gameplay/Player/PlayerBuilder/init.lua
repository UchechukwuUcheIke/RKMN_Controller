--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local GameplayFolder = ReplicatedStorage.Gameplay
local Bounds = require(GameplayFolder.Combat.Data.Bounds)
local CombatSimulation = require(GameplayFolder.Combat.CombatSimulation)
local Health = require(GameplayFolder.Combat.Health)
local PlayerCombatSetup = require(GameplayFolder.Combat.PlayerCombatSetup)
local DialogueBuilder = require(GameplayFolder.Dialogue.DialogueBuilder)
local DialogueSession = require(GameplayFolder.Dialogue.DialogueSession)
local DialogueVoiceCache = require(GameplayFolder.Dialogue.DialogueVoiceCache)
local KinematicSimulation = require(GameplayFolder.KinematicSimulation)
local PauseRequester = require(GameplayFolder.Pause.PauseRequester)
local PlayerCharacter = require(GameplayFolder.Player.PlayerCharacter)
local PlayerHurtbox = require(GameplayFolder.Player.PlayerHurtbox)
local InvincibilityBlink = require(GameplayFolder.Player.InvincibilityBlink)
local HealthBar = require(GameplayFolder.Player.HealthBar)
local RKMNCameraFacade = require(GameplayFolder.RKMNCamera.RKMNCameraFacade)
local RKMNControllerFacade = require(GameplayFolder.RKMNController.RKMNControllerFacade)
local RKMNControllerSetup = require(GameplayFolder.RKMNControllerSetup)
local RespawnSetup = require(GameplayFolder.Respawn.RespawnSetup)
local RespawnSequence = require(GameplayFolder.Respawn.RespawnSequence)
local CheckpointRegistry = require(GameplayFolder.Respawn.CheckpointRegistry)
local CheckpointTracker = require(GameplayFolder.Respawn.CheckpointTracker)
local DeathPenalty = require(GameplayFolder.Respawn.DeathPenalty)
local DeathCutscene = require(GameplayFolder.Respawn.DeathCutscene)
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
type DeathCutscene = DeathCutscene.DeathCutscene
type DialogueSession = DialogueSession.DialogueSession
type DialogueVoiceCache = DialogueVoiceCache.DialogueVoiceCache
type KinematicSimulation = KinematicSimulation.KinematicSimulation
type PauseRequester = PauseRequester.PauseRequester
type PlayerCharacter = PlayerCharacter.PlayerCharacter
type PlayerHurtbox = PlayerHurtbox.PlayerHurtbox
type InvincibilityBlink = InvincibilityBlink.InvincibilityBlink
type Health = Health.Health
type HealthBar = HealthBar.HealthBar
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

const PLAYER_MAX_HEALTH = 16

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

local function buildDeathCutscene(dependencies: PlayerBuilderDependencies, character: Model): DeathCutscene
	return DeathCutscene.new({
		Effect = DeathEffect.new(
			character,
			workspace,
			ReplicatedStorage.Assets.Effects.DeathBurst,
			dependencies.SimulationLoop
		),
		Fade = ScreenFade.new(Players.LocalPlayer.PlayerGui),
	})
end

local function buildHurtbox(
	dependencies: PlayerBuilderDependencies,
	character: Model,
	health: Health
): PlayerHurtbox
	return PlayerHurtbox.new(
		character,
		Players.LocalPlayer.UserId,
		health,
		dependencies.CombatSimulation.HurtboxRegistry
	)
end

local function buildHealthBar(health: Health): HealthBar
	local healthBar = HealthBar.new(Players.LocalPlayer.PlayerGui, health.Max)
	healthBar:ShowHealth(health.Current)
	health.Changed:Connect(function(current: number)
		healthBar:ShowHealth(current)
	end)

	return healthBar
end

local function buildBlink(character: Model, hurtbox: PlayerHurtbox): InvincibilityBlink
	return InvincibilityBlink.new(character, function()
		return hurtbox:IsInvincible()
	end)
end

local function buildRespawn(
	dependencies: PlayerBuilderDependencies,
	character: Model,
	controller: RKMNControllerFacade,
	dialogue: DialogueSession,
	checkpoints: TripwireCrossingDetector,
	deathCutscene: DeathCutscene,
	hurtbox: PlayerHurtbox
): RespawnSequence
	local respawn = RespawnSetup.Setup(character, {
		GetKillZoneBounds = dependencies.GetKillZoneBounds,
		CheckpointTracker = dependencies.CheckpointTracker,
		IsHealthDepleted = function()
			return hurtbox:IsHealthDepleted()
		end,
		IsDeathCutsceneFinished = function()
			return deathCutscene:IsFinished()
		end,
		Spawner = {
			Controller = controller,
			KinematicSimulation = dependencies.KinematicSimulation,
		},
	})

	respawn.PlayerDied:Connect(function()
		hurtbox:Disable()
		dependencies.DeathPenalty:TakeLifeForDeath()
	end)

	respawn.PlayerRespawned:Connect(function()
		hurtbox:Revive()
		dependencies.Camera:SnapToPlayer()
		dialogue:ResetTripwires()
		checkpoints:Reset()
	end)

	return respawn
end

local function presentDeaths(respawn: RespawnSequence, deathCutscene: DeathCutscene): ()
	respawn.PlayerDied:Connect(function()
		deathCutscene:Play()
	end)

	respawn.PlayerRespawned:Connect(function()
		deathCutscene:End()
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
	local deathCutscene = buildDeathCutscene(dependencies, character)
	local health = Health.new(PLAYER_MAX_HEALTH)
	local hurtbox = buildHurtbox(dependencies, character, health)
	hurtbox.Hurt:Connect(function()
		controller:Stun()
	end)
	local respawn =
		buildRespawn(dependencies, character, controller, dialogue, checkpoints, deathCutscene, hurtbox)
	presentDeaths(respawn, deathCutscene)
	controller.SFXEmitter:Bind(respawn.PlayerDied, SFXIDs.Death)

	return PlayerCharacter.new({
		Dialogue = dialogue,
		Combat = combat,
		Checkpoints = checkpoints,
		Hurtbox = hurtbox,
		Respawn = respawn,
		Blink = buildBlink(character, hurtbox),
		HealthBar = buildHealthBar(health),
		DeathCutscene = deathCutscene,
	})
end

return PlayerBuilder
