--!strict
-- One above ScreenFade, so the message shows over the black screen.
const DISPLAY_ORDER = 1001
const TEXT = "GAME OVER"
const TEXT_SIZE = 48

local GameOverMessage = {}
GameOverMessage.__index = GameOverMessage

type GameOverMessageData = {
	_screenGui: ScreenGui,
}

type GameOverMessagePrototype = typeof(GameOverMessage)

export type GameOverMessage = typeof(setmetatable(
	{} :: GameOverMessageData,
	{} :: GameOverMessagePrototype
))

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "GameOverMessage"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = DISPLAY_ORDER
	screenGui.Enabled = false
	screenGui.Parent = parent

	return screenGui
end

local function createLabel(screenGui: ScreenGui): ()
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Arcade
	label.Text = TEXT
	label.TextSize = TEXT_SIZE
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = screenGui
end

function GameOverMessage.new(parent: Instance): GameOverMessage
	local screenGui = createScreenGui(parent)
	createLabel(screenGui)

	local data: GameOverMessageData = {
		_screenGui = screenGui,
	}

	return setmetatable(data, GameOverMessage)
end

function GameOverMessage.Show(self: GameOverMessage): ()
	self._screenGui.Enabled = true
end

function GameOverMessage.Hide(self: GameOverMessage): ()
	self._screenGui.Enabled = false
end

function GameOverMessage.Destroy(self: GameOverMessage): ()
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return GameOverMessage
