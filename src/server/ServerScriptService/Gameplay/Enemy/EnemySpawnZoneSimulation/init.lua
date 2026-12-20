--!strict
local EnemySpawnZone = require(script.Parent.EnemySpawnZone)

type EnemySpawnZone = EnemySpawnZone.EnemySpawnZone

local EnemySpawnZoneSimulation = {}
EnemySpawnZoneSimulation.__index = EnemySpawnZoneSimulation

type EnemySpawnZoneSimulationData = {
	_zones: { EnemySpawnZone },
}

type EnemySpawnZoneSimulationPrototype = typeof(EnemySpawnZoneSimulation)

export type EnemySpawnZoneSimulation = typeof(setmetatable(
	{} :: EnemySpawnZoneSimulationData,
	{} :: EnemySpawnZoneSimulationPrototype
))

function EnemySpawnZoneSimulation.new(): EnemySpawnZoneSimulation
	local data: EnemySpawnZoneSimulationData = {
		_zones = {},
	}

	return setmetatable(data, EnemySpawnZoneSimulation)
end

function EnemySpawnZoneSimulation.Register(self: EnemySpawnZoneSimulation, zone: EnemySpawnZone): ()
	assert(not table.find(self._zones, zone), "EnemySpawnZone is already registered")
	table.insert(self._zones, zone)
end

function EnemySpawnZoneSimulation.Unregister(self: EnemySpawnZoneSimulation, zone: EnemySpawnZone): ()
	local index = table.find(self._zones, zone)
	if index then
		table.remove(self._zones, index)
	end
end

function EnemySpawnZoneSimulation.Step(self: EnemySpawnZoneSimulation, _deltaTime: number): ()
	for _, zone in self._zones do
		zone:Update()
	end
end

return EnemySpawnZoneSimulation
