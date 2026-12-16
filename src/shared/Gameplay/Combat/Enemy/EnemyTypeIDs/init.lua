--!strict
export type EnemyTypeID = string

local EnemyTypeIDs = {
	Dummy = "Dummy",
}

table.freeze(EnemyTypeIDs)

return EnemyTypeIDs
