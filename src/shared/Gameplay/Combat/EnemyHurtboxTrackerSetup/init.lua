--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local EnemyHurtboxTracker = require(CombatFolder.EnemyHurtboxTracker)
local EnemyMarkers = require(CombatFolder.Data.EnemyMarkers)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local RenderPriorities = require(ReplicatedStorage.Core.RenderPriorities)
local RunServiceAdapter = require(ReplicatedStorage.Core.RunServiceAdapter)

type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry

local EnemyHurtboxTrackerSetup = {}

function EnemyHurtboxTrackerSetup.Setup(hurtboxRegistry: HurtboxRegistry): ()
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

	-- Runs ahead of the combat step so that shots are tested against where enemies are now.
	local frame = RunServiceAdapter.new("EnemyHurtboxes", RenderPriorities.Kinematic, function()
		tracker:UpdateHurtboxes()
	end)
	frame:Start()
end

return EnemyHurtboxTrackerSetup
