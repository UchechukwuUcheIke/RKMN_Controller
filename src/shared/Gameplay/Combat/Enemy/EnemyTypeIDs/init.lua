--!strict
export type EnemyTypeID = string

local EnemyTypeIDs = {
	Dummy = "Dummy",
	Spiky = "Spiky",
	Jamminger = "Jamminger",
}

table.freeze(EnemyTypeIDs)

return EnemyTypeIDs
