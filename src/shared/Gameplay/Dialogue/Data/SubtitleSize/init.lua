--!strict
export type SubtitleSize = "Small" | "Medium" | "Large"

local SubtitleSize = {
	Small = "Small" :: SubtitleSize,
	Medium = "Medium" :: SubtitleSize,
	Large = "Large" :: SubtitleSize,
}

table.freeze(SubtitleSize)
return SubtitleSize
