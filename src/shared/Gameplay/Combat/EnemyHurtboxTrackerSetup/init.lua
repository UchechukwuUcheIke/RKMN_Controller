--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local EnemyHurtboxTracker = require(CombatFolder.EnemyHurtboxTracker)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type Step = SimulationLoop.Step

local EnemyHurtboxTrackerSetup = {}

-- Returns the step that moves the hurtboxes to where their enemies are. It should run before combat does, so shots are tested against the enemies as they are now.
function EnemyHurtboxTrackerSetup.Setup(hurtboxRegistry: HurtboxRegistry): Step
	local tracker = EnemyHurtboxTracker.new(hurtboxRegistry)

	local function track(instance: Instance)
		if instance:IsA("Model") then
			tracker:Track(instance)
		end
	end

	CollectionService:GetInstanceAddedSignal(EnemyMarkers.Tag):Connect(track)
	CollectionService:GetInstanceRemovedSignal(EnemyMarkers.Tag):Connect(function(instance: Instance)
		tracker:Untrack(instance :: Model)
	end)

	for _, instance in CollectionService:GetTagged(EnemyMarkers.Tag) do
		task.spawn(track, instance)
	end

	return function()
		tracker:UpdateHurtboxes()
	end
end

return EnemyHurtboxTrackerSetup
