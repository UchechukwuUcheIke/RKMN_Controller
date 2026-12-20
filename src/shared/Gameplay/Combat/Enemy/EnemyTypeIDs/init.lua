--!strict
export type EnemyTypeID = string

local EnemyTypeIDs = {
	Dummy = "Dummy",
	Spiky = "Spiky",
}

table.freeze(EnemyTypeIDs)

return EnemyTypeIDs
