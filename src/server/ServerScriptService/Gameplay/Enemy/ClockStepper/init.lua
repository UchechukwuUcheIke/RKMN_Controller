--!strict
local PausableClock = require(script.Parent.Parent.Parent.Core.PausableClock)
local EnemySimulation = require(script.Parent.EnemySimulation)

type EnemySimulation = EnemySimulation.EnemySimulation
type PausableClock = PausableClock.PausableClock

local ClockStepper = {}
ClockStepper.__index = ClockStepper

type ClockStepperData = {
	_clock: PausableClock,
	_simulation: EnemySimulation,
	_longestStep: number,
	_lastTime: number,
}

type ClockStepperPrototype = typeof(ClockStepper)

export type ClockStepper = typeof(setmetatable(
	{} :: ClockStepperData,
	{} :: ClockStepperPrototype
))

function ClockStepper.new(clock: PausableClock, simulation: EnemySimulation, longestStep: number): ClockStepper
	local data: ClockStepperData = {
		_clock = clock,
		_simulation = simulation,
		_longestStep = longestStep,
		_lastTime = clock:Now(),
	}

	return setmetatable(data, ClockStepper)
end

function ClockStepper.Update(self: ClockStepper): ()
	local now = self._clock:Now()
	local elapsed = now - self._lastTime
	self._lastTime = now

	if elapsed > 0 then
		self._simulation:Step(math.min(elapsed, self._longestStep))
	end
end

return ClockStepper
