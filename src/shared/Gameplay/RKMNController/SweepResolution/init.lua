local SweepResolution = {}
SweepResolution.__index = SweepResolution

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RKMNControllerFolder = ReplicatedStorage.Gameplay.RKMNController
local CastResult = require(RKMNControllerFolder.CastResult)
local SurfaceHits = require(RKMNControllerFolder.SurfaceHits)

type CastResult = CastResult.CastResult

type SurfaceHits = SurfaceHits.SurfaceHits

type SweepResolutionData = {
    CastResult: CastResult,
    SafeDelta: Vector3,
    SurfaceHits: SurfaceHits
}

type SweepResolutionPrototype = typeof(SweepResolution)

export type SweepResolution = typeof(setmetatable(
	{} :: SweepResolutionData,
    {} :: SweepResolutionPrototype))

function SweepResolution.new(castResult: CastResult?, safeDelta: Vector3?, surfaceHits: SurfaceHits?) : SweepResolution
    assert(castResult)

    local self = setmetatable({
        CastResult = castResult or CastResult.new(false, {Size = Vector3.zero, CFrame = CFrame.new()}),
	    SafeDelta = safeDelta or Vector3.zero,
        SurfaceHits = surfaceHits or SurfaceHits.new()
	    }, SweepResolution)

    return self
end

function SweepResolution.Destroy(self: SweepResolution): ()
    self.CastResult:Destroy()
    self.SurfaceHits:Destroy()
    setmetatable(self :: any, nil)
    table.freeze(self)
end

return SweepResolution