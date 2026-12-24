--!strict
local CastResult = {}
CastResult.__index = CastResult

local CastBounds = require(script.Parent.CastBounds)

export type CastBounds = CastBounds.CastBounds

type CastResultData = {
    Success: boolean,
    CastBounds: CastBounds
}

type CastResultPrototype = typeof(CastResult)

export type CastResult = typeof(setmetatable(
    {} :: CastResultData,
    {} :: CastResultPrototype
))

function CastResult.new(success: boolean, castBounds: CastBounds): CastResult
    local data = {
        Success = success,
        CastBounds = castBounds,
    } :: CastResultData

    local self = setmetatable(data, CastResult)

    return self
end

function CastResult.fromRaycast(success: boolean, origin: Vector3, direction: Vector3): CastResult
    local castBounds: CastBounds = CastBounds.fromRaycast(origin, direction)
    return CastResult.new(success, castBounds)
end

function CastResult.fromBlockcast(success: boolean, origin: CFrame, size: Vector3, direction: Vector3): CastResult
    local castBounds: CastBounds = CastBounds.fromBlockcast(origin, size, direction)
    return CastResult.new(success, castBounds)
end

function CastResult.Destroy(self: CastResult): ()
    self.CastBounds = nil :: any
    setmetatable(self :: any, nil)
    table.freeze(self)
end


table.freeze(CastResult)

return CastResult