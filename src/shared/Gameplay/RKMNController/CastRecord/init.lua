--!strict
local CastRecord = {}
CastRecord.__index = CastRecord

local CastVolume = require(script.Parent.CastVolume)

export type CastVolume = CastVolume.CastVolume

type CastRecordData = {
    Success: boolean,
    CastVolume: CastVolume
}

type CastRecordPrototype = typeof(CastRecord)

export type CastRecord = typeof(setmetatable(
    {} :: CastRecordData,
    {} :: CastRecordPrototype
))

function CastRecord.new(success: boolean, castVolume: CastVolume): CastRecord
    local data = {
        Success = success,
        CastVolume = castVolume,
    } :: CastRecordData

    local self = setmetatable(data, CastRecord)

    return self
end

function CastRecord.fromRaycast(success: boolean, origin: Vector3, direction: Vector3): CastRecord
    local castVolume: CastVolume = CastVolume.fromRaycast(origin, direction)
    return CastRecord.new(success, castVolume)
end

function CastRecord.fromBlockcast(success: boolean, origin: CFrame, size: Vector3, direction: Vector3): CastRecord
    local castVolume: CastVolume = CastVolume.fromBlockcast(origin, size, direction)
    return CastRecord.new(success, castVolume)
end

function CastRecord.Destroy(self: CastRecord): ()
    self.CastVolume = nil :: any
    setmetatable(self :: any, nil)
    table.freeze(self)
end


table.freeze(CastRecord)

return CastRecord