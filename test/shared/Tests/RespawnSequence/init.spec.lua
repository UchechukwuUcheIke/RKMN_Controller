--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local jest = JestGlobals.jest

local RespawnSequence = require(ReplicatedStorage.Gameplay.Respawn.RespawnSequence)

const RESPAWN_POSITION = Vector3.new(3, 4, 0)
const FRAME = 1 / 60
const HALF_DELAY = RespawnSequence.DelaySeconds / 2

describe("RespawnSequence", function()
	local isInKillZone
	local respawnerMock
	local sequence

	beforeEach(function()
		isInKillZone = false
		respawnerMock = { Despawn = jest.fn(), Spawn = jest.fn() }
		sequence = RespawnSequence.new({
			IsPlayerInKillZone = function()
				return isInKillZone
			end,
			GetRespawnPosition = function()
				return RESPAWN_POSITION
			end,
			Respawner = respawnerMock,
		})
	end)

	local function die()
		isInKillZone = true
		sequence:Step(FRAME)
	end

	it("should leave a player outside every kill zone alone", function()
		sequence:Step(FRAME)

		expect(respawnerMock.Despawn).never.toHaveBeenCalled()
	end)

	it("should despawn the player on entering a kill zone", function()
		die()

		expect(respawnerMock.Despawn).toHaveBeenCalledTimes(1)
		expect(respawnerMock.Spawn).never.toHaveBeenCalled()
	end)

	it("should despawn the player only once while they wait", function()
		die()

		sequence:Step(HALF_DELAY)

		expect(respawnerMock.Despawn).toHaveBeenCalledTimes(1)
		expect(respawnerMock.Spawn).never.toHaveBeenCalled()
	end)

	it("should spawn the player at the respawn position after the delay", function()
		die()

		sequence:Step(HALF_DELAY)
		sequence:Step(HALF_DELAY)

		expect(respawnerMock.Spawn).toHaveBeenCalledTimes(1)
		expect(respawnerMock.Spawn.mock.calls[1][2]).toEqual(RESPAWN_POSITION)
	end)

	it("should announce a death once the player is despawned", function()
		local despawnCountWhenAnnounced
		sequence.PlayerDied:Connect(function()
			despawnCountWhenAnnounced = #respawnerMock.Despawn.mock.calls
		end)

		die()

		expect(despawnCountWhenAnnounced).toBe(1)
	end)

	it("should announce a respawn once the player is spawned", function()
		local spawnCountWhenAnnounced
		sequence.PlayerRespawned:Connect(function()
			spawnCountWhenAnnounced = #respawnerMock.Spawn.mock.calls
		end)
		die()

		sequence:Step(RespawnSequence.DelaySeconds)

		expect(spawnCountWhenAnnounced).toBe(1)
	end)

	it("should handle a second death after respawning", function()
		die()
		sequence:Step(RespawnSequence.DelaySeconds)

		die()

		expect(respawnerMock.Despawn).toHaveBeenCalledTimes(2)
	end)
end)
