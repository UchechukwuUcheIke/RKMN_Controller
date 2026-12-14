--!strict
const DISPLAY_ORDER = math.huge

local ScreenFade = {}
ScreenFade.__index = ScreenFade

type ScreenFadeData = {
	_screenGui: ScreenGui,
	_cover: Frame,
	_opacity: number,
	_targetOpacity: number,
	_opacityPerSecond: number,
	_delaySeconds: number,
}

type ScreenFadePrototype = typeof(ScreenFade)

export type ScreenFade = typeof(setmetatable(
	{} :: ScreenFadeData,
	{} :: ScreenFadePrototype
))

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ScreenFade"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = DISPLAY_ORDER
	screenGui.Parent = parent

	return screenGui
end

local function createCover(screenGui: ScreenGui): Frame
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BackgroundTransparency = 1
	cover.BorderSizePixel = 0
	cover.Parent = screenGui

	return cover
end

function ScreenFade.new(parent: Instance): ScreenFade
	local screenGui = createScreenGui(parent)

	local data: ScreenFadeData = {
		_screenGui = screenGui,
		_cover = createCover(screenGui),
		_opacity = 0,
		_targetOpacity = 0,
		_opacityPerSecond = 0,
		_delaySeconds = 0,
	}

	return setmetatable(data, ScreenFade)
end

function ScreenFade._startFade(self: ScreenFade, targetOpacity: number, fadeSeconds: number, delaySeconds: number): ()
	self._targetOpacity = targetOpacity
	self._opacityPerSecond = 1 / fadeSeconds
	self._delaySeconds = delaySeconds
end

function ScreenFade.FadeToBlackAfter(self: ScreenFade, delaySeconds: number, fadeSeconds: number): ()
	self:_startFade(1, fadeSeconds, delaySeconds)
end

function ScreenFade.FadeBackIn(self: ScreenFade, fadeSeconds: number): ()
	self:_startFade(0, fadeSeconds, 0)
end

function ScreenFade._moveTowardTarget(self: ScreenFade, dt: number): ()
	local change = self._opacityPerSecond * dt
	local remaining = self._targetOpacity - self._opacity
	self._opacity += math.clamp(remaining, -change, change)
	self._cover.BackgroundTransparency = 1 - self._opacity
end

function ScreenFade.Step(self: ScreenFade, dt: number): ()
	if self._delaySeconds > 0 then
		self._delaySeconds -= dt
		return
	end

	self:_moveTowardTarget(dt)
end

function ScreenFade.Destroy(self: ScreenFade): ()
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return ScreenFade
