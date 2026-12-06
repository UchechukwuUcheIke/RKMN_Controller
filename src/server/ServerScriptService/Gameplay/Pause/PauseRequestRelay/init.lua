--!strict
local Players = game:GetService("Players")
local PausableClock = require(script.Parent.Parent.Parent.Core.PausableClock)

type PausableClock = PausableClock.PausableClock
type RequestPacket = { OnServerInvoke: any }

local PauseRequestRelay = {}

local function setPaused(clock: PausableClock, shouldPause: boolean): boolean
	if shouldPause then
		clock:Pause()
	else
		clock:Resume()
	end

	return clock:IsPaused()
end

-- Lets the player pause and resume the server's game time.
function PauseRequestRelay.Setup(clock: PausableClock, setPausedPacket: RequestPacket): ()
	setPausedPacket.OnServerInvoke = function(_player: Player, shouldPause: boolean)
		return setPaused(clock, shouldPause)
	end

	-- Nobody is left to resume the game.
	Players.PlayerRemoving:Connect(function()
		clock:Resume()
	end)
end

return PauseRequestRelay
