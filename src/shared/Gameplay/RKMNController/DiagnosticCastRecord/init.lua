--!strict
local DiagnosticCastRecord = {}
DiagnosticCastRecord.__index = DiagnosticCastRecord

local CastVolume = require(script.Parent.CastVolume)

export type CastVolume = CastVolume.CastVolume

type DiagnosticCastRecordData = {
    Success: boolean,
    CastVolume: CastVolume
}

type DiagnosticCastRecordPrototype = typeof(DiagnosticCastRecord)

export type DiagnosticCastRecord = typeof(setmetatable(
    {} :: DiagnosticCastRecordData,
    {} :: DiagnosticCastRecordPrototype
))

function DiagnosticCastRecord.new(success: boolean, castVolume: CastVolume): DiagnosticCastRecord
    local data = {
        Success = success,
        CastVolume = castVolume,
    } :: DiagnosticCastRecordData

    local self = setmetatable(data, DiagnosticCastRecord)

    return self
end

function DiagnosticCastRecord.fromRaycast(success: boolean, origin: Vector3, direction: Vector3): DiagnosticCastRecord
    local castVolume: CastVolume = CastVolume.fromRaycast(origin, direction)
    return DiagnosticCastRecord.new(success, castVolume)
end

function DiagnosticCastRecord.fromBlockcast(success: boolean, origin: CFrame, size: Vector3, direction: Vector3): DiagnosticCastRecord
    local castVolume: CastVolume = CastVolume.fromBlockcast(origin, size, direction)
    return DiagnosticCastRecord.new(success, castVolume)
end

function DiagnosticCastRecord.Destroy(self: DiagnosticCastRecord): ()
    self.CastVolume = nil :: any
    setmetatable(self :: any, nil)
    table.freeze(self)
end


table.freeze(DiagnosticCastRecord)

return DiagnosticCastRecord