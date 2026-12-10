--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local Components = ReplicatedStorage.Core.UserInterface.Components
local AppBar = require(Components.AppBar)
local Button = require(Components.Button)
local Panel = require(Components.Panel)
local PanelTone = require(Components.PanelTone)

local MainMenuView = {}
MainMenuView.__index = MainMenuView

type Signal = typeof(Signal.new())
type AppBar = AppBar.AppBar
type Button = Button.Button
type Panel = Panel.Panel

export type MenuItem = {
	Id: string,
	Label: string,
}

type MainMenuViewData = {
	OnMenuButtonPressed: Signal,
	OnItemSelected: Signal,
	OnCloseRequested: Signal,
	_buttonGui: ScreenGui,
	_panelGui: ScreenGui,
	_menuButton: Button,
	_closeButton: Button,
	_appBar: AppBar,
	_panel: Panel,
	_content: Frame,
	_itemButtons: { Button },
}

type MainMenuViewPrototype = typeof(MainMenuView)

export type MainMenuView = typeof(setmetatable(
	{} :: MainMenuViewData,
	{} :: MainMenuViewPrototype
))

local PANEL_DISPLAY_ORDER = 10
local PANEL_WIDTH = 320
local PANEL_PADDING = 16
local ELEMENT_SPACING = 8
local APP_BAR_HEIGHT = 44
local ITEM_HEIGHT = 40
local MENU_BUTTON_SIZE = UDim2.fromOffset(90, 32)
local SCREEN_MARGIN = 12
local MENU_BUTTON_TRANSPARENCY = 0.35

local function createScreenGui(parent: Instance, name: string, displayOrder: number): ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = displayOrder
	screenGui.Parent = parent
	return screenGui
end

local function createMenuButton(screenGui: ScreenGui): Button
	local button = Button.new({
		Name = "Menu",
		Text = "Menu",
		Size = MENU_BUTTON_SIZE,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -SCREEN_MARGIN, 0, SCREEN_MARGIN),
	})
	button:GetGuiObject().BackgroundTransparency = MENU_BUTTON_TRANSPARENCY
	button:MountTo(screenGui)
	return button
end

local function computePanelHeight(itemCount: number): number
	local itemsHeight = itemCount * (ITEM_HEIGHT + ELEMENT_SPACING)
	return PANEL_PADDING * 2 + APP_BAR_HEIGHT + itemsHeight
end

local function createPanel(screenGui: ScreenGui, itemCount: number): Panel
	local panel = Panel.new({
		Name = "Window",
		Tone = PanelTone.Window,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(PANEL_WIDTH, computePanelHeight(itemCount)),
		Visible = false,
	})
	panel:MountTo(screenGui)
	return panel
end

local function createContent(panel: Panel): Frame
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	panel:AddChild(content)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, PANEL_PADDING)
	padding.PaddingRight = UDim.new(0, PANEL_PADDING)
	padding.PaddingTop = UDim.new(0, PANEL_PADDING)
	padding.PaddingBottom = UDim.new(0, PANEL_PADDING)
	padding.Parent = content

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, ELEMENT_SPACING)
	layout.Parent = content

	return content
end

function MainMenuView.new(parent: Instance, items: { MenuItem }): MainMenuView
	local buttonGui = createScreenGui(parent, "MenuButton", 0)
	local panelGui = createScreenGui(parent, "MainMenu", PANEL_DISPLAY_ORDER)
	local panel = createPanel(panelGui, #items)

	local data: MainMenuViewData = {
		OnMenuButtonPressed = Signal.new(),
		OnItemSelected = Signal.new(),
		OnCloseRequested = Signal.new(),
		_buttonGui = buttonGui,
		_panelGui = panelGui,
		_menuButton = createMenuButton(buttonGui),
		_closeButton = Button.new({ Name = "Close", Text = "Close", Size = UDim2.fromOffset(80, 32) }),
		_appBar = AppBar.new({ Name = "AppBar", Title = "Menu", LayoutOrder = 0 }),
		_panel = panel,
		_content = createContent(panel),
		_itemButtons = {},
	}

	local self = setmetatable(data, MainMenuView)
	self:_buildItems(items)
	self:_forwardInput()

	return self
end

function MainMenuView._buildItems(self: MainMenuView, items: { MenuItem }): ()
	self._appBar:AddAction(self._closeButton:GetGuiObject())
	self._appBar:MountTo(self._content)

	for index, item in items do
		local button = Button.new({
			Name = item.Id,
			Text = item.Label,
			Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
			LayoutOrder = index,
		})
		button:MountTo(self._content)
		button.Activated:Connect(function()
			self.OnItemSelected:Fire(item.Id)
		end)
		table.insert(self._itemButtons, button)
	end
end

function MainMenuView._forwardInput(self: MainMenuView): ()
	self._menuButton.Activated:Connect(function()
		self.OnMenuButtonPressed:Fire()
	end)
	self._closeButton.Activated:Connect(function()
		self.OnCloseRequested:Fire()
	end)
end

function MainMenuView.SetMenuButtonVisible(self: MainMenuView, isVisible: boolean): ()
	self._buttonGui.Enabled = isVisible
end

function MainMenuView.SetPanelVisible(self: MainMenuView, isVisible: boolean): ()
	self._panel:SetVisible(isVisible)
end

function MainMenuView.Destroy(self: MainMenuView): ()
	for _, button in self._itemButtons do
		button:Destroy()
	end

	table.clear(self._itemButtons)
	self._closeButton:Destroy()
	self._menuButton:Destroy()
	self._appBar:Destroy()
	self.OnMenuButtonPressed:DisconnectAll()
	self.OnItemSelected:DisconnectAll()
	self.OnCloseRequested:DisconnectAll()
	self._panel:Destroy()
	self._panelGui:Destroy()
	self._buttonGui:Destroy()
	setmetatable(self :: any, nil)
end

return MainMenuView
