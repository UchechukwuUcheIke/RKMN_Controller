--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Combat.Data.Bounds)
local Shot = require(script.Parent.Shot)

type Bounds = Bounds.Bounds
type Shot = Shot.Shot

local ShotValidationClaim = {}

export type ShotValidationClaim = {
	Shot: Shot?,
	EnemyId: number,
	EnemyBounds: Bounds?,
}

return ShotValidationClaim
