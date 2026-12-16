--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local StandardEnemyDefinitions = require(CombatFolder.Enemy.StandardEnemyDefinitions)
local EntityFolder = script.Parent.Gameplay.Entity
local EnemyFactory = require(EntityFolder.EnemyFactory)
local EntityIdMint = require(EntityFolder.EntityIdMint)
local EntityRegistry = require(EntityFolder.EntityRegistry)
local PlacedEnemySetup = require(EntityFolder.PlacedEnemySetup)
local PausableClock = require(script.Parent.Core.PausableClock)
local PauseRequestRelay = require(script.Parent.Gameplay.Pause.PauseRequestRelay)
local StepRequestRelay = require(script.Parent.Debug.StepRequestRelay)
local SetPausedPacket = require(ReplicatedStorage.Gameplay.Pause.Network.SetPausedPacket)
local StepPacket = require(ReplicatedStorage.Debug.Network.StepPacket)
local SpawnRequestPacket = require(ReplicatedStorage.Gameplay.Player.Network.SpawnRequestPacket)
local ShotReportRelay = require(script.Parent.Gameplay.Combat.ShotReportRelay)
local CharacterLoader = require(script.Parent.Gameplay.Player.CharacterLoader)

-- Entity ids count down from here so they never match a player's, which are positive in a live game
-- and small negatives in a Studio test server.
local FIRST_ENTITY_ID = -1000

local entityRegistry = EntityRegistry.new()
local enemyFactory = EnemyFactory.new({
	HurtboxRegistry = HurtboxRegistry.new(),
	IdMint = EntityIdMint.new(FIRST_ENTITY_ID),
	Registry = entityRegistry,
})
PlacedEnemySetup.Setup(enemyFactory, StandardEnemyDefinitions)
local gameClock = PausableClock.new()
PauseRequestRelay.Setup(gameClock, SetPausedPacket)
StepRequestRelay.Setup(gameClock, StepPacket)

ShotReportRelay.Setup(function(enemyId: number)
	local entity = entityRegistry:FindById(enemyId)
	return if entity then entity:GetLivingHurtbox() else nil
end, gameClock)

CharacterLoader.Setup(SpawnRequestPacket)
