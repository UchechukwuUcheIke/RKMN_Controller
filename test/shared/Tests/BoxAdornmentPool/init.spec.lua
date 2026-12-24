--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local BoxAdornmentPool = require(ReplicatedStorage.Debug.Visualizer.BoxAdornmentPool)
local BoxSpecification = require(ReplicatedStorage.Debug.Visualizer.Data.BoxSpecification)

local function makeBoxSpecification(center, size, color, transparency)
	return BoxSpecification.new(center or Vector2.zero, size or Vector2.one, color or Color3.new(), transparency or 0)
end

local function countVisible(world)
	local count = 0
	for _, box in world.PoolFolder:GetChildren() do
		if box.Visible then
			count += 1
		end
	end
	return count
end

describe("BoxAdornmentPool", function()
	local world
	local pool

	beforeEach(function()
		world = Instance.new("Folder")
		pool = BoxAdornmentPool.new(world, "PoolFolder")
	end)

	afterEach(function()
		pool:Destroy()
		world:Destroy()
	end)

	it("draws one box per specification", function()
		pool:DrawBoxes({ makeBoxSpecification(), makeBoxSpecification() })

		expect(countVisible(world)).toBe(2)
	end)

	it("places the box on the combat plane", function()
		pool:DrawBoxes({ makeBoxSpecification(Vector2.new(3, 4), Vector2.new(2, 6), Color3.new(0, 1, 0), 0.25) })

		local box = world.PoolFolder:GetChildren()[1]
		expect(box.CFrame.Position).toEqual(Vector3.new(3, 4, 0))
		expect(box.Size.X).toBe(2)
		expect(box.Size.Y).toBe(6)
		expect(box.Color3).toEqual(Color3.new(0, 1, 0))
		expect(box.Transparency).toBe(0.25)
	end)

	it("hides boxes a later call no longer needs", function()
		pool:DrawBoxes({ makeBoxSpecification(), makeBoxSpecification() })
		pool:DrawBoxes({ makeBoxSpecification() })

		expect(countVisible(world)).toBe(1)
	end)

	it("reuses boxes instead of creating new ones", function()
		for _ = 1, 3 do
			pool:DrawBoxes({ makeBoxSpecification() })
		end

		expect(#world.PoolFolder:GetChildren()).toBe(1)
	end)

	it("hides everything when drawn an empty list", function()
		pool:DrawBoxes({ makeBoxSpecification() })
		pool:DrawBoxes({})

		expect(countVisible(world)).toBe(0)
	end)

	it("hides everything when cleared", function()
		pool:DrawBoxes({ makeBoxSpecification() })
		pool:Clear()

		expect(countVisible(world)).toBe(0)
	end)

	it("draws boxes again after being cleared", function()
		pool:DrawBoxes({ makeBoxSpecification() })
		pool:Clear()
		pool:DrawBoxes({ makeBoxSpecification() })

		expect(countVisible(world)).toBe(1)
	end)
end)
