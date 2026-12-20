--!strict
local PlayerPositionStore = {}
PlayerPositionStore.__index = PlayerPositionStore
PlayerPositionStore.ClassName = "PlayerPositionStore"

type PlayerPositionStoreData = {
	_positions: { [Player]: Vector3 },
}

type PlayerPositionStorePrototype = typeof({__index = PlayerPositionStore})

export type PlayerPositionStore = typeof(setmetatable(
	{} :: PlayerPositionStoreData,
	{} :: PlayerPositionStorePrototype))

function PlayerPositionStore.new(): PlayerPositionStore
	local data: PlayerPositionStoreData = {
		_positions = {},
	}

	return setmetatable(data, PlayerPositionStore)
end

function PlayerPositionStore.RecordPlayerPosition(self: PlayerPositionStore, player: Player, position: Vector3): ()
	self._positions[player] = position
end

function PlayerPositionStore.FindPlayerPosition(self: PlayerPositionStore, player: Player): Vector3?
	return self._positions[player]
end

function PlayerPositionStore.FindNearestPlayerPosition(self: PlayerPositionStore, fromPosition: Vector3): Vector3?
	local nearestPosition: Vector3? = nil
	local nearestDistance = math.huge
	for _, position in self._positions do
		local distance = (position - fromPosition).Magnitude
		if distance < nearestDistance then
			nearestPosition = position
			nearestDistance = distance
		end
	end

	return nearestPosition
end

function PlayerPositionStore.FindDistanceToNearestPlayer(self: PlayerPositionStore, fromPosition: Vector3): number?
	local nearestPosition = self:FindNearestPlayerPosition(fromPosition)
	if nearestPosition == nil then
		return nil
	end

	local distance = (nearestPosition - fromPosition).Magnitude
	return distance
end

function PlayerPositionStore.ListPlayerPositions(self: PlayerPositionStore): { Vector3 }
	local positions = {}
	for _, position in self._positions do
		table.insert(positions, position)
	end

	return positions
end

function PlayerPositionStore.ForgetPlayer(self: PlayerPositionStore, player: Player): ()
	self._positions[player] = nil
end

table.freeze(PlayerPositionStore)

return PlayerPositionStore
