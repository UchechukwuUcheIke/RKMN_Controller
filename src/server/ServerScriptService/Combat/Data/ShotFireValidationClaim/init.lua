--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Data.Direction)

type Direction = Direction.Direction

local ShotFireValidationClaim = {}

export type ShotFireValidationClaim = {
	Player: Player,
	Origin: Vector2,
	Direction: Direction,
	ShooterPosition: Vector2?,
	IsShotIdInUse: boolean,
}

function ShotFireValidationClaim.new(
	player: Player,
	origin: Vector2,
	direction: Direction,
	shooterPosition: Vector2?,
	isShotIdInUse: boolean
): ShotFireValidationClaim
	return table.freeze({
		Player = player,
		Origin = origin,
		Direction = direction,
		ShooterPosition = shooterPosition,
		IsShotIdInUse = isShotIdInUse,
	})
end

return ShotFireValidationClaim
