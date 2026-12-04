--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Packet)
local PacketIDs = require(ReplicatedStorage.PacketIDs)

local ShotHitPacket = Packet(PacketIDs.ShotHit, Packet.NumberU32, Packet.NumberS32)

return ShotHitPacket
