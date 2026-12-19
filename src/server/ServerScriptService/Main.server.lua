--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local StandardEnemyDefinitions = require(CombatFolder.Enemy.StandardEnemyDefinitions)
local EntityFolder = script.Parent.Gameplay.Entity
local EnemyFactory = require(EntityFolder.EnemyFactory)
local EntityIdMint = require(EntityFolder.EntityIdMint)
local EntityRegistry = require(EntityFolder.EntityRegistry)
local PlacedEnemySetup = require(EntityFolder.PlacedEnemySetup)
local EnemyFolder = script.Parent.Gameplay.Enemy
local ClockStepper = require(EnemyFolder.ClockStepper)
local EnemyDespawnPolicy = require(EnemyFolder.EnemyDespawnPolicy)
local EnemyDespawner = require(EnemyFolder.EnemyDespawner)
local EnemySimulation = require(EnemyFolder.EnemySimulation)
local PausableClock = require(script.Parent.Core.PausableClock)
local PauseRequestRelay = require(script.Parent.Gameplay.Pause.PauseRequestRelay)
local StepRequestRelay = require(script.Parent.Debug.StepRequestRelay)
local SetPausedPacket = require(ReplicatedStorage.Gameplay.Pause.Network.SetPausedPacket)
local StepPacket = require(ReplicatedStorage.Debug.Network.StepPacket)
local SpawnRequestPacket = require(ReplicatedStorage.Gameplay.Player.Network.SpawnRequestPacket)
local ShotReportRelay = require(script.Parent.Gameplay.Combat.ShotReportRelay)
local CharacterLoader = require(script.Parent.Gameplay.Player.CharacterLoader)
local PlayerPositionPacket = require(ReplicatedStorage.Gameplay.Player.Network.PlayerPositionPacket)
local PlayerPositionRelay = require(script.Parent.Gameplay.Player.PlayerPositionRelay)
local PlayerPositionStore = require(script.Parent.Gameplay.Player.PlayerPositionStore)

-- Entity ids count down from here so they never match a player's, which are positive in a live game
-- and small negatives in a Studio test server.
local FIRST_ENTITY_ID = -1000

-- A hitch longer than this is stepped as this long, so no enemy is thrown through a floor.
local LONGEST_ENEMY_STEP = 0.1

-- Placeholder: an enemy this far from every player is removed.
local ENEMY_DESPAWN_RANGE = 90

local gameClock = PausableClock.new()
local playerPositions = PlayerPositionStore.new()
local entityRegistry = EntityRegistry.new()
local enemySimulation = EnemySimulation.new()
local enemyDespawner = EnemyDespawner.new({
	Policy = EnemyDespawnPolicy.new({
		PlayerPositions = playerPositions,
		DespawnRange = ENEMY_DESPAWN_RANGE,
	}),
	Registry = entityRegistry,
	Simulation = enemySimulation,
})
local enemyFactory = EnemyFactory.new({
	HurtboxRegistry = HurtboxRegistry.new(),
	IdMint = EntityIdMint.new(FIRST_ENTITY_ID),
	Registry = entityRegistry,
	Simulation = enemySimulation,
	World = workspace,
})
PlacedEnemySetup.Setup(enemyFactory, enemyDespawner, StandardEnemyDefinitions)

-- The despawner steps first so a removed enemy's controller never runs again.
local enemyClockStepper = ClockStepper.new(gameClock, { enemyDespawner, enemySimulation }, LONGEST_ENEMY_STEP)
RunService.Heartbeat:Connect(function()
	enemyClockStepper:Update()
end)
PauseRequestRelay.Setup(gameClock, SetPausedPacket)
StepRequestRelay.Setup(gameClock, StepPacket)

PlayerPositionRelay.Setup(playerPositions, PlayerPositionPacket)

ShotReportRelay.Setup(function(enemyId: number)
	local entity = entityRegistry:FindById(enemyId)
	return if entity then entity:GetLivingHurtbox() else nil
end, gameClock, playerPositions)

CharacterLoader.Setup(SpawnRequestPacket)
