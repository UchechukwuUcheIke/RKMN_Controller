--!strict
local ShotValidationVerdict = {
	Accepted = "Accepted",
	UnknownShot = "UnknownShot",
	UnknownEnemy = "UnknownEnemy",
	AlreadyHit = "AlreadyHit",
	ShotUsedUp = "ShotUsedUp",
	OutOfReach = "OutOfReach",
	BehindWall = "BehindWall",
	InvalidDirection = "InvalidDirection",
	DuplicateShot = "DuplicateShot",
	TooFarFromShooter = "TooFarFromShooter",
	FiredTooSoon = "FiredTooSoon",
}

export type ShotValidationVerdict =
	"Accepted"
	| "UnknownShot"
	| "UnknownEnemy"
	| "AlreadyHit"
	| "ShotUsedUp"
	| "OutOfReach"
	| "BehindWall"
	| "InvalidDirection"
	| "DuplicateShot"
	| "TooFarFromShooter"
	| "FiredTooSoon"

table.freeze(ShotValidationVerdict)

return ShotValidationVerdict
