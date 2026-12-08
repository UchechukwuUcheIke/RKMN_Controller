--!strict
export type VolumeGroup = "SFXGroup" | "DialogueGroup"

local VolumeGroup = {
	SFX = "SFXGroup" :: VolumeGroup,
	Dialogue = "DialogueGroup" :: VolumeGroup,
}

table.freeze(VolumeGroup)
return VolumeGroup
