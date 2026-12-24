--!strict
local BoxSpecification = {}

const LINE_WIDTH = 0.2
const LINE_HEIGHT = 500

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

function BoxSpecification.verticalLine(xCoordinate: number, color: Color3, transparency: number): BoxSpecification
	local center = Vector2.new(xCoordinate, 0)
	local size = Vector2.new(LINE_WIDTH, LINE_HEIGHT)

	return BoxSpecification.new(center, size, color, transparency)
end

return BoxSpecification
