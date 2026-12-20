--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect

local EnemyStateContext = require(ServerScriptService.Server.Gameplay.Enemy.EnemyStateContext)

describe("EnemyStateContext:Destroy", function()
	it("releases the collision query", function()
		local collisionQueryDestroyed = false
		local context = EnemyStateContext.new({
			PhysicsResolver = {},
			CollisionQuery = {
				Destroy = function()
					collisionQueryDestroyed = true
				end,
			},
			PlayerPositions = {},
		})

		context:Destroy()

		expect(collisionQueryDestroyed).toBe(true)
	end)

	it("has nothing to release for an enemy without a collision query", function()
		local context = EnemyStateContext.new({
			PhysicsResolver = {},
			PlayerPositions = {},
		})

		expect(function()
			context:Destroy()
		end).never.toThrow()
	end)
end)
