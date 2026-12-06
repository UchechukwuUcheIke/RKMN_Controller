--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)

local ShotFiredPacket = Packet(PacketIDs.ShotFired, Packet.NumberU32, Packet.Vector2F32, Packet.Boolean8)

return ShotFiredPacket
