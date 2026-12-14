--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local HealthBar = require(ReplicatedStorage.Gameplay.Player.HealthBar)

const MAX_HEALTH = 4
const DAMAGED_HEALTH = 1

describe("HealthBar", function()
	local parent
	local healthBar

	beforeEach(function()
		parent = Instance.new("Folder")
		healthBar = HealthBar.new(parent, MAX_HEALTH)
	end)

	afterEach(function()
		parent:Destroy()
	end)

	local function segment(index)
		return parent.HealthBar.Background[`Segment{index}`]
	end

	local function shownSegmentCount()
		local count = 0
		for index = 1, MAX_HEALTH do
			if segment(index).Visible then
				count += 1
			end
		end
		return count
	end

	it("should have one segment per point of health", function()
		expect(#parent.HealthBar.Background:GetChildren()).toBe(MAX_HEALTH)
	end)

	it("should show as many segments as there is health", function()
		healthBar:ShowHealth(DAMAGED_HEALTH)

		expect(shownSegmentCount()).toBe(DAMAGED_HEALTH)
	end)

	it("should empty from the top", function()
		healthBar:ShowHealth(DAMAGED_HEALTH)

		expect(segment(1).Visible).toBe(true)
		expect(segment(1).Position.Y.Scale).toBeGreaterThan(segment(MAX_HEALTH).Position.Y.Scale)
	end)

	it("should fill again", function()
		healthBar:ShowHealth(DAMAGED_HEALTH)

		healthBar:ShowHealth(MAX_HEALTH)

		expect(shownSegmentCount()).toBe(MAX_HEALTH)
	end)

	it("should remove itself from the screen when destroyed", function()
		healthBar:Destroy()

		expect(parent:FindFirstChild("HealthBar")).toBeNil()
	end)
end)
