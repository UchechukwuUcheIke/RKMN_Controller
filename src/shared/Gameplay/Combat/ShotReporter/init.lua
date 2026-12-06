--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local Hurtbox = require(CombatFolder.Hurtbox.Hurtbox)
local Projectile = require(CombatFolder.Projectile.Projectile)
local ProjectileSimulation = require(CombatFolder.Projectile.ProjectileSimulation)

type Hurtbox = Hurtbox.Hurtbox
type Projectile = Projectile.Projectile
type ProjectileSimulation = ProjectileSimulation.ProjectileSimulation
type Packet = { Fire: (self: any, ...any) -> ...any }

local ShotReporter = {}
ShotReporter.__index = ShotReporter

type ShotReporterData = {
	_projectileSimulation: ProjectileSimulation,
	_ownerId: number,
	_shotFiredPacket: Packet,
	_shotHitPacket: Packet,
	_nextShotId: number,
	_shotIds: { [Projectile]: number },
	_connections: { any },
}

type ShotReporterPrototype = typeof(ShotReporter)

export type ShotReporter = typeof(setmetatable(
	{} :: ShotReporterData,
	{} :: ShotReporterPrototype
))

function ShotReporter.new(
	projectileSimulation: ProjectileSimulation,
	ownerId: number,
	shotFiredPacket: Packet,
	shotHitPacket: Packet
): ShotReporter
	local data: ShotReporterData = {
		_projectileSimulation = projectileSimulation,
		_ownerId = ownerId,
		_shotFiredPacket = shotFiredPacket,
		_shotHitPacket = shotHitPacket,
		_nextShotId = 1,
		_shotIds = {},
		_connections = {},
	}

	local self: ShotReporter = setmetatable(data, ShotReporter)
	self:_listenToProjectiles()
	return self
end

function ShotReporter._listenToProjectiles(self: ShotReporter): ()
	local projectileSimulation = self._projectileSimulation
	self._connections = {
		projectileSimulation.ProjectileRegistered:Connect(function(projectile: Projectile)
			self:_reportFire(projectile)
		end),
		projectileSimulation.ProjectileHit:Connect(function(projectile: Projectile, hurtbox: Hurtbox)
			self:_reportHit(projectile, hurtbox)
		end),
		projectileSimulation.ProjectileDespawned:Connect(function(projectile: Projectile)
			self._shotIds[projectile] = nil
		end),
	}
end

function ShotReporter._reportFire(self: ShotReporter, projectile: Projectile): ()
	local doesProjectileBelongToOwner = projectile.OwnerId == self._ownerId
	if not doesProjectileBelongToOwner then
		return
	end

	local shotId = self._nextShotId
	self._nextShotId += 1
	self._shotIds[projectile] = shotId

	local isFacingRight = projectile.Direction == Direction.Right
	self._shotFiredPacket:Fire(shotId, projectile.Position, isFacingRight)
end

function ShotReporter._reportHit(self: ShotReporter, projectile: Projectile, hurtbox: Hurtbox): ()
	local shotId = self._shotIds[projectile]
	if shotId then
		self._shotHitPacket:Fire(shotId, hurtbox.OwnerId)
	end
end

function ShotReporter.Destroy(self: ShotReporter): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._shotIds)
	setmetatable(self :: any, nil)
end

return ShotReporter
