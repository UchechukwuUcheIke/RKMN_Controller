--!strict
local ShotValidationTolerances = {}

export type ShotValidationTolerances = {
	Time: number,
	Distance: number,
}

function ShotValidationTolerances.new(time: number, distance: number): ShotValidationTolerances
	return table.freeze({
		Time = time,
		Distance = distance,
	})
end

return ShotValidationTolerances
