--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Hurtbox = require(CombatFolder.Hurtbox.Hurtbox)
local Projectile = require(CombatFolder.Projectile.Projectile)

type Hurtbox = Hurtbox.Hurtbox
type Projectile = Projectile.Projectile

local ProjectileHit = {}

export type ProjectileHit = {
	Projectile: Projectile,
	Hurtbox: Hurtbox,
}

function ProjectileHit.new(projectile: Projectile, hurtbox: Hurtbox): ProjectileHit
	return table.freeze({
		Projectile = projectile,
		Hurtbox = hurtbox,
	})
end

return ProjectileHit
