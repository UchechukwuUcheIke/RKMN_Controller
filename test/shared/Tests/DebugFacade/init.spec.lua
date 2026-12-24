--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local MockUtils = require(ReplicatedStorage.Tests.TestUtils.MockUtils)
local DebugFacade = require(ReplicatedStorage.Debug.DebugFacade)
local DebugUI = require(ReplicatedStorage.Debug.DebugUI)
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local VisualizerRenderer = require(ReplicatedStorage.Debug.Visualizer.VisualizerRenderer)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

describe("DebugFacade", function()
	local debugInput
	local combatRecorder
	local userInterface
	local visualizer
	local renderLoop
	local facade

	beforeEach(function()
		debugInput = { OnDebugToggled = Signal.new() }
		combatRecorder = MockUtils.createMockClass(CombatRecorder, {})
		userInterface = MockUtils.createMockClass(DebugUI, {})
		visualizer = MockUtils.createMockClass(VisualizerRenderer, {})
		renderLoop = MockUtils.createMockClass(RunServiceAdapter, {})

		facade = DebugFacade.new({
			DebugInput = debugInput,
			CombatRecorder = combatRecorder.Instance,
			UserInterface = userInterface.Instance,
			Visualizers = { visualizer.Instance },
			RenderLoop = renderLoop.Instance,
		})
	end)

	afterEach(function()
		facade:Destroy()
	end)

	it("starts the render loop when enabled", function()
		facade:Enable()

		expect(userInterface.Mocks.Enable).toHaveBeenCalledTimes(1)
		expect(renderLoop.Mocks.Start).toHaveBeenCalledTimes(1)
	end)

	it("renders the interface and every visualizer on update", function()
		facade:Update(0)

		expect(userInterface.Mocks.Render).toHaveBeenCalledTimes(1)
		expect(visualizer.Mocks.Render).toHaveBeenCalledTimes(1)
	end)

	it("stops the loop and hides everything when toggled off", function()
		facade:Enable()

		debugInput.OnDebugToggled:Fire()

		expect(renderLoop.Mocks.Stop).toHaveBeenCalledTimes(1)
		expect(userInterface.Mocks.Disable).toHaveBeenCalledTimes(1)
		expect(visualizer.Mocks.Hide).toHaveBeenCalledTimes(1)
	end)

	it("stops listening for the toggle once destroyed", function()
		facade:Destroy()

		debugInput.OnDebugToggled:Fire()

		expect(renderLoop.Mocks.Start).never.toHaveBeenCalled()
	end)
end)
