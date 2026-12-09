--!strict
local DialogueTripwire = {}

export type DialogueTripwire = {
	xCoordinate: number,
	SequenceId: string,
}

function DialogueTripwire.new(xCoordinate: number, sequenceId: string): DialogueTripwire
	return table.freeze({
		xCoordinate = xCoordinate,
		SequenceId = sequenceId,
	})
end

return DialogueTripwire
