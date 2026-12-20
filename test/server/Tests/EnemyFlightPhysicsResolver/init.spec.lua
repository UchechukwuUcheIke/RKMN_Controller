--!nonstrict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)

local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local Direction = require(ReplicatedStorage.Core.Data.Direction)
local EnemyFlightPhysicsResolver = require(ServerScriptService.Server.Gameplay.Enemy.EnemyFlightPhysicsResolver)

const START_POSITION = Vector3.new(10, 20, 0)
const STEP = 0.5
const RIGHTWARD_VELOCITY = Vector3.new(4, 0, 0)
const LEFTWARD_VELOCITY = Vector3.new(-4, 0, 0)
const UPWARD_VELOCITY = Vector3.new(0, 6, 0)
const RIGHTWARD_STEP_POSITION = Vector3.new(12, 20, 0)
const UPWARD_STEP_POSITION = Vector3.new(10, 23, 0)

local rootPart
local resolver

beforeEach(function()
	rootPart = Instance.new("Part")
	rootPart.Position = START_POSITION
	rootPart.Parent = workspace
	resolver = EnemyFlightPhysicsResolver.new(rootPart)
end)

afterEach(function()
	rootPart:Destroy()
end)

describe("EnemyFlightPhysicsResolver:Resolve", function()
	it("stays put while it has no velocity", function()
		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toBe(START_POSITION)
	end)

	it("moves by velocity over the step", function()
		resolver:SetVelocity(RIGHTWARD_VELOCITY)
		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toBe(RIGHTWARD_STEP_POSITION)
	end)

	it("moves vertically without falling under gravity", function()
		resolver:SetVelocity(UPWARD_VELOCITY)
		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toBe(UPWARD_STEP_POSITION)
	end)

	it("keeps moving at the same velocity on later steps", function()
		resolver:SetVelocity(RIGHTWARD_VELOCITY)
		resolver:Resolve(STEP)
		resolver:Resolve(STEP)

		expect(resolver:GetPosition()).toBe(START_POSITION + RIGHTWARD_VELOCITY * STEP * 2)
	end)
end)

describe("EnemyFlightPhysicsResolver:GetVelocity", function()
	it("reports the velocity it was given", function()
		resolver:SetVelocity(UPWARD_VELOCITY)

		expect(resolver:GetVelocity()).toBe(UPWARD_VELOCITY)
	end)
end)

describe("EnemyFlightPhysicsResolver:GetFacingDirection", function()
	it("faces right to begin with", function()
		expect(resolver:GetFacingDirection()).toBe(Direction.Right)
	end)

	it("faces left when moving left", function()
		resolver:SetVelocity(LEFTWARD_VELOCITY)

		expect(resolver:GetFacingDirection()).toBe(Direction.Left)
	end)

	it("keeps its facing when moving only vertically", function()
		resolver:SetVelocity(LEFTWARD_VELOCITY)
		resolver:SetVelocity(UPWARD_VELOCITY)

		expect(resolver:GetFacingDirection()).toBe(Direction.Left)
	end)
end)
