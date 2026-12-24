--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DebugFolder = script.Parent
local VisualizersFolder = DebugFolder.Visualizers
local VisualizerRenderer = require(DebugFolder.VisualizerRenderer)
local VisualizerName = require(DebugFolder.Data.VisualizerName)
local CombatRecorder = require(DebugFolder.CombatRecorder)
local visualizeHurtboxes = require(VisualizersFolder.HurtboxVisualizer)
local visualizeHitboxes = require(VisualizersFolder.HitboxVisualizer)
local visualizeCombatEvents = require(VisualizersFolder.CombatEventVisualizer)
local visualizeTripwires = require(VisualizersFolder.TripwireVisualizer)
local visualizeCheckpoints = require(VisualizersFolder.CheckpointVisualizer)
local visualizeEnemySpawnZones = require(VisualizersFolder.EnemySpawnZoneVisualizer)
local visualizeCameraZones = require(VisualizersFolder.CameraZoneVisualizer)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)
local CameraZoneRegistry = require(ReplicatedStorage.Gameplay.RKMNCamera.CameraZoneRegistry)
local DialogueTripwireRegistry = require(ReplicatedStorage.Gameplay.Dialogue.DialogueTripwireRegistry)
local CheckpointRegistry = require(ReplicatedStorage.Gameplay.Respawn.CheckpointRegistry)
local EnemySpawnZoneRegistry = require(ReplicatedStorage.Gameplay.Combat.Enemy.EnemySpawnZoneRegistry)

type VisualizerRenderer = VisualizerRenderer.VisualizerRenderer
type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation

local VisualizersBuilder = {}

function VisualizersBuilder.Build(
	world: WorldRoot,
	combatSimulation: CombatSimulation,
	combatRecorder: CombatRecorder
): { VisualizerRenderer }
	return {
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
