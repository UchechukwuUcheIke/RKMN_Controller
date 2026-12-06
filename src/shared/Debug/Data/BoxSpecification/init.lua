--!strict
local BoxSpecification = {}

export type BoxSpecification = {
	Center: Vector2,
	Size: Vector2,
	Color: Color3,
	Transparency: number,
}

function BoxSpecification.new(center: Vector2, size: Vector2, color: Color3, transparency: number): BoxSpecification
	return {
		Center = center,
		Size = size,
		Color = color,
		Transparency = transparency,
	}
end

return BoxSpecification
