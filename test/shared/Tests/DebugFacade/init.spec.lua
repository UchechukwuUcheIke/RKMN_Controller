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
local DebugInputHandler = require(ReplicatedStorage.Debug.DebugInputHandler)
local DebugUI = require(ReplicatedStorage.Debug.DebugUI)
local CombatRecorder = require(ReplicatedStorage.Debug.CombatRecorder)
local VisualizerRenderer = require(ReplicatedStorage.Debug.Visualizer.VisualizerRenderer)
local StepRequester = require(ReplicatedStorage.Debug.StepRequester)
local PauseRequester = require(ReplicatedStorage.Gameplay.Pause.PauseRequester)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

describe("DebugFacade", function()
	local inputHandler
	local combatRecorder
	local userInterface
	local visualizer
	local pauseRequester
	local stepRequester
	local renderLoop
	local facade

	beforeEach(function()
		inputHandler = MockUtils.createMockClass(DebugInputHandler, {
			OnDebugToggled = Signal.new(),
			OnPauseToggled = Signal.new(),
			OnStepForward = Signal.new(),
		})
		combatRecorder = MockUtils.createMockClass(CombatRecorder, {})
		userInterface = MockUtils.createMockClass(DebugUI, {})
		visualizer = MockUtils.createMockClass(VisualizerRenderer, {})
		pauseRequester = MockUtils.createMockClass(PauseRequester, {})
		stepRequester = MockUtils.createMockClass(StepRequester, {})
		renderLoop = MockUtils.createMockClass(RunServiceAdapter, {})

		facade = DebugFacade.new({
			InputHandler = inputHandler.Instance,
			CombatRecorder = combatRecorder.Instance,
			UserInterface = userInterface.Instance,
			Visualizers = { visualizer.Instance },
			PauseRequester = pauseRequester.Instance,
			StepRequester = stepRequester.Instance,
			RenderLoop = renderLoop.Instance,
		})
	end)

	afterEach(function()
		facade:Destroy()
	end)

	it("starts listening for keys as soon as it is made", function()
		expect(inputHandler.Mocks.Enable).toHaveBeenCalledTimes(1)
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

		inputHandler.Instance.OnDebugToggled:Fire()

		expect(renderLoop.Mocks.Stop).toHaveBeenCalledTimes(1)
		expect(userInterface.Mocks.Disable).toHaveBeenCalledTimes(1)
		expect(visualizer.Mocks.Hide).toHaveBeenCalledTimes(1)
	end)

	it("forwards pause and step while enabled", function()
		facade:Enable()

		inputHandler.Instance.OnPauseToggled:Fire()
		inputHandler.Instance.OnStepForward:Fire()

		expect(pauseRequester.Mocks.Toggle).toHaveBeenCalledTimes(1)
		expect(stepRequester.Mocks.RequestStep).toHaveBeenCalledTimes(1)
	end)

	it("ignores pause and step while disabled", function()
		inputHandler.Instance.OnPauseToggled:Fire()
		inputHandler.Instance.OnStepForward:Fire()

		expect(pauseRequester.Mocks.Toggle).never.toHaveBeenCalled()
		expect(stepRequester.Mocks.RequestStep).never.toHaveBeenCalled()
	end)
end)
