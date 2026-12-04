--!strict
local ShotValidationVerdict = {
	Accepted = "Accepted",
	UnknownShot = "UnknownShot",
	UnknownEnemy = "UnknownEnemy",
	AlreadyHit = "AlreadyHit",
	ShotUsedUp = "ShotUsedUp",
	OutOfReach = "OutOfReach",
	BehindWall = "BehindWall",
}

export type ShotValidationVerdict =
	"Accepted"
	| "UnknownShot"
	| "UnknownEnemy"
	| "AlreadyHit"
	| "ShotUsedUp"
	| "OutOfReach"
	| "BehindWall"

table.freeze(ShotValidationVerdict)

return ShotValidationVerdict
