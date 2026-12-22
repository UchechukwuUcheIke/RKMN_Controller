--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local ProjectileFolder = CombatFolder.Projectile
local CombatSimulation = require(CombatFolder.CombatSimulation)
local ProjectileIDRegistry = require(ProjectileFolder.ProjectileIDRegistry)
local ProjectileModelPlacer = require(ProjectileFolder.ProjectileModelPlacer)
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)
local WallQuery = require(ProjectileFolder.WallQuery)

type CombatSimulation = CombatSimulation.CombatSimulation
type Step = SimulationLoop.Step
type ProjectileID = ProjectileIDRegistry.ProjectileID

local CombatSimulationBuilder = {}

local function createProjectileModel(id: ProjectileID): Model
	local template = ReplicatedStorage.Assets.Projectile:FindFirstChild(id)
	assert(template and template:IsA("Model"), `No projectile model named {id} in Assets.Projectile`)
	return template:Clone()
end

local function createShotsFolder(world: Instance): Folder
	local shotsFolder = Instance.new("Folder")
	shotsFolder.Name = "Projectiles"
	shotsFolder.Parent = world
	return shotsFolder
end

-- Also returns the step that advances the simulation and shows its projectiles, for the loop to run.
function CombatSimulationBuilder.Build(): (CombatSimulation, Step)
	local world = workspace

	local simulation = CombatSimulation.new(WallQuery.new(world))
	local modelPlacer =
		ProjectileModelPlacer.new(simulation.Projectiles, createProjectileModel, createShotsFolder(world))

	local function step(dt: number): ()
		simulation:Step(dt)
		modelPlacer:Update()
	end

	return simulation, step
end

return CombatSimulationBuilder
