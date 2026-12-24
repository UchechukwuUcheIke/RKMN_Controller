--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugStep = require(ReplicatedStorage.Debug.DebugStep)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local DebugInput = require(ReplicatedStorage.Debug.DebugInput)

type SimulationLoop = SimulationLoop.SimulationLoop
type DebugInput = DebugInput.DebugInput
type StepPacket = { Fire: (self: any) -> boolean? }

local StepRequester = {}
StepRequester.__index = StepRequester

type StepRequesterData = {
	_loop: SimulationLoop,
	_packet: StepPacket,
	_isWaitingForReply: boolean,
}

type StepRequesterPrototype = typeof(StepRequester)

export type StepRequester = typeof(setmetatable(
	{} :: StepRequesterData,
	{} :: StepRequesterPrototype
))

function StepRequester.new(loop: SimulationLoop, packet: StepPacket, debugInput: DebugInput): StepRequester
	local data: StepRequesterData = {
		_loop = loop,
		_packet = packet,
		_isWaitingForReply = false,
	}

	local self = setmetatable(data, StepRequester)
	debugInput.OnStepForward:Connect(function()
		self:RequestStep()
	end)

	return self
end

function StepRequester._ask(self: StepRequester): ()
	self._isWaitingForReply = true
	local reply = self._packet:Fire()
	self._isWaitingForReply = false

	if reply == true then
		self._loop:StepOnce(DebugStep.Duration)
	end
end

function StepRequester.RequestStep(self: StepRequester): ()
	if self._isWaitingForReply or not self._loop:IsPaused() then
		return
	end

	task.spawn(self._ask, self)
end

return StepRequester
