--!strict
local EnemyController = require(script.Parent.EnemyController)
local Entity = require(script.Parent.Parent.Entity.Entity)

type EnemyController = EnemyController.EnemyController
type Entity = Entity.Entity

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

function EnemySimulation.FindControllerFor(self: EnemySimulation, entity: Entity): EnemyController?
	for _, controller in self._controllers do
		if controller.Entity == entity then
			return controller
		end
	end

	return nil
end

function EnemySimulation.Step(self: EnemySimulation, deltaTime: number): ()
	local controllers = table.clone(self._controllers)
	local table_find = table.find
	for _, controller in controllers do
		if table_find(self._controllers, controller) then
			controller:Update(deltaTime)
		end
	end
end

return EnemySimulation
