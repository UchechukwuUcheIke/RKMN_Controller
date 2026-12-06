--!strict
local ShotAllowance = {}
ShotAllowance.__index = ShotAllowance

type ShotAllowanceData = {
	_capacity: number,
	_cooldown: number,
	_shotsAvailable: number,
	_updatedAt: number,
}

type ShotAllowancePrototype = typeof(ShotAllowance)

export type ShotAllowance = typeof(setmetatable(
	{} :: ShotAllowanceData,
	{} :: ShotAllowancePrototype
))

function ShotAllowance.new(capacity: number, cooldown: number, now: number): ShotAllowance
	local data: ShotAllowanceData = {
		_capacity = capacity,
		_cooldown = cooldown,
		_shotsAvailable = capacity,
		_updatedAt = now,
	}

	return setmetatable(data, ShotAllowance)
end

function ShotAllowance._refill(self: ShotAllowance, now: number): ()
	local shotsRefilled = (now - self._updatedAt) / self._cooldown
	self._shotsAvailable = math.min(self._capacity, self._shotsAvailable + shotsRefilled)
	self._updatedAt = now
end

function ShotAllowance.TrySpend(self: ShotAllowance, now: number): boolean
	self:_refill(now)
	local allowanceExhausted = self._shotsAvailable < 1
	if allowanceExhausted then
		return false
	end

	self._shotsAvailable -= 1
	return true
end

return ShotAllowance
