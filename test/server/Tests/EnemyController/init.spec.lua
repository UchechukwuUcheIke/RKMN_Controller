--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local EnemyController = require(ServerScriptService.Server.Gameplay.Enemy.EnemyController)

const STEP = 0.1

local log
local controller

beforeEach(function()
	log = {}
	local function record(name)
		return function()
			table.insert(log, name)
		end
	end

	controller = EnemyController.new({
		Entity = { MoveHurtboxToModel = record("hurtbox") },
		CollisionQuery = { UpdateState = record("collision"), Destroy = record("collisionDestroyed") },
		PhysicsResolver = { Resolve = record("resolve") },
		StateMachine = { Update = record("states"), Destroy = record("statesDestroyed") },
	})
end)

describe("EnemyController:Update", function()
	it("reads the world, lets the states decide, moves the model, then moves the hurtbox", function()
		controller:Update(STEP)

		expect(log).toEqual({ "collision", "states", "resolve", "hurtbox" })
	end)
end)

describe("EnemyController:Destroy", function()
	it("lets go of the state machine and the collision query", function()
		controller:Destroy()

		expect(log).toEqual({ "statesDestroyed", "collisionDestroyed" })
	end)
end)
