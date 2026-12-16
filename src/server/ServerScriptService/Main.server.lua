--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DummyEnemySetup = require(CombatFolder.Enemy.DummyEnemySetup)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local StandardEnemyDefinitions = require(CombatFolder.Enemy.StandardEnemyDefinitions)
local PausableClock = require(script.Parent.Core.PausableClock)
local PauseRequestRelay = require(script.Parent.Gameplay.Pause.PauseRequestRelay)
local StepRequestRelay = require(script.Parent.Debug.StepRequestRelay)
local SetPausedPacket = require(ReplicatedStorage.Gameplay.Pause.Network.SetPausedPacket)
local StepPacket = require(ReplicatedStorage.Debug.Network.StepPacket)
local SpawnRequestPacket = require(ReplicatedStorage.Gameplay.Player.Network.SpawnRequestPacket)
local ShotReportRelay = require(script.Parent.Gameplay.Combat.ShotReportRelay)
local CharacterLoader = require(script.Parent.Gameplay.Player.CharacterLoader)

local findEnemy = DummyEnemySetup.Setup(HurtboxRegistry.new(), StandardEnemyDefinitions)
local gameClock = PausableClock.new()
PauseRequestRelay.Setup(gameClock, SetPausedPacket)
StepRequestRelay.Setup(gameClock, StepPacket)

-- NOTE: not a fan of how we find enemies today, we really should have some registry that allows us to look them up
-- hint hint
ShotReportRelay.Setup(function(enemyId: number)
	local enemy = findEnemy(enemyId)
	return if enemy then enemy:GetLivingHurtbox() else nil
end, gameClock)

CharacterLoader.Setup(SpawnRequestPacket)
