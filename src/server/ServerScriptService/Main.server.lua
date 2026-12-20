--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local EnemySpawnZoneRegistry = require(CombatFolder.Enemy.EnemySpawnZoneRegistry)
local StandardEnemyDefinitions = require(CombatFolder.Enemy.StandardEnemyDefinitions)
local EnemyFolder = script.Parent.Gameplay.Enemy
local EnemyFactory = require(EnemyFolder.EnemyFactory)
local EnemyIdMint = require(EnemyFolder.EnemyIdMint)
local EnemyRegistry = require(EnemyFolder.EnemyRegistry)
local ClockStepper = require(EnemyFolder.ClockStepper)
local EnemyDespawnPolicy = require(EnemyFolder.EnemyDespawnPolicy)
local EnemyDespawner = require(EnemyFolder.EnemyDespawner)
local EnemySimulation = require(EnemyFolder.EnemySimulation)
local EnemySpawnZoneBuilder = require(EnemyFolder.EnemySpawnZoneBuilder)
local EnemySpawnZoneSimulation = require(EnemyFolder.EnemySpawnZoneSimulation)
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

-- Enemy ids count down from here so they never match a player's, which are positive in a live game
-- and small negatives in a Studio test server.
local FIRST_ENEMY_ID = -1000

-- A hitch longer than this is stepped as this long, so no enemy is thrown through a floor.
local LONGEST_ENEMY_STEP = 0.1

-- Placeholder: an enemy this far from every player is removed.
local ENEMY_DESPAWN_RANGE = 90

local gameClock = PausableClock.new()
local playerPositions = PlayerPositionStore.new()
local enemyRegistry = EnemyRegistry.new()
local enemySimulation = EnemySimulation.new()
local enemySpawnZoneSimulation = EnemySpawnZoneSimulation.new()
local enemyDespawner = EnemyDespawner.new({
	EnemyDespawnPolicy = EnemyDespawnPolicy.new(playerPositions, ENEMY_DESPAWN_RANGE),
	EnemyRegistry = enemyRegistry,
	EnemySimulation = enemySimulation,
})
local enemyFactory = EnemyFactory.new({
	Definitions = StandardEnemyDefinitions,
	HurtboxRegistry = HurtboxRegistry.new(),
	IdMint = EnemyIdMint.new(FIRST_ENEMY_ID),
	PlayerPositionStore = playerPositions,
	Registry = enemyRegistry,
	Simulation = enemySimulation,
	World = workspace,
})
EnemySpawnZoneBuilder.BuildAndRegisterZones({
	EnemyFactory = enemyFactory,
	EnemyRegistry = enemyRegistry,
	PlayerPositionStore = playerPositions,
	EnemySpawnZoneSimulation = enemySpawnZoneSimulation,
	Definitions = EnemySpawnZoneRegistry,
})

-- The despawner steps first so a removed enemy's controller never runs again,
-- and before the zones so a zone never counts an enemy that is about to go.
local enemyClockStepper = ClockStepper.new(
	gameClock,
	{ enemyDespawner, enemySpawnZoneSimulation, enemySimulation },
	LONGEST_ENEMY_STEP
)
RunService.Heartbeat:Connect(function()
	enemyClockStepper:Update()
end)
PauseRequestRelay.Setup(gameClock, SetPausedPacket)
StepRequestRelay.Setup(gameClock, StepPacket)

PlayerPositionRelay.Setup(playerPositions, PlayerPositionPacket)

ShotReportRelay.Setup(function(enemyId: number)
	local enemy = enemyRegistry:FindById(enemyId)
	return if enemy then enemy:GetLivingHurtbox() else nil
end, gameClock, playerPositions)

CharacterLoader.Setup(SpawnRequestPacket)
