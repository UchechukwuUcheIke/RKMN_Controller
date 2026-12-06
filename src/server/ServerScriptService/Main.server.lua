--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DummyEnemySetup = require(CombatFolder.Enemy.DummyEnemySetup)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local ShotReportRelay = require(script.Parent.Gameplay.Combat.ShotReportRelay)

local findEnemy = DummyEnemySetup.Setup(HurtboxRegistry.new())

-- NOTE: not a fan of how we find enemies today, we really should have some registry that allows us to look them up
-- hint hint
ShotReportRelay.Setup(function(enemyId: number)
	local enemy = findEnemy(enemyId)
	return if enemy then enemy:GetLivingHurtbox() else nil
end)
