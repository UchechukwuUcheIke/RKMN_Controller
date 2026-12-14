--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RespawnFolder = ReplicatedStorage.Gameplay.Respawn
local Bounds = require(ReplicatedStorage.Gameplay.Combat.Data.Bounds)
local CollisionBody = require(ReplicatedStorage.Gameplay.RKMNController.CollisionBody)
local CheckpointTracker = require(RespawnFolder.CheckpointTracker)
local KillZoneDetector = require(RespawnFolder.KillZoneDetector)
local PlayerSpawner = require(RespawnFolder.PlayerSpawner)
local RespawnSequence = require(RespawnFolder.RespawnSequence)

type Bounds = Bounds.Bounds
type CheckpointTracker = CheckpointTracker.CheckpointTracker
type CollisionBody = CollisionBody.CollisionBody
type RespawnSequence = RespawnSequence.RespawnSequence

local RespawnSetup = {}

local function getBodyBounds(body: CollisionBody): Bounds
	local center = body:GetBodyCenterPosition()
	local size = body:GetBodySize()

	return Bounds.new(Vector2.new(center.X, center.Y), Vector2.new(size.X, size.Y))
end

function RespawnSetup.Setup(
	character: Model,
	getKillZoneBounds: () -> { Bounds },
	checkpointTracker: CheckpointTracker,
	isDeathCutsceneFinished: () -> boolean,
	spawnerDependencies: PlayerSpawner.PlayerSpawnerDependencies
): RespawnSequence
	local body = CollisionBody.new(character)
	local startPosition = (character.PrimaryPart :: BasePart).Position
	local detector = KillZoneDetector.new(function()
		return getBodyBounds(body)
	end, getKillZoneBounds)

	return RespawnSequence.new({
		IsPlayerInKillZone = function()
			return detector:IsPlayerInKillZone()
		end,
		IsDeathCutsceneFinished = isDeathCutsceneFinished,
		GetRespawnPosition = function()
			return checkpointTracker:GetRespawnPosition() or startPosition
		end,
		Spawner = PlayerSpawner.new(spawnerDependencies),
	})
end

return RespawnSetup
