local MovementConfig = {
	WallSlideSpeed = 4,
	WalkSpeed = 16,
	MoveSpeed = 10,
	DashSpeed = 30,
	MaxDashDuration = 0.4,
	JumpHeight = 12,
	TimeToApex = 0.3,
	FallGravityMultiplier = 1,
	JumpCutGravityMultiplier = 3,
	FallSpeed = 30,
	WallCoyoteTime = 0.1,
	DoubleTapWindow = 0.25,
	StunDuration = 0.35,
	KnockbackSpeed = 8,
}

table.freeze(MovementConfig)

return MovementConfig
