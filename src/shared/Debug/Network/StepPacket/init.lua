--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packet = require(ReplicatedStorage.Core.Packet)
local PacketIDs = require(ReplicatedStorage.Core.PacketIDs)

local StepPacket = Packet(PacketIDs.Step):Response(Packet.Boolean8)

return StepPacket
