--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)

type Bounds = Bounds.Bounds

local PartBounds = {}

local function extentAlong(part: BasePart, worldAxis: Vector3): number
	local cframe = part.CFrame
	local size = part.Size

	return math.abs(cframe.RightVector:Dot(worldAxis)) * size.X
		+ math.abs(cframe.UpVector:Dot(worldAxis)) * size.Y
		+ math.abs(cframe.LookVector:Dot(worldAxis)) * size.Z
end

function PartBounds.calculateFromPart(part: BasePart): Bounds
	local center = Vector2.new(part.Position.X, part.Position.Y)
	local size = Vector2.new(extentAlong(part, Vector3.xAxis), extentAlong(part, Vector3.yAxis))

	return Bounds.new(center, size)
end

return PartBounds
