--!strict
const BAR_POSITION = UDim2.new(0, 16, 0.12, 0)
const BAR_SIZE = UDim2.fromScale(0.035, 0.38)
const SEGMENT_GAP_PIXELS = 1
const BACKGROUND_COLOR = Color3.fromRGB(20, 20, 30)
const SEGMENT_COLOR = Color3.fromRGB(255, 230, 120)

-- NOTE: temporary health bar with placeholder frames, to be replaced.
local HealthBar = {}
HealthBar.__index = HealthBar


-- NOTE: Temporary healthbar

type HealthBarData = {
	_screenGui: ScreenGui,
	_segments: { Frame },
}

type HealthBarPrototype = typeof(HealthBar)

export type HealthBar = typeof(setmetatable(
	{} :: HealthBarData,
	{} :: HealthBarPrototype
))

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "HealthBar"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = parent

	return screenGui
end

local function createBackground(screenGui: ScreenGui): Frame
	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Position = BAR_POSITION
	background.Size = BAR_SIZE
	background.SizeConstraint = Enum.SizeConstraint.RelativeYY
	background.BackgroundColor3 = BACKGROUND_COLOR
	background.BorderSizePixel = 2
	background.Parent = screenGui

	return background
end

local function createSegment(background: Frame, index: number, segmentCount: number): Frame
	local segment = Instance.new("Frame")
	segment.Name = `Segment{index}`
	segment.Position = UDim2.fromScale(0, 1 - index / segmentCount)
	segment.Size = UDim2.new(1, 0, 1 / segmentCount, -SEGMENT_GAP_PIXELS)
	segment.BackgroundColor3 = SEGMENT_COLOR
	segment.BorderSizePixel = 0
	segment.Parent = background

	return segment
end

function HealthBar.new(parent: Instance, maxHealth: number): HealthBar
	local screenGui = createScreenGui(parent)
	local background = createBackground(screenGui)

	local segments = {}
	for index = 1, maxHealth do
		segments[index] = createSegment(background, index, maxHealth)
	end

	local data: HealthBarData = {
		_screenGui = screenGui,
		_segments = segments,
	}

	return setmetatable(data, HealthBar)
end

function HealthBar.ShowHealth(self: HealthBar, health: number): ()
	for index, segment in self._segments do
		segment.Visible = index <= health
	end
end

function HealthBar.Destroy(self: HealthBar): ()
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return HealthBar
