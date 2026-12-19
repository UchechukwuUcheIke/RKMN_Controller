--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local GameplayFolder = ServerScriptService.Server.Gameplay
local EnemyDespawnPolicy = require(GameplayFolder.Enemy.EnemyDespawnPolicy)
local PlayerPositionStore = require(GameplayFolder.Player.PlayerPositionStore)

const DESPAWN_RANGE = 90
const ENEMY_POSITION = Vector3.new(0, 0, 0)
const JUST_INSIDE_RANGE = Vector3.new(DESPAWN_RANGE - 1, 0, 0)
const JUST_BEYOND_RANGE = Vector3.new(DESPAWN_RANGE + 1, 0, 0)
const NEAR_PLAYER_POSITION = Vector3.new(10, 0, 0)
const FAR_PLAYER_POSITION = Vector3.new(500, 0, 0)

local positions
local policy
local enemy
local nextPlayer

local function addPlayerAt(position)
	nextPlayer += 1
	positions:RecordPlayerPosition({ UserId = nextPlayer } :: any, position)
end

beforeEach(function()
	nextPlayer = 0
	positions = PlayerPositionStore.new()
	policy = EnemyDespawnPolicy.new({ PlayerPositions = positions, DespawnRange = DESPAWN_RANGE })
	enemy = {
		GetPosition = function()
			return ENEMY_POSITION
		end,
	}
end)

describe("EnemyDespawnPolicy:ShouldDespawn", function()
	it("keeps an enemy within range of the player", function()
		addPlayerAt(JUST_INSIDE_RANGE)

		expect(policy:ShouldDespawn(enemy)).toBe(false)
	end)

	it("despawns an enemy beyond range of the player", function()
		addPlayerAt(JUST_BEYOND_RANGE)

		expect(policy:ShouldDespawn(enemy)).toBe(true)
	end)

	it("keeps an enemy that is near any one player", function()
		addPlayerAt(FAR_PLAYER_POSITION)
		addPlayerAt(NEAR_PLAYER_POSITION)

		expect(policy:ShouldDespawn(enemy)).toBe(false)
	end)

	it("keeps every enemy while no player position is known", function()
		expect(policy:ShouldDespawn(enemy)).toBe(false)
	end)
end)
