--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local MainMenuView = require(ReplicatedStorage.Gameplay.Menu.MainMenuView)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local ITEMS = {
	{ Id = "Controls", Label = "Controls" },
	{ Id = "Settings", Label = "Settings" },
}

local function makeView()
	local parent = Instance.new("Folder")
	local view = MainMenuView.new(parent, ITEMS)
	return view, parent
end

describe("MainMenuView", function()
	it("starts with the panel hidden and the menu button shown", function()
		local _, parent = makeView()

		expect(parent.MainMenu.Window.Visible).toBe(false)
		expect(parent.MenuButton.Enabled).toBe(true)
	end)

	it("shows and hides the panel and the menu button", function()
		local view, parent = makeView()

		view:SetPanelVisible(true)
		view:SetMenuButtonVisible(false)

		expect(parent.MainMenu.Window.Visible).toBe(true)
		expect(parent.MenuButton.Enabled).toBe(false)
	end)

	it("makes one button per item, in order", function()
		local _, parent = makeView()
		local content = parent.MainMenu.Window.Content

		expect(content.Controls.Text).toBe("Controls")
		expect(content.Settings.Text).toBe("Settings")
		expect(content.Controls.LayoutOrder < content.Settings.LayoutOrder).toBe(true)
	end)

	it("fires signals for the menu button, items and close", function()
		local view, parent = makeView()
		local pressed, closed = 0, 0
		local selected = {}
		view.OnMenuButtonPressed:Connect(function()
			pressed += 1
		end)
		view.OnCloseRequested:Connect(function()
			closed += 1
		end)
		view.OnItemSelected:Connect(function(id)
			table.insert(selected, id)
		end)

		parent.MenuButton.Menu:Activate()
		parent.MainMenu.Window:FindFirstChild("Close", true):Activate()
		parent.MainMenu.Window.Content.Settings:Activate()

		expect(pressed).toBe(1)
		expect(closed).toBe(1)
		expect(selected).toEqual({ "Settings" })
	end)

	it("removes its screens when destroyed", function()
		local view, parent = makeView()

		view:Destroy()

		expect(parent:FindFirstChild("MainMenu")).toBeNil()
		expect(parent:FindFirstChild("MenuButton")).toBeNil()
	end)
end)
