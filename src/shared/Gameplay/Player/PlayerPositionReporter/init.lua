--!strict
local PlayerPositionReporter = {}
PlayerPositionReporter.__index = PlayerPositionReporter
PlayerPositionReporter.ClassName = "PlayerPositionReporter"

type PositionPacket = {
	Fire: (self: PositionPacket, position: Vector3, isFacingRight: boolean) -> (),
}

type PlayerPositionReporterData = {
	_packet: PositionPacket,
	_findRootCFrame: () -> CFrame?,
	_secondsBetweenReports: number,
	_secondsSinceReport: number,
	_lastReported: Vector3?,
}

type PlayerPositionReporterPrototype = typeof({__index = PlayerPositionReporter})

export type PlayerPositionReporter = typeof(setmetatable(
	{} :: PlayerPositionReporterData,
	{} :: PlayerPositionReporterPrototype))

function PlayerPositionReporter.new(
	packet: PositionPacket,
	findRootCFrame: () -> CFrame?,
	secondsBetweenReports: number
): PlayerPositionReporter
	local data: PlayerPositionReporterData = {
		_packet = packet,
		_findRootCFrame = findRootCFrame,
		_secondsBetweenReports = secondsBetweenReports,
		_secondsSinceReport = secondsBetweenReports,
		_lastReported = nil,
	}

	return setmetatable(data, PlayerPositionReporter)
end

function PlayerPositionReporter.Update(self: PlayerPositionReporter, dt: number): ()
	self._secondsSinceReport += dt
	if self._secondsSinceReport < self._secondsBetweenReports then
		return
	end

	local rootCFrame = self._findRootCFrame()
	if rootCFrame and rootCFrame.Position ~= self._lastReported then
		self:_report(rootCFrame)
	end
end

function PlayerPositionReporter._report(self: PlayerPositionReporter, rootCFrame: CFrame): ()
	self._packet:Fire(rootCFrame.Position, rootCFrame.LookVector.X >= 0)
	self._lastReported = rootCFrame.Position
	self._secondsSinceReport = 0
end

table.freeze(PlayerPositionReporter)

return PlayerPositionReporter
