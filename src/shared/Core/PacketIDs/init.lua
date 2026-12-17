--!strict
export type PacketID = string

local PacketIDs = {
    SubmitBugReport = "SubmitBugReport" :: PacketID,
    ReportControlPreference = "ReportControlPreference" :: PacketID,
    ShotFired = "ShotFired" :: PacketID,
    ShotHit = "ShotHit" :: PacketID,
    SetPaused = "SetPaused" :: PacketID,
    Step = "Step" :: PacketID,
    SpawnRequest = "SpawnRequest" :: PacketID,
    ReportPlayerPosition = "ReportPlayerPosition" :: PacketID,
}

table.freeze(PacketIDs)
return PacketIDs
