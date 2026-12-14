--!strict
local Checkpoint = {}

export type Checkpoint = {
	xCoordinate: number,
	RespawnPosition: Vector3,
}

function Checkpoint.new(xCoordinate: number, respawnPosition: Vector3): Checkpoint
	return table.freeze({
		xCoordinate = xCoordinate,
		RespawnPosition = respawnPosition,
	})
end

return Checkpoint
