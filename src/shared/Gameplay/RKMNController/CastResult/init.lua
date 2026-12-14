--!strict
local CastResult = {}
CastResult.__index = CastResult

local CastVolume = require(script.Parent.CastVolume)

export type CastVolume = CastVolume.CastVolume

type CastResultData = {
    Success: boolean,
    CastVolume: CastVolume
}

type CastResultPrototype = typeof(CastResult)

export type CastResult = typeof(setmetatable(
    {} :: CastResultData,
    {} :: CastResultPrototype
))

function CastResult.new(success: boolean, castVolume: CastVolume): CastResult
    local data = {
        Success = success,
        CastVolume = castVolume,
    } :: CastResultData

    local self = setmetatable(data, CastResult)

    return self
end

function CastResult.fromRaycast(success: boolean, origin: Vector3, direction: Vector3): CastResult
    local castVolume: CastVolume = CastVolume.fromRaycast(origin, direction)
    return CastResult.new(success, castVolume)
end

function CastResult.fromBlockcast(success: boolean, origin: CFrame, size: Vector3, direction: Vector3): CastResult
    local castVolume: CastVolume = CastVolume.fromBlockcast(origin, size, direction)
    return CastResult.new(success, castVolume)
end

function CastResult.Destroy(self: CastResult): ()
    self.CastVolume = nil :: any
    setmetatable(self :: any, nil)
    table.freeze(self)
end


table.freeze(CastResult)

return CastResult