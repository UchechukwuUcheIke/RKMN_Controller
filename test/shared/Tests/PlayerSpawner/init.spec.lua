--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local PlayerSpawner = require(ReplicatedStorage.Gameplay.Respawn.PlayerSpawner)

const RESPAWN_POSITION = Vector3.new(3, 4, 0)

local function makeRecorder(calls, owner, names)
	local fake = {}
	for _, name in names do
		fake[name] = function()
			table.insert(calls, `{owner}.{name}`)
		end
	end
	return fake
end

describe("PlayerSpawner", function()
	local calls
	local spawner

	beforeEach(function()
		calls = {}
		spawner = PlayerSpawner.new({
			Controller = makeRecorder(calls, "controller", { "SetInputEnabled", "RespawnAt" }),
			KinematicSimulation = makeRecorder(calls, "simulation", { "RegisterPlayer", "UnregisterPlayer" }),
		})
	end)

	it("should disable input and stop simulating the player when despawning them", function()
		spawner:Despawn()

		expect(calls).toEqual({ "controller.SetInputEnabled", "simulation.UnregisterPlayer" })
	end)

	it("should move the player before simulating them again", function()
		spawner:Spawn(RESPAWN_POSITION)

		expect(calls).toEqual({
			"controller.RespawnAt",
			"simulation.RegisterPlayer",
			"controller.SetInputEnabled",
		})
	end)
end)
