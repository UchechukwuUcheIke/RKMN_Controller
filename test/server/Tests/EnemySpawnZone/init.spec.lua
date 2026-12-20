--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local EnemyPlacement = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyPlacement)
local EnemySpawnZoneDefinition = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneDefinition)
local EnemyTypeIDs = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemyTypeIDs)
local EnemySpawnZone = require(ServerScriptService.Server.Gameplay.Enemy.EnemySpawnZone)

const MIN_X = 100
const MAX_X = 200
const FIRST_POSITION = Vector3.new(120, 0, 0)
const SECOND_POSITION = Vector3.new(180, 0, 0)
const FIRST_ENEMY_ID = 1
const SECOND_ENEMY_ID = 2
const INSIDE_POSITION = Vector3.new(150, 5, 0)
const LEFT_OF_ZONE = Vector3.new(MIN_X - 1, 5, 0)
const RIGHT_OF_ZONE = Vector3.new(MAX_X + 1, 5, 0)
const ON_MIN_EDGE = Vector3.new(MIN_X, 5, 0)
const ON_MAX_EDGE = Vector3.new(MAX_X, 5, 0)

local playerPositionList
local liveEnemyIds
local builtEnemies
local nextEnemyId
local zone

local function enemyFactory()
	return {
		BuildEnemyAt = function(_, enemyType, position)
			nextEnemyId += 1
			table.insert(builtEnemies, { EnemyType = enemyType, Position = position, Id = nextEnemyId })
			liveEnemyIds[nextEnemyId] = true
			return { Id = nextEnemyId }
		end,
	}
end

local function enemyRegistry()
	return {
		FindById = function(_, enemyId)
			return if liveEnemyIds[enemyId] then { Id = enemyId } else nil
		end,
	}
end

local function playerPositions()
	return {
		ListPlayerPositions = function()
			return playerPositionList
		end,
	}
end

local function enter()
	playerPositionList = { INSIDE_POSITION }
	zone:Update()
end

local function leave()
	playerPositionList = { LEFT_OF_ZONE }
	zone:Update()
end

beforeEach(function()
	playerPositionList = {}
	liveEnemyIds = {}
	builtEnemies = {}
	nextEnemyId = 0
	zone = EnemySpawnZone.new({
		EnemyFactory = enemyFactory(),
		EnemyRegistry = enemyRegistry(),
		PlayerPositionStore = playerPositions(),
		Definition = EnemySpawnZoneDefinition.new(MIN_X, MAX_X, {
			EnemyPlacement.new(EnemyTypeIDs.Dummy, FIRST_POSITION),
			EnemyPlacement.new(EnemyTypeIDs.Dummy, SECOND_POSITION),
		}),
	})
end)

describe("EnemySpawnZone:Update", function()
	it("spawns nothing while no player is inside", function()
		zone:Update()

		expect(#builtEnemies).toBe(0)
	end)

	it("spawns every placement when a player enters", function()
		enter()

		expect(#builtEnemies).toBe(2)
		expect(builtEnemies[1].EnemyType).toBe(EnemyTypeIDs.Dummy)
		expect(builtEnemies[1].Position).toBe(FIRST_POSITION)
		expect(builtEnemies[2].Position).toBe(SECOND_POSITION)
	end)

	it("spawns only once while the player stays inside", function()
		enter()
		zone:Update()
		zone:Update()

		expect(#builtEnemies).toBe(2)
	end)

	it("does not respawn enemies that are still alive when the player re-enters", function()
		enter()
		leave()
		enter()

		expect(#builtEnemies).toBe(2)
	end)

	it("respawns only the placements whose enemy is gone when the player re-enters", function()
		enter()
		leave()
		liveEnemyIds[FIRST_ENEMY_ID] = nil
		enter()

		expect(#builtEnemies).toBe(3)
		expect(builtEnemies[3].Position).toBe(FIRST_POSITION)
		expect(liveEnemyIds[SECOND_ENEMY_ID]).toBe(true)
	end)

	it("does not respawn a gone enemy while the player stays inside", function()
		enter()
		liveEnemyIds[FIRST_ENEMY_ID] = nil
		zone:Update()

		expect(#builtEnemies).toBe(2)
	end)

	it("never removes enemies when the player leaves", function()
		enter()
		leave()

		expect(liveEnemyIds[FIRST_ENEMY_ID]).toBe(true)
		expect(liveEnemyIds[SECOND_ENEMY_ID]).toBe(true)
	end)
end)

describe("EnemySpawnZone player detection", function()
	local function spawnsWhenPlayersAre(positions)
		playerPositionList = positions
		zone:Update()
		return #builtEnemies > 0
	end

	it("counts a player on the min edge as inside", function()
		expect(spawnsWhenPlayersAre({ ON_MIN_EDGE })).toBe(true)
	end)

	it("counts a player on the max edge as inside", function()
		expect(spawnsWhenPlayersAre({ ON_MAX_EDGE })).toBe(true)
	end)

	it("ignores players beyond either side", function()
		expect(spawnsWhenPlayersAre({ LEFT_OF_ZONE, RIGHT_OF_ZONE })).toBe(false)
	end)

	it("spawns when any one player is inside", function()
		expect(spawnsWhenPlayersAre({ LEFT_OF_ZONE, INSIDE_POSITION })).toBe(true)
	end)
end)
