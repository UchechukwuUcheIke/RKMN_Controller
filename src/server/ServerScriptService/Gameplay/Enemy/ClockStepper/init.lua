--!strict
local PausableClock = require(script.Parent.Parent.Parent.Core.PausableClock)

type PausableClock = PausableClock.PausableClock

local ClockStepper = {}
ClockStepper.__index = ClockStepper

export type Steppable = {
	Step: (self: any, dt: number) -> (),
}

type ClockStepperData = {
	_clock: PausableClock,
	_steppables: { Steppable },
	_longestStep: number,
	_lastTime: number,
}

type ClockStepperPrototype = typeof(ClockStepper)

export type ClockStepper = typeof(setmetatable(
	{} :: ClockStepperData,
	{} :: ClockStepperPrototype
))

function ClockStepper.new(clock: PausableClock, steppables: { Steppable }, longestStep: number): ClockStepper
	local data: ClockStepperData = {
		_clock = clock,
		_steppables = steppables,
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
		self:_stepAll(math.min(elapsed, self._longestStep))
	end
end

function ClockStepper._stepAll(self: ClockStepper, dt: number): ()
	for _, steppable in self._steppables do
		steppable:Step(dt)
	end
end

return ClockStepper
