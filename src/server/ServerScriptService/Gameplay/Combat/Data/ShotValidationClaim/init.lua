--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local Shot = require(script.Parent.Shot)

type Bounds = Bounds.Bounds
type Shot = Shot.Shot

local ShotValidationClaim = {}

export type ShotValidationClaim = {
	Shot: Shot?,
	EnemyId: number,
	EnemyBounds: Bounds?,
}

function ShotValidationClaim.new(shot: Shot?, enemyId: number, enemyBounds: Bounds?): ShotValidationClaim
	return table.freeze({
		Shot = shot,
		EnemyId = enemyId,
		EnemyBounds = enemyBounds,
	})
end

return ShotValidationClaim
