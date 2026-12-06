--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)

local ShotHitPacket = Packet(PacketIDs.ShotHit, Packet.NumberU32, Packet.NumberS32)

return ShotHitPacket
