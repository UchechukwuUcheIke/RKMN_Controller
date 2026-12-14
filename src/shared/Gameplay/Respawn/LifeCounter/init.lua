--!strict
local LifeCounter = {}
LifeCounter.__index = LifeCounter

type LifeCounterData = {
	_startingLives: number,
	_remainingLives: number,
}

type LifeCounterPrototype = typeof(LifeCounter)

export type LifeCounter = typeof(setmetatable(
	{} :: LifeCounterData,
	{} :: LifeCounterPrototype
))

function LifeCounter.new(startingLives: number): LifeCounter
	assert(startingLives > 0, "Starting lives must be positive")

	local data: LifeCounterData = {
		_startingLives = startingLives,
		_remainingLives = startingLives,
	}

	return setmetatable(data, LifeCounter)
end

function LifeCounter.LoseOneLife(self: LifeCounter): ()
	self._remainingLives = math.max(0, self._remainingLives - 1)
end

function LifeCounter.HasNoLivesRemaining(self: LifeCounter): boolean
	return self._remainingLives == 0
end

function LifeCounter.RefillLives(self: LifeCounter): ()
	self._remainingLives = self._startingLives
end

function LifeCounter.GetRemainingLives(self: LifeCounter): number
	return self._remainingLives
end

return LifeCounter
