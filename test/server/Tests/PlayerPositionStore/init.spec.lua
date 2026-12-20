--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local PlayerPositionStore = require(ServerScriptService.Server.Gameplay.Player.PlayerPositionStore)

const FIRST_POSITION = Vector3.new(10, 5, 0)
const SECOND_POSITION = Vector3.new(200, 5, 0)
const NEAR_FIRST_POSITION = Vector3.new(0, 5, 0)
const NEAR_SECOND_POSITION = Vector3.new(180, 5, 0)

local store

local function fakePlayer(userId)
	return { UserId = userId } :: any
end

beforeEach(function()
	store = PlayerPositionStore.new()
end)

describe("PlayerPositionStore:FindNearestPlayerPosition", function()
	it("finds the recorded position closest to the point", function()
		store:RecordPlayerPosition(fakePlayer(1), FIRST_POSITION)
		store:RecordPlayerPosition(fakePlayer(2), SECOND_POSITION)

		expect(store:FindNearestPlayerPosition(NEAR_FIRST_POSITION)).toBe(FIRST_POSITION)
		expect(store:FindNearestPlayerPosition(NEAR_SECOND_POSITION)).toBe(SECOND_POSITION)
	end)

	it("finds nothing when there are no players", function()
		expect(store:FindNearestPlayerPosition(NEAR_FIRST_POSITION)).toBeNil()
	end)
end)

describe("PlayerPositionStore:ListPlayerPositions", function()
	it("lists every recorded position", function()
		store:RecordPlayerPosition(fakePlayer(1), FIRST_POSITION)
		store:RecordPlayerPosition(fakePlayer(2), SECOND_POSITION)

		local positions = store:ListPlayerPositions()

		expect(#positions).toBe(2)
		expect(table.find(positions, FIRST_POSITION)).never.toBeNil()
		expect(table.find(positions, SECOND_POSITION)).never.toBeNil()
	end)

	it("is empty when there are no players", function()
		expect(#store:ListPlayerPositions()).toBe(0)
	end)

	it("drops a player that was forgotten", function()
		local player = fakePlayer(1)
		store:RecordPlayerPosition(player, FIRST_POSITION)
		store:ForgetPlayer(player)

		expect(#store:ListPlayerPositions()).toBe(0)
	end)
end)
