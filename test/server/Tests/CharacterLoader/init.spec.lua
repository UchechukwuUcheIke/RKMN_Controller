--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local CharacterLoader = require(ServerScriptService.Server.Gameplay.Player.CharacterLoader)

local function makePlayer()
	local player = { loadCount = 0 }
	function player:LoadCharacter()
		self.loadCount += 1
		self.Character = {}
	end
	return player
end

local function makeSlowLoadingPlayer()
	local player = { loadCount = 0 }
	function player:LoadCharacter()
		self.loadCount += 1
		coroutine.yield()
	end
	return player
end

describe("CharacterLoader", function()
	local spawnRequestPacket

	beforeEach(function()
		spawnRequestPacket = { OnServerEvent = Signal.new() }
		CharacterLoader.Setup(spawnRequestPacket)
	end)

	local function requestSpawn(player)
		spawnRequestPacket.OnServerEvent:Fire(player)
	end

	it("loads a character for a player who asks to spawn", function()
		local player = makePlayer()

		requestSpawn(player)

		expect(player.loadCount).toBe(1)
	end)

	it("ignores a player who already has a character", function()
		local player = makePlayer()
		requestSpawn(player)

		requestSpawn(player)

		expect(player.loadCount).toBe(1)
	end)

	it("ignores a player whose character is still loading", function()
		local player = makeSlowLoadingPlayer()
		requestSpawn(player)

		requestSpawn(player)

		expect(player.loadCount).toBe(1)
	end)
end)
