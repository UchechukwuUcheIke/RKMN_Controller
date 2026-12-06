--!strict
local SimulationLoop = {}
SimulationLoop.__index = SimulationLoop

export type Step = (dt: number) -> ()

type SimulationLoopData = {
	_steps: { Step },
	_isPaused: boolean,
}

type SimulationLoopPrototype = typeof(SimulationLoop)

export type SimulationLoop = typeof(setmetatable(
	{} :: SimulationLoopData,
	{} :: SimulationLoopPrototype
))

function SimulationLoop.new(): SimulationLoop
	local data: SimulationLoopData = {
		_steps = {},
		_isPaused = false,
	}

	return setmetatable(data, SimulationLoop)
end

function SimulationLoop.AddStep(self: SimulationLoop, step: Step): ()
	table.insert(self._steps, step)
end

function SimulationLoop._runSteps(self: SimulationLoop, dt: number): ()
	for _, step in self._steps do
		step(dt)
	end
end

function SimulationLoop.Update(self: SimulationLoop, dt: number): ()
	if self._isPaused then
		return
	end

	self:_runSteps(dt)
end

function SimulationLoop.StepOnce(self: SimulationLoop, dt: number): boolean
	if not self._isPaused then
		return false
	end

	self:_runSteps(dt)
	return true
end

function SimulationLoop.SetPaused(self: SimulationLoop, isPaused: boolean): ()
	self._isPaused = isPaused
end

function SimulationLoop.IsPaused(self: SimulationLoop): boolean
	return self._isPaused
end

function SimulationLoop.Destroy(self: SimulationLoop): ()
	table.clear(self._steps)
	setmetatable(self :: any, nil)
end

return SimulationLoop
