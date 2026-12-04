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

return ShotFireValidationClaim
