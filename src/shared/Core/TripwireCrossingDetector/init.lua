--!strict
local TripwireCrossingDetector = {}
TripwireCrossingDetector.__index = TripwireCrossingDetector

-- A vertical line: anything with an X coordinate.
export type Tripwire = {
	xCoordinate: number,
}
export type GetPlayerXCoordinate = () -> number?
export type OnPlayerCrossedTripwire = (tripwire: any) -> ()

type TripwireCrossingDetectorData = {
	_tripwires: { Tripwire },
	_getPlayerXCoordinate: GetPlayerXCoordinate,
	_onPlayerCrossedTripwire: OnPlayerCrossedTripwire,
	_playerLastXCoordinate: number?,
}

type TripwireCrossingDetectorPrototype = typeof(TripwireCrossingDetector)

export type TripwireCrossingDetector = typeof(setmetatable(
	{} :: TripwireCrossingDetectorData,
	{} :: TripwireCrossingDetectorPrototype
))

local function hasCrossed(
	playerLastXCoordinate: number,
	playerCurrentXCoordinate: number,
	tripwireXCoordinate: number
): boolean
	local wasLeftOfLine = playerLastXCoordinate < tripwireXCoordinate
	local isLeftOfLine = playerCurrentXCoordinate < tripwireXCoordinate

	return wasLeftOfLine ~= isLeftOfLine
end

function TripwireCrossingDetector.makeCharacterXCoordinateGetter(character: Model): GetPlayerXCoordinate
	return function(): number?
		local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		return if rootPart then rootPart.Position.X else nil
	end
end

function TripwireCrossingDetector.new(
	tripwires: { Tripwire },
	getPlayerXCoordinate: GetPlayerXCoordinate,
	onPlayerCrossedTripwire: OnPlayerCrossedTripwire
): TripwireCrossingDetector
	local data: TripwireCrossingDetectorData = {
		_tripwires = tripwires,
		_getPlayerXCoordinate = getPlayerXCoordinate,
		_onPlayerCrossedTripwire = onPlayerCrossedTripwire,
		_playerLastXCoordinate = getPlayerXCoordinate(),
	}

	return setmetatable(data, TripwireCrossingDetector)
end

function TripwireCrossingDetector.Reset(self: TripwireCrossingDetector): ()
	self._playerLastXCoordinate = self._getPlayerXCoordinate()
end

function TripwireCrossingDetector._reportCrossings(
	self: TripwireCrossingDetector,
	playerLastXCoordinate: number,
	playerCurrentXCoordinate: number
): ()
	for _, tripwire in self._tripwires do
		if hasCrossed(playerLastXCoordinate, playerCurrentXCoordinate, tripwire.xCoordinate) then
			self._onPlayerCrossedTripwire(tripwire)
		end
	end
end

function TripwireCrossingDetector.Step(self: TripwireCrossingDetector): ()
	local playerLastXCoordinate = self._playerLastXCoordinate
	local playerCurrentXCoordinate = self._getPlayerXCoordinate()
	local hasPlayerPosition = playerCurrentXCoordinate ~= nil
	if not hasPlayerPosition then
		return
	end
	assert(playerCurrentXCoordinate)

	self._playerLastXCoordinate = playerCurrentXCoordinate
	if playerLastXCoordinate ~= nil then
		self:_reportCrossings(playerLastXCoordinate, playerCurrentXCoordinate)
	end
end

function TripwireCrossingDetector.Destroy(self: TripwireCrossingDetector): ()
	setmetatable(self :: any, nil)
end

return TripwireCrossingDetector
