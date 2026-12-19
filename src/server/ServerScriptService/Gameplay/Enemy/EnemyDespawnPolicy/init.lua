--!strict
local Entity = require(script.Parent.Parent.Entity.Entity)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type Entity = Entity.Entity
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

function EnemyDespawnPolicy.ShouldDespawn(self: EnemyDespawnPolicy, entity: Entity): boolean
	local entityPosition: Vector3 = entity:GetPosition()
	local distance: number? = self.PlayerPositions:FindDistanceToNearestPlayer(entityPosition)
	local isDistanceWithinDespawnRange: boolean = distance ~= nil and distance > self.DespawnRange
	return isDistanceWithinDespawnRange
end

return EnemyDespawnPolicy
