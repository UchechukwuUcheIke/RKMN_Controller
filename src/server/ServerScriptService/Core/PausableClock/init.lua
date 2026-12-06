--!strict
local PausableClock = {}
PausableClock.__index = PausableClock

type PausableClockData = {
	_sourceClock: () -> number,
	_timeBehindSource: number,
	_isPaused: boolean,
	_heldTime: number,
}

type PausableClockPrototype = typeof(PausableClock)

export type PausableClock = typeof(setmetatable(
	{} :: PausableClockData,
	{} :: PausableClockPrototype
))

function PausableClock.new(sourceClock: (() -> number)?): PausableClock
	local data: PausableClockData = {
		_sourceClock = sourceClock or os.clock,
		_timeBehindSource = 0,
		_isPaused = false,
		_heldTime = 0,
	}

	return setmetatable(data, PausableClock)
end

function PausableClock.Now(self: PausableClock): number
	if self._isPaused then
		return self._heldTime
	end

	return self._sourceClock() - self._timeBehindSource
end

function PausableClock.IsPaused(self: PausableClock): boolean
	return self._isPaused
end

function PausableClock.Pause(self: PausableClock): ()
	self._heldTime = self:Now()
	self._isPaused = true
end

function PausableClock.Resume(self: PausableClock): ()
	if not self._isPaused then
		return
	end

	self._timeBehindSource = self._sourceClock() - self._heldTime
	self._isPaused = false
end

function PausableClock.Advance(self: PausableClock, dt: number): ()
	assert(self._isPaused, "PausableClock can only be advanced while paused")
	assert(dt >= 0, "PausableClock cannot go backwards")

	self._heldTime += dt
end

return PausableClock
