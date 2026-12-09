local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerSetup = require(ReplicatedStorage.Gameplay.RKMNControllerSetup)
local RKMNCameraSetup = require(ReplicatedStorage.Gameplay.RKMNCameraSetup)
local CombatSimulationSetup = require(ReplicatedStorage.Gameplay.Combat.CombatSimulationSetup)
local PlayerCombatSetup = require(ReplicatedStorage.Gameplay.Combat.PlayerCombatSetup)
local EnemyHurtboxTrackerSetup = require(ReplicatedStorage.Gameplay.Combat.EnemyHurtboxTrackerSetup)
local ShotFiredPacket = require(ReplicatedStorage.Gameplay.Combat.Network.ShotFiredPacket)
local ShotHitPacket = require(ReplicatedStorage.Gameplay.Combat.Network.ShotHitPacket)
local ShotReporter = require(ReplicatedStorage.Gameplay.Combat.ShotReporter)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local SetPausedPacket = require(ReplicatedStorage.Gameplay.Pause.Network.SetPausedPacket)
local KinematicSimulation = require(ReplicatedStorage.Gameplay.KinematicSimulation)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local StepPacket = require(ReplicatedStorage.Debug.Network.StepPacket)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)
local DialogueBuilder = require(ReplicatedStorage.Gameplay.Dialogue.DialogueBuilder)
local SubtitlePreferences = require(ReplicatedStorage.Gameplay.Dialogue.SubtitlePreferences)

local simulationLoop = SimulationLoop.new()
local kinematicSimulation = KinematicSimulation.new()
local pauseRequester = PauseRequester.new(simulationLoop, SetPausedPacket)
local stepRequester = StepRequester.new(simulationLoop, StepPacket)
RunServiceAdapter.new("SimulationFrame", RenderPriorities.Kinematic, function(dt: number)
    simulationLoop:Update(dt)
end):Start()

local rkmnCamera = RKMNCameraSetup.Setup(workspace.CurrentCamera)
local combatSimulation, stepCombat = CombatSimulationSetup.Setup()
local stepEnemyHurtboxes = EnemyHurtboxTrackerSetup.Setup(combatSimulation.HurtboxRegistry)

simulationLoop:AddStep(stepEnemyHurtboxes)
simulationLoop:AddStep(function(dt: number)
    kinematicSimulation:Step(dt)
end)
simulationLoop:AddStep(stepCombat)
ShotReporter.new(combatSimulation.Projectiles, LocalPlayer.UserId, ShotFiredPacket, ShotHitPacket)

local voiceCache = DialogueBuilder.BuildVoiceCache()
local subtitlePreferences = SubtitlePreferences.new()
local dialogue
simulationLoop:AddStep(function(dt: number)
    if dialogue then
        dialogue:Step(dt)
    end
end)

local playerCombat

local function onCharacterAdded(character: Model)
    wait(1)
    if dialogue then
        dialogue:Destroy()
    end
    dialogue = DialogueBuilder.Build(simulationLoop, voiceCache, subtitlePreferences, character)
    local controller = RKMNControllerSetup.Setup(character, kinematicSimulation, combatSimulation, pauseRequester, stepRequester, dialogue)
    if playerCombat then
        playerCombat:Destroy()
    end
    playerCombat = PlayerCombatSetup.Setup(combatSimulation, controller, character, pauseRequester)
    rkmnCamera:SetPlayerTarget(character)
end

-- TEMPORARY: press T in Studio to play the test dialogue. Remove once tripwires trigger dialogue.
if game:GetService("RunService"):IsStudio() then
    game:GetService("UserInputService").InputBegan:Connect(function(input: InputObject, isProcessed: boolean)
        if input.KeyCode == Enum.KeyCode.T and not isProcessed and dialogue then
            dialogue:Play("Test")
            print("[Dialogue] T pressed (Test only plays once per life)")
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
