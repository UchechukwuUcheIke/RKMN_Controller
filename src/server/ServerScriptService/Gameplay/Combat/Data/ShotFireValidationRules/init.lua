--!strict
local ShotFireValidationRules = {}

export type ShotFireValidationRules = {
	Cooldown: number,
	Allowance: number,
	MaxOriginDistance: number,
}

function ShotFireValidationRules.new(cooldown: number, allowance: number, maxOriginDistance: number): ShotFireValidationRules
	return table.freeze({
		Cooldown = cooldown,
		Allowance = allowance,
		MaxOriginDistance = maxOriginDistance,
	})
end

return ShotFireValidationRules
