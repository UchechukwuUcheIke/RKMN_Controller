--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local MainMenuView = require(ReplicatedStorage.Gameplay.Menu.MainMenuView)

local MainMenuPresenter = {}
MainMenuPresenter.__index = MainMenuPresenter

type Signal = typeof(Signal.new())
type Connection = { Disconnect: (self: any) -> () }
type MainMenuView = MainMenuView.MainMenuView
type PlayerInput = { SuspendGameplayInput: (self: any) -> (), ResumeGameplayInput: (self: any) -> () }

export type MenuEntry = {
	Id: string,
	Label: string,
	Open: () -> (),
}

export type MainMenuPresenterDependencies = {
	View: MainMenuView,
	PlayerInput: PlayerInput,
	Entries: { MenuEntry },
}

type MainMenuPresenterData = {
	IsOpenChanged: Signal,
	_view: MainMenuView,
	_playerInput: PlayerInput,
	_opensById: { [string]: () -> () },
	_connections: { Connection },
	_isOpen: boolean,
	_isOpenAllowed: boolean,
}

type MainMenuPresenterPrototype = typeof(MainMenuPresenter)

export type MainMenuPresenter = typeof(setmetatable(
	{} :: MainMenuPresenterData,
	{} :: MainMenuPresenterPrototype
))

local function indexOpensById(entries: { MenuEntry }): { [string]: () -> () }
	local opensById = {}
	for _, entry in entries do
		opensById[entry.Id] = entry.Open
	end
	return opensById
end

function MainMenuPresenter.new(dependencies: MainMenuPresenterDependencies): MainMenuPresenter
	local data: MainMenuPresenterData = {
		IsOpenChanged = Signal.new(),
		_view = dependencies.View,
		_playerInput = dependencies.PlayerInput,
		_opensById = indexOpensById(dependencies.Entries),
		_connections = {},
		_isOpen = false,
		_isOpenAllowed = true,
	}

	local self = setmetatable(data, MainMenuPresenter)
	self:_bindConnections()

	return self
end

function MainMenuPresenter._bindConnections(self: MainMenuPresenter): ()
	local view = self._view
	table.insert(self._connections, view.OnMenuButtonPressed:Connect(function()
		self:Open()
	end))
	table.insert(self._connections, view.OnCloseRequested:Connect(function()
		self:Close()
	end))
	table.insert(self._connections, view.OnItemSelected:Connect(function(itemId: string)
		self:_handleItemSelected(itemId)
	end))
end

-- The menu closes first so the mediator lets the chosen screen open.
function MainMenuPresenter._handleItemSelected(self: MainMenuPresenter, itemId: string): ()
	local openItem = self._opensById[itemId]
	assert(openItem, "Unknown menu item: " .. itemId)

	self:Close()
	openItem()
end

function MainMenuPresenter.IsOpen(self: MainMenuPresenter): boolean
	return self._isOpen
end

function MainMenuPresenter.SetOpenAllowed(self: MainMenuPresenter, isAllowed: boolean): ()
	self._isOpenAllowed = isAllowed
end

function MainMenuPresenter.SetEntryVisible(self: MainMenuPresenter, isVisible: boolean): ()
	self._view:SetMenuButtonVisible(isVisible)
end

function MainMenuPresenter.Open(self: MainMenuPresenter): ()
	if self._isOpen or not self._isOpenAllowed then
		return
	end

	self._isOpen = true
	self._playerInput:SuspendGameplayInput()
	self._view:SetPanelVisible(true)
	self.IsOpenChanged:Fire(true)
end

function MainMenuPresenter.Close(self: MainMenuPresenter): ()
	if not self._isOpen then
		return
	end

	self._isOpen = false
	self._view:SetPanelVisible(false)
	self._playerInput:ResumeGameplayInput()
	self.IsOpenChanged:Fire(false)
end

function MainMenuPresenter.Destroy(self: MainMenuPresenter): ()
	self:Close()

	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
	self.IsOpenChanged:DisconnectAll()
	self._view:Destroy()
	setmetatable(self :: any, nil)
end

return MainMenuPresenter
