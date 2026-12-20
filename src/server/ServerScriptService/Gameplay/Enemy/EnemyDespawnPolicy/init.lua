--!strict
local Enemy = require(script.Parent.Enemy)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type Enemy = Enemy.Enemy
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local EnemyDespawnPolicy = {}
EnemyDespawnPolicy.__index = EnemyDespawnPolicy

type EnemyDespawnPolicyData = {
	PlayerPositions: PlayerPositionStore,
	DespawnRange: number,
}

type EnemyDespawnPolicyPrototype = typeof(EnemyDespawnPolicy)

export type EnemyDespawnPolicy = typeof(setmetatable(
	{} :: EnemyDespawnPolicyData,
	{} :: EnemyDespawnPolicyPrototype
))

function EnemyDespawnPolicy.new(playerPositionStore: PlayerPositionStore, despawnRange: number): EnemyDespawnPolicy
	local data: EnemyDespawnPolicyData = {
		PlayerPositions = playerPositionStore,
		DespawnRange = despawnRange,
	}

	return setmetatable(data, EnemyDespawnPolicy)
end

function EnemyDespawnPolicy.ShouldDespawn(self: EnemyDespawnPolicy, enemy: Enemy): boolean
	local enemyPosition: Vector3 = enemy:GetPosition()
	local distance: number? = self.PlayerPositions:FindDistanceToNearestPlayer(enemyPosition)
	local isDistanceWithinDespawnRange: boolean = distance ~= nil and distance > self.DespawnRange
	return isDistanceWithinDespawnRange
end

return EnemyDespawnPolicy
