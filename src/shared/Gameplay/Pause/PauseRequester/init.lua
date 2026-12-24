--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

type SimulationLoop = SimulationLoop.SimulationLoop
-- Replies with whether the game is now paused, or nil if the server never answered.
type SetPausedPacket = { Fire: (self: any, isPaused: boolean) -> boolean? }
type ToggleRequested = { Connect: (self: any, onRequested: () -> ()) -> any }

local PauseRequester = {}
PauseRequester.__index = PauseRequester

type PauseRequesterData = {
	_simulationLoop: SimulationLoop,
	_setPausedPacket: SetPausedPacket,
	_isWaiting: boolean,
}

type PauseRequesterPrototype = typeof(PauseRequester)

export type PauseRequester = typeof(setmetatable(
	{} :: PauseRequesterData,
	{} :: PauseRequesterPrototype
))

function PauseRequester.new(
	simulationLoop: SimulationLoop,
	setPausedPacket: SetPausedPacket,
	toggleRequested: ToggleRequested
): PauseRequester
	local data: PauseRequesterData = {
		_simulationLoop = simulationLoop,
		_setPausedPacket = setPausedPacket,
		_isWaiting = false,
	}

	local self = setmetatable(data, PauseRequester)
	toggleRequested:Connect(function()
		self:Toggle()
	end)

	return self
end

function PauseRequester.IsPaused(self: PauseRequester): boolean
	return self._simulationLoop:IsPaused()
end

function PauseRequester._sendServerRequest(self: PauseRequester, isPaused: boolean): ()
	self._isWaiting = true
	local reply = self._setPausedPacket:Fire(isPaused)
	self._isWaiting = false

	local receivedReply = reply ~= nil
	if receivedReply then
		self._simulationLoop:SetPaused(reply :: boolean)
	end
end

function PauseRequester.RequestPaused(self: PauseRequester, isPaused: boolean): ()
	if self._isWaiting then
		return
	end

	task.spawn(self._sendServerRequest, self, isPaused)
end

function PauseRequester.Toggle(self: PauseRequester): ()
	self:RequestPaused(not self:IsPaused())
end

return PauseRequester
