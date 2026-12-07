--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Bounds = require(CombatFolder.Data.Bounds)
local HitResult = require(CombatFolder.Hurtbox.HitResult)

type Bounds = Bounds.Bounds
type HitResult = HitResult.HitResult

local DeliveredHit = {}

export type DeliveredHit = {
	HitboxFrom: Vector2,
	HitboxTo: Vector2,
	HitboxSize: Vector2,
	ContactFraction: number,
	HurtboxBounds: Bounds,
	Result: HitResult,
}

function DeliveredHit.new(
	hitboxFrom: Vector2,
	hitboxTo: Vector2,
	hitboxSize: Vector2,
	contactFraction: number,
	hurtboxBounds: Bounds,
	result: HitResult
): DeliveredHit
	local deliveredHit: DeliveredHit = {
		HitboxFrom = hitboxFrom,
		HitboxTo = hitboxTo,
		HitboxSize = hitboxSize,
		ContactFraction = contactFraction,
		HurtboxBounds = hurtboxBounds,
		Result = result,
	}

	return table.freeze(deliveredHit)
end

function DeliveredHit.GetContactCenter(deliveredHit: DeliveredHit): Vector2
	return deliveredHit.HitboxFrom:Lerp(deliveredHit.HitboxTo, deliveredHit.ContactFraction)
end

return DeliveredHit
