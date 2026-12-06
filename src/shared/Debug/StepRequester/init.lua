--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugStep = require(ReplicatedStorage.Debug.DebugStep)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

type SimulationLoop = SimulationLoop.SimulationLoop
-- Replies with whether the server took the step, or nil if it never answered.
type StepPacket = { Fire: (self: any) -> boolean? }

local StepRequester = {}
StepRequester.__index = StepRequester

type StepRequesterData = {
	_loop: SimulationLoop,
	_packet: StepPacket,
	_isWaiting: boolean,
}

type StepRequesterPrototype = typeof(StepRequester)

export type StepRequester = typeof(setmetatable(
	{} :: StepRequesterData,
	{} :: StepRequesterPrototype
))

function StepRequester.new(loop: SimulationLoop, packet: StepPacket): StepRequester
	local data: StepRequesterData = {
		_loop = loop,
		_packet = packet,
		_isWaiting = false,
	}

	return setmetatable(data, StepRequester)
end

function StepRequester._ask(self: StepRequester): ()
	self._isWaiting = true
	local reply = self._packet:Fire()
	self._isWaiting = false

	if reply == true then
		self._loop:StepOnce(DebugStep.Duration)
	end
end

-- The loop only steps once the server has stepped its clock. A request made while another is waiting is ignored.
function StepRequester.RequestStep(self: StepRequester): ()
	if self._isWaiting or not self._loop:IsPaused() then
		return
	end

	task.spawn(self._ask, self)
end

return StepRequester
