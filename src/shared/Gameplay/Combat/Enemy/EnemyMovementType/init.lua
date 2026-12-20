--!strict
export type EnemyMovementType = "Grounded" | "Flying"

local EnemyMovementType = {
	Grounded = "Grounded" :: EnemyMovementType,
	Flying = "Flying" :: EnemyMovementType,
}

table.freeze(EnemyMovementType)

return EnemyMovementType
