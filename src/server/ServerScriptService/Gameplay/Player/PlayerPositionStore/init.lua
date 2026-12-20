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

function PlayerPositionStore.FindDistanceToNearestPlayer(self: PlayerPositionStore, from: Vector3): number?
	local nearest: number? = nil
	for _, position in self._positions do
		local distance = (position - from).Magnitude
		if nearest == nil or distance < nearest then
			nearest = distance
		end
	end

	return nearest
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
