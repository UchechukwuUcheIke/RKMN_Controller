--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)
local BugReportSubmitStatus = require(ReplicatedStorage.Telemetry.BugReport.BugReportSubmitStatus)

local BugReportPacket = Packet(PacketIDs.SubmitBugReport, {
    Description = Packet.StringLong,
    Platform = Packet.String,
    InputDevice = Packet.String,
    InputLog = { {
        Action = Packet.String,
        Phase = Packet.String,
        SecondsAgo = Packet.NumberF32,
    } },
}):Response(Packet.String)

BugReportPacket.ResponseTimeoutValue = BugReportSubmitStatus.Failed

return BugReportPacket
