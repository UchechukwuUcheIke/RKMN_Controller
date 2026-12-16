--!strict
local EnemyController = require(script.Parent.EnemyController)

type EnemyController = EnemyController.EnemyController

local EnemySimulation = {}
EnemySimulation.__index = EnemySimulation

type EnemySimulationData = {
	_controllers: { EnemyController },
}

type EnemySimulationPrototype = typeof(EnemySimulation)

export type EnemySimulation = typeof(setmetatable(
	{} :: EnemySimulationData,
	{} :: EnemySimulationPrototype
))

function EnemySimulation.new(): EnemySimulation
	local data: EnemySimulationData = {
		_controllers = {},
	}

	return setmetatable(data, EnemySimulation)
end

function EnemySimulation.Register(self: EnemySimulation, controller: EnemyController): ()
	assert(not table.find(self._controllers, controller), "EnemyController is already registered")
	table.insert(self._controllers, controller)
end

function EnemySimulation.Unregister(self: EnemySimulation, controller: EnemyController): ()
	local index = table.find(self._controllers, controller)
	if index then
		table.remove(self._controllers, index)
	end
end

function EnemySimulation.Step(self: EnemySimulation, dt: number): ()
	for _, controller in table.clone(self._controllers) do
		if table.find(self._controllers, controller) then
			controller:Update(dt)
		end
	end
end

return EnemySimulation
