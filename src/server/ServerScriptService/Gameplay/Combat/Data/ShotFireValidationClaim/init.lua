--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Core.Data.Direction)

type Direction = Direction.Direction

local ShotFireValidationClaim = {}

export type ShotFireValidationClaim = {
	Player: Player,
	ShotId: number,
	Origin: Vector2,
	Direction: Direction,
	ShooterPosition: Vector2?,
}

function ShotFireValidationClaim.new(
	player: Player,
	shotId: number,
	origin: Vector2,
	direction: Direction,
	shooterPosition: Vector2?
): ShotFireValidationClaim
	return table.freeze({
		Player = player,
		ShotId = shotId,
		Origin = origin,
		Direction = direction,
		ShooterPosition = shooterPosition,
	})
end

return ShotFireValidationClaim
