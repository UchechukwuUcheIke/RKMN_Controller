--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Data.Direction)
local ProjectileDefinition = require(ReplicatedStorage.Combat.Projectile.ProjectileDefinition)

type Direction = Direction.Direction
type ProjectileDefinition = ProjectileDefinition.ProjectileDefinition

local Shot = {}

export type ShotConfig = {
	ShotId: number,
	Definition: ProjectileDefinition,
	Origin: Vector2,
	Direction: Direction,
}

export type Shot = {
	ShotId: number,
	Definition: ProjectileDefinition,
	Origin: Vector2,
	Direction: Direction,
	FiredAt: number,
	HitCount: number,
	HitEnemyIds: { [number]: boolean },
}

function Shot.new(config: ShotConfig, firedAt: number): Shot
	return {
		ShotId = config.ShotId,
		Definition = config.Definition,
		Origin = config.Origin,
		Direction = config.Direction,
		FiredAt = firedAt,
		HitCount = 0,
		HitEnemyIds = {},
	}
end

return Shot
