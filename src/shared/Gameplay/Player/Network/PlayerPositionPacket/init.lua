--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)

local PlayerPositionPacket = Packet(PacketIDs.ReportPlayerPosition, Packet.Vector3F32, Packet.Boolean8)

return PlayerPositionPacket
