local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNCameraBuilder = require(ReplicatedStorage.Gameplay.RKMNCameraBuilder)
local CombatSimulationBuilder = require(ReplicatedStorage.Gameplay.Combat.CombatSimulationBuilder)
local EnemyTrackingBuilder = require(ReplicatedStorage.Gameplay.Combat.EnemyTrackingBuilder)
local StandardEnemyDefinitions = require(ReplicatedStorage.Gameplay.Combat.Enemy.StandardEnemyDefinitions)
local ShotFiredPacket = require(ReplicatedStorage.Gameplay.Combat.Network.ShotFiredPacket)
local ShotHitPacket = require(ReplicatedStorage.Gameplay.Combat.Network.ShotHitPacket)
local ShotReporter = require(ReplicatedStorage.Gameplay.Combat.ShotReporter)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local SetPausedPacket = require(ReplicatedStorage.Gameplay.Pause.Network.SetPausedPacket)
local KinematicSimulation = require(ReplicatedStorage.Gameplay.KinematicSimulation)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local StepPacket = require(ReplicatedStorage.Debug.Network.StepPacket)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)
local DebugInput = require(ReplicatedStorage.Debug.DebugInput)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)
local DialogueBuilder = require(ReplicatedStorage.Gameplay.Dialogue.DialogueBuilder)
local SubtitlePreferences = require(ReplicatedStorage.Gameplay.Dialogue.SubtitlePreferences)
local VolumePreferences = require(ReplicatedStorage.Gameplay.Settings.VolumePreferences)
local KillZoneBuilder = require(ReplicatedStorage.Gameplay.Respawn.KillZoneBuilder)
local PlayerBuilder = require(ReplicatedStorage.Gameplay.Player.PlayerBuilder)
local SpawnRequestPacket = require(ReplicatedStorage.Gameplay.Player.Network.SpawnRequestPacket)
local PlayerPositionPacket = require(ReplicatedStorage.Gameplay.Player.Network.PlayerPositionPacket)
local PlayerPositionReporter = require(ReplicatedStorage.Gameplay.Player.PlayerPositionReporter)
local StartScreen =require(ReplicatedStorage.Gameplay.Menu.StartScreen)
local CheckpointRegistry = require(ReplicatedStorage.Gameplay.Respawn.CheckpointRegistry)
local CheckpointTracker = require(ReplicatedStorage.Gameplay.Respawn.CheckpointTracker)
local DeathPenalty = require(ReplicatedStorage.Gameplay.Respawn.DeathPenalty)
local LifeCounter = require(ReplicatedStorage.Gameplay.Respawn.LifeCounter)
local RobloxResetDisabler = require(ReplicatedStorage.Gameplay.Respawn.RobloxResetDisabler)

RobloxResetDisabler.Disable()

-- Shown first, so it covers the empty world while there is no character.
local startScreen = StartScreen.new(LocalPlayer:WaitForChild("PlayerGui"))
startScreen.StartRequested:Connect(function()
    SpawnRequestPacket:Fire()
end)

local simulationLoop = SimulationLoop.new()
local kinematicSimulation = KinematicSimulation.new()
local debugInput = DebugInput.new()
local pauseRequester = PauseRequester.new(simulationLoop, SetPausedPacket, debugInput.OnPauseToggled)
-- Listens for as long as the session runs, so nothing needs to hold on to it.
StepRequester.new(simulationLoop, StepPacket, debugInput)
debugInput:Enable()
RunServiceAdapter.new("SimulationFrame", RenderPriorities.Kinematic, function(dt: number)
    simulationLoop:Update(dt)
end):Start()

local rkmnCamera = RKMNCameraBuilder.Build(workspace.CurrentCamera)
local combatSimulation, stepCombat = CombatSimulationBuilder.Build()
local stepEnemyBoxes = EnemyTrackingBuilder.Build(combatSimulation.HurtboxRegistry, combatSimulation.HitboxRegistry, StandardEnemyDefinitions)

simulationLoop:AddStep(stepEnemyBoxes)
simulationLoop:AddStep(function(dt: number)
    kinematicSimulation:Step(dt)
end)
simulationLoop:AddStep(stepCombat)
ShotReporter.new(combatSimulation.Projectiles, LocalPlayer.UserId, ShotFiredPacket, ShotHitPacket)

local volumePreferences = VolumePreferences.new()
local voiceCache = DialogueBuilder.BuildVoiceCache(volumePreferences)

const STARTING_LIVES = 3
-- Made once, so progress is kept even if the character is replaced.
local checkpointTracker = CheckpointTracker.new(CheckpointRegistry)
local deathPenalty = DeathPenalty.new(LifeCounter.new(STARTING_LIVES), checkpointTracker)

local playerBuilderDependencies: PlayerBuilder.PlayerBuilderDependencies = {
    SimulationLoop = simulationLoop,
    KinematicSimulation = kinematicSimulation,
    CombatSimulation = combatSimulation,
    PauseRequester = pauseRequester,
    DebugInput = debugInput,
    Camera = rkmnCamera,
    VoiceCache = voiceCache,
    Preferences = {
        SubtitlePreferences = SubtitlePreferences.new(),
        VolumePreferences = volumePreferences,
    },
    GetKillZoneBounds = KillZoneBuilder.Build(),
    CheckpointTracker = checkpointTracker,
    DeathPenalty = deathPenalty,
}

local playerCharacter
simulationLoop:AddStep(function(dt: number)
    if playerCharacter then
        playerCharacter:Step(dt)
    end
end)

const POSITION_REPORT_INTERVAL = 0.1
local positionReporter = PlayerPositionReporter.new(PlayerPositionPacket, function(): CFrame?
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    return if rootPart and rootPart:IsA("BasePart") then rootPart.CFrame else nil
end, POSITION_REPORT_INTERVAL)
simulationLoop:AddStep(function(dt: number)
    positionReporter:Update(dt)
end)

local function destroyPlayerCharacter()
    if playerCharacter then
        playerCharacter:Destroy()
        playerCharacter = nil
    end
end

local function onCharacterAdded(character: Model)
    wait(1)
    destroyPlayerCharacter()
    playerCharacter = PlayerBuilder.Build(playerBuilderDependencies, character)
    startScreen:Hide()
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
