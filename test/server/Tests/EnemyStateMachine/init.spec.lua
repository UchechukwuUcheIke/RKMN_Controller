--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local EnemyStateMachine = require(ServerScriptService.Server.Gameplay.Enemy.EnemyStateMachine)

const FIRST = "First"
const SECOND = "Second"
const STEP = 0.1

local log
local context

local function makeState(name)
	return {
		OnEnter = function()
			table.insert(log, `{name}:enter`)
		end,
		OnStep = function(_, _, dt)
			table.insert(log, `{name}:step:{dt}`)
		end,
		OnExit = function()
			table.insert(log, `{name}:exit`)
		end,
	}
end

local function makeMachine()
	return EnemyStateMachine.new(context, { [FIRST] = makeState(FIRST), [SECOND] = makeState(SECOND) }, FIRST)
end

beforeEach(function()
	log = {}
	context = {
		Destroy = function()
			table.insert(log, "contextDestroyed")
		end,
	}
end)

describe("EnemyStateMachine.new", function()
	it("starts in the initial state", function()
		local machine = makeMachine()

		expect(machine.CurrentStateId).toBe(FIRST)
		expect(log).toEqual({ "First:enter" })
	end)

	it("refuses an initial state it does not have", function()
		expect(function()
			EnemyStateMachine.new(context, {}, FIRST)
		end).toThrow()
	end)
end)

describe("EnemyStateMachine:ChangeState", function()
	it("leaves the old state before entering the new one", function()
		local machine = makeMachine()

		machine:ChangeState(SECOND)

		expect(log).toEqual({ "First:enter", "First:exit", "Second:enter" })
		expect(machine.CurrentStateId).toBe(SECOND)
	end)

	it("remembers the state it came from", function()
		local machine = makeMachine()

		machine:ChangeState(SECOND)

		expect(context.PreviousStateId).toBe(FIRST)
	end)

	it("announces the new and previous state", function()
		local machine = makeMachine()
		local announced = {}
		machine.OnStateChanged:Connect(function(newStateId, previousStateId)
			announced = { newStateId, previousStateId }
		end)

		machine:ChangeState(SECOND)

		expect(announced).toEqual({ SECOND, FIRST })
	end)

	it("does nothing when asked for the state it is in", function()
		local machine = makeMachine()

		machine:ChangeState(FIRST)

		expect(log).toEqual({ "First:enter" })
	end)

	it("refuses a state it does not have", function()
		local machine = makeMachine()

		expect(function()
			machine:ChangeState("Missing")
		end).toThrow()
	end)
end)

describe("EnemyStateMachine:Update", function()
	it("steps the current state by the time passed", function()
		local machine = makeMachine()

		machine:Update(STEP)

		expect(log).toEqual({ "First:enter", `First:step:{STEP}` })
	end)
end)

describe("EnemyStateMachine:Destroy", function()
	it("destroys its context", function()
		local machine = makeMachine()

		machine:Destroy()

		expect(log).toEqual({ "First:enter", "contextDestroyed" })
	end)

	it("leaves the states it was given alone, since enemies of a type share them", function()
		local sharedStates = table.freeze({ [FIRST] = makeState(FIRST) })
		local machine = EnemyStateMachine.new(context, sharedStates, FIRST)

		machine:Destroy()

		expect(sharedStates[FIRST]).never.toBeNil()
	end)
end)
