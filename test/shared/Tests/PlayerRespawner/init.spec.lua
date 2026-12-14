--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local PlayerRespawner = require(ReplicatedStorage.Gameplay.Respawn.PlayerRespawner)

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

describe("PlayerRespawner", function()
	local calls
	local respawner

	beforeEach(function()
		calls = {}
		respawner = PlayerRespawner.new({
			Controller = makeRecorder(calls, "controller", { "SetInputEnabled", "RespawnAt" }),
			KinematicSimulation = makeRecorder(calls, "simulation", { "RegisterPlayer", "UnregisterPlayer" }),
		})
	end)

	it("should disable input and stop simulating the player when despawning them", function()
		respawner:Despawn()

		expect(calls).toEqual({ "controller.SetInputEnabled", "simulation.UnregisterPlayer" })
	end)

	it("should move the player before simulating them again", function()
		respawner:Spawn(RESPAWN_POSITION)

		expect(calls).toEqual({
			"controller.RespawnAt",
			"simulation.RegisterPlayer",
			"controller.SetInputEnabled",
		})
	end)
end)
