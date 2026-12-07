--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local DeliveredHit = require(ReplicatedStorage.Gameplay.Combat.Hitbox.DeliveredHit)
local Projectile = require(ReplicatedStorage.Gameplay.Combat.Projectile.Projectile)
local ProjectileStepOutcome = require(ReplicatedStorage.Gameplay.Combat.Projectile.ProjectileStepOutcome)

type CombatSimulation = CombatSimulation.CombatSimulation
type DeliveredHit = DeliveredHit.DeliveredHit
type Projectile = Projectile.Projectile
type ProjectileStepOutcome = ProjectileStepOutcome.ProjectileStepOutcome
type Connection = { Disconnect: (self: any) -> () }

const DEFAULT_LINGER_SECONDS = 0.5

local CombatRecorder = {}
CombatRecorder.__index = CombatRecorder

export type RecordedHit = {
	Hit: DeliveredHit,
	Age: number,
}

export type RecordedDespawn = {
	Center: Vector2,
	Size: Vector2,
	Outcome: ProjectileStepOutcome,
	Age: number,
}

type CombatRecorderData = {
	_lingerSeconds: number,
	_hits: { RecordedHit },
	_despawns: { RecordedDespawn },
	_lastHit: DeliveredHit?,
	_lastDespawnOutcome: ProjectileStepOutcome?,
	_connections: { Connection },
}

type CombatRecorderPrototype = typeof(CombatRecorder)

export type CombatRecorder = typeof(setmetatable(
	{} :: CombatRecorderData,
	{} :: CombatRecorderPrototype
))

function CombatRecorder.new(combatSimulation: CombatSimulation, lingerSeconds: number?): CombatRecorder
	local data: CombatRecorderData = {
		_lingerSeconds = lingerSeconds or DEFAULT_LINGER_SECONDS,
		_hits = {},
		_despawns = {},
		_lastHit = nil,
		_lastDespawnOutcome = nil,
		_connections = {},
	}

	local self = setmetatable(data, CombatRecorder)
	self:_listenTo(combatSimulation)

	return self
end

function CombatRecorder._listenTo(self: CombatRecorder, combatSimulation: CombatSimulation): ()
	table.insert(self._connections, combatSimulation.HitDelivered:Connect(function(hit: DeliveredHit)
		self:_recordHit(hit)
	end))

	table.insert(self._connections, combatSimulation.Projectiles.ProjectileDespawned:Connect(
		function(projectile: Projectile, outcome: ProjectileStepOutcome)
			self:_recordDespawn(projectile, outcome)
		end
	))

	table.insert(self._connections, combatSimulation.Stepped:Connect(function(dt: number)
		self:_age(dt)
	end))
end

function CombatRecorder._recordHit(self: CombatRecorder, hit: DeliveredHit): ()
	self._lastHit = hit
	table.insert(self._hits, { Hit = hit, Age = 0 })
end

function CombatRecorder._recordDespawn(self: CombatRecorder, projectile: Projectile, outcome: ProjectileStepOutcome): ()
	self._lastDespawnOutcome = outcome
	table.insert(self._despawns, {
		Center = projectile.Hitbox:GetCenter(),
		Size = projectile.Hitbox.Size,
		Outcome = outcome,
		Age = 0,
	})
end

function CombatRecorder._ageAndExpire(self: CombatRecorder, records: { { Age: number } }, dt: number): ()
	for index = #records, 1, -1 do
		local record = records[index]
		record.Age += dt
		if record.Age >= self._lingerSeconds then
			table.remove(records, index)
		end
	end
end

function CombatRecorder._age(self: CombatRecorder, dt: number): ()
	self:_ageAndExpire(self._hits, dt)
	self:_ageAndExpire(self._despawns, dt)
end

function CombatRecorder.GetLingerSeconds(self: CombatRecorder): number
	return self._lingerSeconds
end

function CombatRecorder.GetHits(self: CombatRecorder): { RecordedHit }
	return self._hits
end

function CombatRecorder.GetDespawns(self: CombatRecorder): { RecordedDespawn }
	return self._despawns
end

-- Unlike the records, these never expire, so a reader can still show the latest result long after it happened.
function CombatRecorder.GetLastHit(self: CombatRecorder): DeliveredHit?
	return self._lastHit
end

function CombatRecorder.GetLastDespawnOutcome(self: CombatRecorder): ProjectileStepOutcome?
	return self._lastDespawnOutcome
end

function CombatRecorder.Destroy(self: CombatRecorder): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
	table.clear(self._hits)
	table.clear(self._despawns)
	setmetatable(self :: any, nil)
end

return CombatRecorder
