--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ProjectileDefinition = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileDefinition)

type Direction = Direction.Direction
type ProjectileDefinition = ProjectileDefinition.ProjectileDefinition

local ShotConfig = {}

export type ShotConfig = {
	ShotId: number,
	Definition: ProjectileDefinition,
	Origin: Vector2,
	Direction: Direction,
}

function ShotConfig.new(
	shotId: number,
	definition: ProjectileDefinition,
	origin: Vector2,
	direction: Direction
): ShotConfig
	return table.freeze({
		ShotId = shotId,
		Definition = definition,
		Origin = origin,
		Direction = direction,
	})
end

return ShotConfig
