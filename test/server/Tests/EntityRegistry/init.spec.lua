--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EntityRegistry = require(ServerScriptService.Server.Gameplay.Entity.EntityRegistry)

const FIRST_ID = -1000
const SECOND_ID = -1001

local function makeEntity(id)
	return { Id = id }
end

describe("EntityRegistry", function()
	local registry

	beforeEach(function()
		registry = EntityRegistry.new()
	end)

	it("finds a registered entity by its id", function()
		local first = makeEntity(FIRST_ID)
		local second = makeEntity(SECOND_ID)
		registry:Register(first)
		registry:Register(second)

		expect(registry:FindById(SECOND_ID)).toBe(second)
		expect(registry:FindById(FIRST_ID)).toBe(first)
	end)

	it("finds nothing for an id nobody registered", function()
		expect(registry:FindById(FIRST_ID)).toBeNil()
	end)

	it("forgets an entity once it is unregistered", function()
		local entity = makeEntity(FIRST_ID)
		registry:Register(entity)

		registry:Unregister(entity)

		expect(registry:FindById(FIRST_ID)).toBeNil()
	end)

	it("lists every registered entity", function()
		local first = makeEntity(FIRST_ID)
		local second = makeEntity(SECOND_ID)
		registry:Register(first)
		registry:Register(second)

		local entities = registry:ListEntities()

		expect(#entities).toBe(2)
		expect(table.find(entities, first)).never.toBeNil()
		expect(table.find(entities, second)).never.toBeNil()
	end)

	it("lists a copy, so unregistering while looping is safe", function()
		local entity = makeEntity(FIRST_ID)
		registry:Register(entity)
		local entities = registry:ListEntities()

		registry:Unregister(entity)

		expect(#entities).toBe(1)
		expect(#registry:ListEntities()).toBe(0)
	end)

	it("refuses two entities with one id", function()
		registry:Register(makeEntity(FIRST_ID))

		expect(function()
			registry:Register(makeEntity(FIRST_ID))
		end).toThrow()
	end)

	it("leaves a newer entity alone when an older one with the same id is unregistered", function()
		local older = makeEntity(FIRST_ID)
		registry:Register(older)
		registry:Unregister(older)
		local newer = makeEntity(FIRST_ID)
		registry:Register(newer)

		registry:Unregister(older)

		expect(registry:FindById(FIRST_ID)).toBe(newer)
	end)
end)
