--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DebugStep = require(ReplicatedStorage.Debug.DebugStep)
local PausableClock = require(script.Parent.Parent.Core.PausableClock)

type PausableClock = PausableClock.PausableClock
type RequestPacket = { OnServerInvoke: any }

local StepRequestRelay = {}

local function step(clock: PausableClock): boolean
	if not clock:IsPaused() then
		return false
	end

	clock:Advance(DebugStep.Duration)
	return true
end

function StepRequestRelay.Setup(clock: PausableClock, stepPacket: RequestPacket): ()
	if not RunService:IsStudio() then
		return
	end

	stepPacket.OnServerInvoke = function(_player: Player)
		return step(clock)
	end
end

return StepRequestRelay
