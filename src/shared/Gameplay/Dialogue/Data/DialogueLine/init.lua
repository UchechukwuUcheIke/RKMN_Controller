--!strict
local DialogueLine = {}

export type DialogueLine = {
	Id: string,
	Speaker: string,
	Text: string,
	VoiceAssetId: string,
}

function DialogueLine.new(id: string, speaker: string, text: string, voiceAssetId: string): DialogueLine
	assert(voiceAssetId ~= "", `Dialogue line {id} needs a VoiceAssetId`)

	return table.freeze({
		Id = id,
		Speaker = speaker,
		Text = text,
		VoiceAssetId = voiceAssetId,
	})
end

return DialogueLine
