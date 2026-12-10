--!strict
local ScreenPauser = {}
ScreenPauser.__index = ScreenPauser

type Connection = { Disconnect: (self: any) -> () }
type Screen = {
	IsOpen: (self: any) -> boolean,
	IsOpenChanged: { Connect: (self: any, callback: (isOpen: boolean) -> ()) -> Connection },
}
type PauseRequester = {
	IsPaused: (self: any) -> boolean,
	RequestPaused: (self: any, isPaused: boolean) -> (),
}
type Defer = (callback: () -> ()) -> ()

type ScreenPauserData = {
	_screens: { Screen },
	_pauseRequester: PauseRequester,
	_defer: Defer,
	_connections: { Connection },
	_hasPaused: boolean,
	_isRefreshQueued: boolean,
	_isDestroyed: boolean,
}

type ScreenPauserPrototype = typeof(ScreenPauser)

export type ScreenPauser = typeof(setmetatable(
	{} :: ScreenPauserData,
	{} :: ScreenPauserPrototype
))

function ScreenPauser.new(screens: { Screen }, pauseRequester: PauseRequester, defer: Defer): ScreenPauser
	local data: ScreenPauserData = {
		_screens = screens,
		_pauseRequester = pauseRequester,
		_defer = defer,
		_connections = {},
		_hasPaused = false,
		_isRefreshQueued = false,
		_isDestroyed = false,
	}

	local self = setmetatable(data, ScreenPauser)
	self:_listenToScreens()

	return self
end

function ScreenPauser._listenToScreens(self: ScreenPauser): ()
	for _, screen in self._screens do
		table.insert(self._connections, screen.IsOpenChanged:Connect(function()
			self:_queueRefresh()
		end))
	end
end

-- Switching screens closes one and opens another in the same frame, so only the settled state is acted on.
function ScreenPauser._queueRefresh(self: ScreenPauser): ()
	if self._isRefreshQueued then
		return
	end

	self._isRefreshQueued = true
	self._defer(function()
		self._isRefreshQueued = false
		self:_refresh()
	end)
end

function ScreenPauser._isAnyScreenOpen(self: ScreenPauser): boolean
	for _, screen in self._screens do
		if screen:IsOpen() then
			return true
		end
	end
	return false
end

function ScreenPauser._refresh(self: ScreenPauser): ()
	if self._isDestroyed then
		return
	end

	local isAnyScreenOpen = self:_isAnyScreenOpen()
	local shouldPause = isAnyScreenOpen and not self._pauseRequester:IsPaused()
	local shouldResume = not isAnyScreenOpen and self._hasPaused

	if shouldPause then
		self._hasPaused = true
		self._pauseRequester:RequestPaused(true)
	elseif shouldResume then
		self._hasPaused = false
		self._pauseRequester:RequestPaused(false)
	end
end

-- A pause this started must not outlive it, or the game stays frozen with nothing left to resume it.
function ScreenPauser.Destroy(self: ScreenPauser): ()
	self._isDestroyed = true

	if self._hasPaused then
		self._hasPaused = false
		self._pauseRequester:RequestPaused(false)
	end

	for _, connection in self._connections do
		connection:Disconnect()
	end

	table.clear(self._connections)
	setmetatable(self :: any, nil)
end

return ScreenPauser
