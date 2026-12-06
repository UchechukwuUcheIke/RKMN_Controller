--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local ProjectileDefinition = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileDefinition)
local ShotConfig = require(script.Parent.ShotConfig)

type Direction = Direction.Direction
type ProjectileDefinition = ProjectileDefinition.ProjectileDefinition
type ShotConfig = ShotConfig.ShotConfig

local Shot = {}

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
