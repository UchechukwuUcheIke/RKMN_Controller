--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

local function makeLoopWithLog()
	local loop = SimulationLoop.new()
	local log = {}
	local function addLoggedStep(name)
		loop:AddStep(function(dt)
			table.insert(log, `{name}:{dt}`)
		end)
	end
	return loop, log, addLoggedStep
end

describe("SimulationLoop", function()
	it("runs every step in the order added, with the frame's dt", function()
		local loop, log, addLoggedStep = makeLoopWithLog()
		addLoggedStep("enemies")
		addLoggedStep("movement")
		addLoggedStep("combat")

		loop:Update(0.5)

		expect(log).toEqual({ "enemies:0.5", "movement:0.5", "combat:0.5" })
	end)

	it("runs nothing on update while paused", function()
		local loop, log, addLoggedStep = makeLoopWithLog()
		addLoggedStep("movement")
		loop:SetPaused(true)

		loop:Update(0.5)

		expect(log).toEqual({})
		expect(loop:IsPaused()).toBe(true)
	end)

	it("runs again after being resumed", function()
		local loop, log, addLoggedStep = makeLoopWithLog()
		addLoggedStep("movement")
		loop:SetPaused(true)
		loop:SetPaused(false)

		loop:Update(0.5)

		expect(log).toEqual({ "movement:0.5" })
	end)

	it("announces each change of pause state once", function()
		local loop = SimulationLoop.new()
		local changes = {}
		loop.PausedChanged:Connect(function(isPaused)
			table.insert(changes, isPaused)
		end)

		loop:SetPaused(true)
		loop:SetPaused(true)
		loop:SetPaused(false)

		expect(changes).toEqual({ true, false })
	end)

	it("steps every step once while paused", function()
		local loop, log, addLoggedStep = makeLoopWithLog()
		addLoggedStep("movement")
		addLoggedStep("combat")
		loop:SetPaused(true)

		expect(loop:StepOnce(0.25)).toBe(true)

		expect(log).toEqual({ "movement:0.25", "combat:0.25" })
	end)

	it("refuses to step while running", function()
		local loop, log, addLoggedStep = makeLoopWithLog()
		addLoggedStep("movement")

		expect(loop:StepOnce(0.25)).toBe(false)

		expect(log).toEqual({})
	end)
end)
