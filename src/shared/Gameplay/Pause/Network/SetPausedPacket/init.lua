--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)

local SetPausedPacket = Packet(PacketIDs.SetPaused, Packet.Boolean8):Response(Packet.Boolean8)

return SetPausedPacket
