--!strict
local StarterGui = game:GetService("StarterGui")

const NUM_ATTEMPTS = 10
const SECONDS_BETWEEN_ATTEMPTS = 0.5

local RobloxResetDisabler = {}

local function disableWithRetries(): ()
	for _ = 1, NUM_ATTEMPTS do
		local succeeded = pcall(function()
			StarterGui:SetCore("ResetButtonCallback", false)
		end)
		if succeeded then
			return
		end
		task.wait(SECONDS_BETWEEN_ATTEMPTS)
	end

	warn("Could not disable the Reset button")
end

function RobloxResetDisabler.Disable(): ()
	task.spawn(disableWithRetries)
end

return RobloxResetDisabler
