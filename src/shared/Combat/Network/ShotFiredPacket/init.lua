--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Packet)
local PacketIDs = require(ReplicatedStorage.PacketIDs)

local ShotFiredPacket = Packet(PacketIDs.ShotFired, Packet.NumberU32, Packet.Vector2F32, Packet.Boolean8)

return ShotFiredPacket
