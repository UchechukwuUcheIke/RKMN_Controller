--!strict
local CastVolume = {}

local RAYCAST_VOLUME_THICKNESS = 0.5

export type CastVolume = {
    Size: Vector3,
    CFrame: CFrame,
}

function CastVolume.new(size: Vector3, cframe: CFrame): CastVolume
    return {
        Size = size,
        CFrame = cframe,
    }
end

function CastVolume.fromRaycast(origin: Vector3, direction: Vector3): CastVolume
    local endPosition: Vector3 = origin + direction
    local distance = direction.Magnitude
    local size: Vector3 = Vector3.new(RAYCAST_VOLUME_THICKNESS, RAYCAST_VOLUME_THICKNESS, distance)
    local cframe: CFrame = CFrame.lookAt(origin, endPosition) * CFrame.new(0, 0, -distance / 2)

    return CastVolume.new(size, cframe)
end

function CastVolume.fromBlockcast(origin: CFrame, size: Vector3, direction: Vector3): CastVolume
    local localDirection = origin:VectorToObjectSpace(direction)
    local sweptSize = size + Vector3.new(
        math.abs(localDirection.X),
        math.abs(localDirection.Y),
        math.abs(localDirection.Z)
    )

    return CastVolume.new(sweptSize, origin + direction / 2)
end

table.freeze(CastVolume)

return CastVolume
