--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local MainMenuPresenter = require(ReplicatedStorage.Gameplay.Menu.MainMenuPresenter)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local function makePresenter()
	local log = {}
	local view = {
		OnMenuButtonPressed = Signal.new(),
		OnItemSelected = Signal.new(),
		OnCloseRequested = Signal.new(),
		SetPanelVisible = function(_, isVisible)
			table.insert(log, "panel " .. tostring(isVisible))
		end,
		SetMenuButtonVisible = function(_, isVisible)
			table.insert(log, "button " .. tostring(isVisible))
		end,
		Destroy = function()
			table.insert(log, "destroy view")
		end,
	}
	local playerInput = {
		SuspendGameplayInput = function()
			table.insert(log, "suspend")
		end,
		ResumeGameplayInput = function()
			table.insert(log, "resume")
		end,
	}
	local presenter = MainMenuPresenter.new({
		View = view,
		PlayerInput = playerInput,
		Entries = {
			{
				Id = "Settings",
				Label = "Settings",
				Open = function()
					table.insert(log, "open settings")
				end,
			},
		},
	})

	return presenter, view, log
end

describe("MainMenuPresenter", function()
	it("opens from the menu button and suspends gameplay input", function()
		local presenter, view, log = makePresenter()

		view.OnMenuButtonPressed:Fire()

		expect(presenter:IsOpen()).toBe(true)
		expect(log).toEqual({ "suspend", "panel true" })
	end)

	it("closes from the close request and resumes input", function()
		local presenter, view, log = makePresenter()
		presenter:Open()

		view.OnCloseRequested:Fire()

		expect(presenter:IsOpen()).toBe(false)
		expect(log).toEqual({ "suspend", "panel true", "panel false", "resume" })
	end)

	it("refuses to open while another screen is open", function()
		local presenter = makePresenter()
		presenter:SetOpenAllowed(false)

		presenter:Open()

		expect(presenter:IsOpen()).toBe(false)
	end)

	it("closes before opening the chosen screen", function()
		local presenter, view, log = makePresenter()
		presenter:Open()

		view.OnItemSelected:Fire("Settings")

		expect(presenter:IsOpen()).toBe(false)
		expect(log[#log]).toBe("open settings")
		expect(log[#log - 1]).toBe("resume")
	end)

	it("shows the menu button only while the mediator says entry is free", function()
		local presenter, _, log = makePresenter()

		presenter:SetEntryVisible(false)
		presenter:SetEntryVisible(true)

		expect(log).toEqual({ "button false", "button true" })
	end)

	it("closes and destroys its view when destroyed", function()
		local presenter, _, log = makePresenter()
		presenter:Open()

		presenter:Destroy()

		expect(log[#log]).toBe("destroy view")
		expect(presenter:IsOpen()).toBe(false)
	end)

	it("announces opening and closing", function()
		local presenter = makePresenter()
		local changes = {}
		presenter.IsOpenChanged:Connect(function(isOpen)
			table.insert(changes, isOpen)
		end)

		presenter:Open()
		presenter:Close()

		expect(changes).toEqual({ true, false })
	end)
end)
