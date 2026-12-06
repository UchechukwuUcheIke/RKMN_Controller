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

local rkmnCamera = RKMNCameraSetup.Setup(workspace.CurrentCamera)
local combatSimulation = CombatSimulationSetup.Setup()
EnemyHurtboxTrackerSetup.Setup(combatSimulation.HurtboxRegistry)
ShotReporter.new(combatSimulation.Projectiles, LocalPlayer.UserId, ShotFiredPacket, ShotHitPacket)

local playerCombat

local function onCharacterAdded(character: Model)
    wait(1)
    local controller = RKMNControllerSetup.Setup(character)
    if playerCombat then
        playerCombat:Destroy()
    end
    playerCombat = PlayerCombatSetup.Setup(combatSimulation, controller, character)
    rkmnCamera:SetPlayerTarget(character)
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
