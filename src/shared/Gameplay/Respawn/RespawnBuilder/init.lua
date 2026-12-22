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

local RespawnBuilder = {}

export type RespawnBuilderDependencies = {
	GetKillZoneBounds: () -> { Bounds },
	CheckpointTracker: CheckpointTracker,
	IsHealthDepleted: () -> boolean,
	IsDeathCutsceneFinished: () -> boolean,
	Spawner: PlayerSpawner.PlayerSpawnerDependencies,
}

local function getBodyBounds(body: CollisionBody): Bounds
	local center = body:GetBodyCenterPosition()
	local size = body:GetBodySize()

	return Bounds.new(Vector2.new(center.X, center.Y), Vector2.new(size.X, size.Y))
end

function RespawnBuilder.Build(character: Model, dependencies: RespawnBuilderDependencies): RespawnSequence
	local body = CollisionBody.new(character)
	local startPosition = (character.PrimaryPart :: BasePart).Position
	local detector = KillZoneDetector.new(function()
		return getBodyBounds(body)
	end, dependencies.GetKillZoneBounds)

	return RespawnSequence.new({
		HasPlayerDied = function()
			return dependencies.IsHealthDepleted() or detector:IsPlayerInKillZone()
		end,
		IsDeathCutsceneFinished = dependencies.IsDeathCutsceneFinished,
		GetRespawnPosition = function()
			return dependencies.CheckpointTracker:GetRespawnPosition() or startPosition
		end,
		Spawner = PlayerSpawner.new(dependencies.Spawner),
	})
end

return RespawnBuilder
