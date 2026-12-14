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

describe("RespawnSequence", function()
	local isInKillZone
	local isCutsceneFinished
	local spawnerMock
	local sequence

	beforeEach(function()
		isInKillZone = false
		isCutsceneFinished = false
		spawnerMock = { Despawn = jest.fn(), Spawn = jest.fn() }
		sequence = RespawnSequence.new({
			IsPlayerInKillZone = function()
				return isInKillZone
			end,
			IsDeathCutsceneFinished = function()
				return isCutsceneFinished
			end,
			GetRespawnPosition = function()
				return RESPAWN_POSITION
			end,
			Spawner = spawnerMock,
		})
	end)

	local function die()
		isInKillZone = true
		sequence:Step()
	end

	local function finishCutscene()
		isInKillZone = false
		isCutsceneFinished = true
		sequence:Step()
		isCutsceneFinished = false
	end

	it("should leave a player outside every kill zone alone", function()
		sequence:Step()

		expect(spawnerMock.Despawn).never.toHaveBeenCalled()
	end)

	it("should despawn the player on entering a kill zone", function()
		die()

		expect(spawnerMock.Despawn).toHaveBeenCalledTimes(1)
		expect(spawnerMock.Spawn).never.toHaveBeenCalled()
	end)

	it("should keep the player despawned while the cutscene plays", function()
		die()

		sequence:Step()

		expect(spawnerMock.Despawn).toHaveBeenCalledTimes(1)
		expect(spawnerMock.Spawn).never.toHaveBeenCalled()
	end)

	it("should spawn the player at the respawn position once the cutscene finishes", function()
		die()

		finishCutscene()

		expect(spawnerMock.Spawn).toHaveBeenCalledTimes(1)
		expect(spawnerMock.Spawn.mock.calls[1][2]).toEqual(RESPAWN_POSITION)
	end)

	it("should announce a death once the player is despawned", function()
		local despawnCountWhenAnnounced
		sequence.PlayerDied:Connect(function()
			despawnCountWhenAnnounced = #spawnerMock.Despawn.mock.calls
		end)

		die()

		expect(despawnCountWhenAnnounced).toBe(1)
	end)

	it("should announce a respawn once the player is spawned", function()
		local spawnCountWhenAnnounced
		sequence.PlayerRespawned:Connect(function()
			spawnCountWhenAnnounced = #spawnerMock.Spawn.mock.calls
		end)
		die()

		finishCutscene()

		expect(spawnCountWhenAnnounced).toBe(1)
	end)

	it("should handle a second death after respawning", function()
		die()
		finishCutscene()

		die()

		expect(spawnerMock.Despawn).toHaveBeenCalledTimes(2)
	end)
end)
