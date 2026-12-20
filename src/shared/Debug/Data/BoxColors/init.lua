--!strict
local BoxColors = {
	Hitbox = Color3.fromRGB(255, 70, 70),
	Hurtbox = Color3.fromRGB(70, 220, 100),
	HitContact = Color3.fromRGB(255, 150, 40),
	Tripwire = Color3.fromRGB(70, 170, 255),
	Checkpoint = Color3.fromRGB(255, 255, 255),
	EnemySpawnZone = Color3.fromRGB(255, 190, 60),
	RailCameraZone = Color3.fromRGB(70, 220, 220),
	LockedCameraZone = Color3.fromRGB(255, 120, 200),
	Despawn = Color3.fromRGB(220, 90, 255),
	CollisionSuccess = Color3.fromRGB(255, 235, 70),
	CollisionFailure = Color3.fromRGB(150, 120, 20),
}

table.freeze(BoxColors)

return BoxColors
