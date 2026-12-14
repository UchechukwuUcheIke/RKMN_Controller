--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local Button = require(ReplicatedStorage.Core.UserInterface.Components.Button)

type Signal = typeof(Signal.new())
type Button = Button.Button

const DISPLAY_ORDER = 999
const TITLE = "RKMN"
const TITLE_SIZE = 64
const BUTTON_SIZE = UDim2.fromOffset(160, 44)

local StartScreen = {}
StartScreen.__index = StartScreen

type StartScreenData = {
	StartRequested: Signal,
	_screenGui: ScreenGui,
	_startButton: Button,
}

type StartScreenPrototype = typeof(StartScreen)

export type StartScreen = typeof(setmetatable(
	{} :: StartScreenData,
	{} :: StartScreenPrototype
))

local function createScreenGui(parent: Instance): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "StartScreen"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = DISPLAY_ORDER
	screenGui.Parent = parent

	return screenGui
end

local function createTitle(screenGui: ScreenGui): ()
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.fromScale(1, 0.5)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.Arcade
	title.Text = TITLE
	title.TextSize = TITLE_SIZE
	title.TextColor3 = Color3.new(1, 1, 1)
	title.ZIndex = 2
	title.Parent = screenGui
end

local function createBackdrop(screenGui: ScreenGui): ()
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BorderSizePixel = 0
	backdrop.Parent = screenGui
end

local function createStartButton(screenGui: ScreenGui): Button
	local button = Button.new({
		Name = "Start",
		Text = "Start",
		Size = BUTTON_SIZE,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.65),
	})
	button:GetGuiObject().ZIndex = 2
	button:MountTo(screenGui)

	return button
end

function StartScreen.new(parent: Instance): StartScreen
	local screenGui = createScreenGui(parent)
	createBackdrop(screenGui)
	createTitle(screenGui)

	local data: StartScreenData = {
		StartRequested = Signal.new(),
		_screenGui = screenGui,
		_startButton = createStartButton(screenGui),
	}

	local self = setmetatable(data, StartScreen)
	self._startButton.Activated:Connect(function()
		self.StartRequested:Fire()
	end)
	self:_selectStartButtonForGamepad()

	return self
end

function StartScreen._selectStartButtonForGamepad(self: StartScreen): ()
	if UserInputService.GamepadEnabled then
		GuiService.SelectedObject = self._startButton:GetGuiObject()
	end
end

function StartScreen.Hide(self: StartScreen): ()
	self._screenGui.Enabled = false

	if GuiService.SelectedObject == self._startButton:GetGuiObject() then
		GuiService.SelectedObject = nil
	end
end

function StartScreen.Destroy(self: StartScreen): ()
	self:Hide()
	self._startButton:Destroy()
	self.StartRequested:DisconnectAll()
	self._screenGui:Destroy()
	setmetatable(self :: any, nil)
end

return StartScreen
