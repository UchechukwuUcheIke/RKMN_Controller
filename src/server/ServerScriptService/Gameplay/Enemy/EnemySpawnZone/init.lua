--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)
local EnemyFactory = require(script.Parent.EnemyFactory)
local EnemyRegistry = require(script.Parent.EnemyRegistry)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)

type EnemySpawnZoneDefinition = EnemySpawnZoneDefinition.EnemySpawnZoneDefinition
type EnemyFactory = EnemyFactory.EnemyFactory
type EnemyRegistry = EnemyRegistry.EnemyRegistry
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local EnemySpawnZone = {}
EnemySpawnZone.__index = EnemySpawnZone

export type EnemySpawnZoneDependencies = {
	EnemyFactory: EnemyFactory,
	EnemyRegistry: EnemyRegistry,
	PlayerPositionStore: PlayerPositionStore,
	Definition: EnemySpawnZoneDefinition,
}

type EnemySpawnZoneData = EnemySpawnZoneDependencies & {
	_enemyIdByPlacement: { [number]: number },
	_wasPlayerInside: boolean,
}

type EnemySpawnZonePrototype = typeof(EnemySpawnZone)

export type EnemySpawnZone = typeof(setmetatable(
	{} :: EnemySpawnZoneData,
	{} :: EnemySpawnZonePrototype
))

function EnemySpawnZone.new(dependencies: EnemySpawnZoneDependencies): EnemySpawnZone
	local data: EnemySpawnZoneData = {
		EnemyFactory = dependencies.EnemyFactory,
		EnemyRegistry = dependencies.EnemyRegistry,
		PlayerPositionStore = dependencies.PlayerPositionStore,
		Definition = dependencies.Definition,
		_enemyIdByPlacement = {},
		_wasPlayerInside = false,
	}

	return setmetatable(data, EnemySpawnZone)
end

function EnemySpawnZone._isPlacementOccupied(self: EnemySpawnZone, placementIndex: number): boolean
	local enemyId = self._enemyIdByPlacement[placementIndex]
	return enemyId ~= nil and self.EnemyRegistry:FindById(enemyId) ~= nil
end

function EnemySpawnZone._fillPlacement(self: EnemySpawnZone, placementIndex: number): ()
	local placement = self.Definition.EnemyPlacements[placementIndex]
	local enemy = self.EnemyFactory:BuildEnemyAt(placement.EnemyType, placement.Position)
	self._enemyIdByPlacement[placementIndex] = enemy.Id
end

function EnemySpawnZone._spawnMissingEnemies(self: EnemySpawnZone): ()
	for placementIndex in self.Definition.EnemyPlacements do
		if not self:_isPlacementOccupied(placementIndex) then
			self:_fillPlacement(placementIndex)
		end
	end
end

function EnemySpawnZone._isAnyPlayerInsideZone(self: EnemySpawnZone): boolean
	for _, position in self.PlayerPositionStore:ListPlayerPositions() do
		if position.X >= self.Definition.MinXCoordinate and position.X <= self.Definition.MaxXCoordinate then
			return true
		end
	end

	return false
end

function EnemySpawnZone.Update(self: EnemySpawnZone): ()
	local isPlayerInside = self:_isAnyPlayerInsideZone()
	if isPlayerInside and not self._wasPlayerInside then
		self:_spawnMissingEnemies()
	end

	self._wasPlayerInside = isPlayerInside
end

return EnemySpawnZone
