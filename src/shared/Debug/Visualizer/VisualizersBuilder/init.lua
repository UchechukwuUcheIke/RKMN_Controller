--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local VisualizerRenderer = require(VisualizerFolder.VisualizerRenderer)
local VisualizerName = require(VisualizerFolder.Data.VisualizerName)
local CombatRecorder = require(DebugFolder.CombatRecorder)
local visualizeHurtboxes = require(VisualizerFolder.HurtboxVisualizer)
local visualizeHitboxes = require(VisualizerFolder.HitboxVisualizer)
local visualizeCombatEvents = require(VisualizerFolder.CombatEventVisualizer)
local visualizeTripwires = require(VisualizerFolder.TripwireVisualizer)
local visualizeCheckpoints = require(VisualizerFolder.CheckpointVisualizer)
local visualizeEnemySpawnZones = require(VisualizerFolder.EnemySpawnZoneVisualizer)
local visualizeCameraZones = require(VisualizerFolder.CameraZoneVisualizer)
local visualizeRKMNCollisionCasts = require(VisualizerFolder.RKMNCollisionCastVisualizer)
local DiagnosticCollisionQuery = require(DebugFolder.DiagnosticCollisionQuery)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local CameraZoneRegistry = require(ReplicatedStorage.Gameplay.RKMNCamera.CameraZoneRegistry)
local DialogueTripwireRegistry = require(ReplicatedStorage.Gameplay.Dialogue.DialogueTripwireRegistry)
local CheckpointRegistry = require(ReplicatedStorage.Gameplay.Respawn.CheckpointRegistry)
local EnemySpawnZoneRegistry = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneRegistry)

type VisualizerRenderer = VisualizerRenderer.VisualizerRenderer
type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation
type DiagnosticCollisionQuery = DiagnosticCollisionQuery.DiagnosticCollisionQuery

local VisualizersBuilder = {}

function VisualizersBuilder.Build(
	world: WorldRoot,
	combatSimulation: CombatSimulation,
	combatRecorder: CombatRecorder,
	collisionQuery: DiagnosticCollisionQuery
): { VisualizerRenderer }
	return {
		VisualizerRenderer.new(world, VisualizerName.RKMNCollisionCast, function()
			return visualizeRKMNCollisionCasts(collisionQuery)
		end),
		VisualizerRenderer.new(world, VisualizerName.Hurtbox, function()
			return visualizeHurtboxes(combatSimulation.HurtboxRegistry)
		end),
		VisualizerRenderer.new(world, VisualizerName.Hitbox, function()
			return visualizeHitboxes(combatSimulation.HitboxRegistry)
		end),
		VisualizerRenderer.new(world, VisualizerName.CombatEvent, function()
			return visualizeCombatEvents(combatRecorder)
		end),
		VisualizerRenderer.new(world, VisualizerName.Tripwire, function()
			return visualizeTripwires(DialogueTripwireRegistry)
		end),
		VisualizerRenderer.new(world, VisualizerName.Checkpoint, function()
			return visualizeCheckpoints(CheckpointRegistry)
		end),
		VisualizerRenderer.new(world, VisualizerName.EnemySpawnZone, function()
			return visualizeEnemySpawnZones(EnemySpawnZoneRegistry)
		end),
		VisualizerRenderer.new(world, VisualizerName.CameraZone, function()
			return visualizeCameraZones(CameraZoneRegistry)
		end),
	}
end

return VisualizersBuilder
