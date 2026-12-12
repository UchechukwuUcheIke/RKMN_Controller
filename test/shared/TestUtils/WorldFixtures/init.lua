--!strict
local WorldFixtures = {}

local FLOOR_SIZE = Vector3.new(20, 1, 20)
local WALL_SIZE = Vector3.new(1, 10, 10)
local SLAB_SIZE = Vector3.new(20, 1, 20)

local CHARACTER_ROOT_SIZE = Vector3.new(2, 2, 1)

type World = {
    SpawnPart: (any, {[string]: any}) -> BasePart,
    SpawnInstance: (any, string, {[string]: any}?) -> Instance,
}

function WorldFixtures.spawnCharacter(world: World): Model
    local characterModel = world:SpawnInstance("Model") :: Model

    local rootPart = world:SpawnPart({ Size = CHARACTER_ROOT_SIZE })
    rootPart.Name = "HumanoidRootPart"
    rootPart.Parent = characterModel
    characterModel.PrimaryPart = rootPart

    local humanoid = world:SpawnInstance("Humanoid")
    humanoid.Parent = characterModel

    return characterModel
end

function WorldFixtures.spawnFloorWithTopSurfaceAtY(world: World, topY: number): BasePart
    return world:SpawnPart({
        Size = FLOOR_SIZE,
        Position = Vector3.new(0, topY - FLOOR_SIZE.Y / 2, 0),
    })
end

function WorldFixtures.spawnWallWithNearFaceAtX(world: World, faceX: number): BasePart
    local side = if faceX >= 0 then 1 else -1
    return world:SpawnPart({
        Size = WALL_SIZE,
        Position = Vector3.new(faceX + side * WALL_SIZE.X / 2, 0, 0),
    })
end

function WorldFixtures.spawnSlab(world: World, surfacePoint: Vector3, angleDegrees: number): BasePart
    local angle = math.rad(angleDegrees)
    local normal = Vector3.new(-math.sin(angle), math.cos(angle), 0)
    local center = surfacePoint - normal * (SLAB_SIZE.Y / 2)

    return world:SpawnPart({
        Size = SLAB_SIZE,
        CFrame = CFrame.new(center) * CFrame.Angles(0, 0, angle),
    })
end

return WorldFixtures
