--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local HitboxFolder = CombatFolder.Hitbox
local ProjectileFolder = CombatFolder.Projectile
local WeaponFolder = CombatFolder.Weapon
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local HitboxRegistry = require(HitboxFolder.HitboxRegistry)
local HitResolver = require(HitboxFolder.HitResolver)
local HurtboxRegistry = require(CombatFolder.Hurtbox.HurtboxRegistry)
local ProjectileSimulation = require(ProjectileFolder.ProjectileSimulation)
local WallQuery = require(ProjectileFolder.WallQuery)
local WeaponFacade = require(WeaponFolder.WeaponFacade)
local WeaponRegistry = require(WeaponFolder.WeaponRegistry)

type HitboxRegistry = HitboxRegistry.HitboxRegistry
type HitResolver = HitResolver.HitResolver
type HurtboxRegistry = HurtboxRegistry.HurtboxRegistry
type ProjectileSimulation = ProjectileSimulation.ProjectileSimulation
type WallQuery = WallQuery.WallQuery
type WeaponFacade = WeaponFacade.WeaponFacade
type SignalInstance = typeof(Signal.new())

local CombatSimulation = {}
CombatSimulation.__index = CombatSimulation

type CombatSimulationData = {
	HurtboxRegistry: HurtboxRegistry,
	HitboxRegistry: HitboxRegistry,
	Projectiles: ProjectileSimulation,
	Weapons: WeaponFacade,
	Walls: WallQuery,
	HitDelivered: SignalInstance,
	Stepped: SignalInstance,

	_hitResolver: HitResolver,
}

type CombatSimulationPrototype = typeof(CombatSimulation)

export type CombatSimulation = typeof(setmetatable(
	{} :: CombatSimulationData,
	{} :: CombatSimulationPrototype
))

function CombatSimulation.new(walls: WallQuery): CombatSimulation
	local hurtboxes = HurtboxRegistry.new()
	local hitboxes = HitboxRegistry.new()

	local hitResolver = HitResolver.new(hitboxes, hurtboxes)

	local data: CombatSimulationData = {
		HurtboxRegistry = hurtboxes,
		HitboxRegistry = hitboxes,
		Projectiles = ProjectileSimulation.new(hitboxes, walls),
		Weapons = WeaponFacade.new(WeaponRegistry.new()),
		Walls = walls,
		HitDelivered = hitResolver.HitDelivered,
		Stepped = Signal.new(),

		_hitResolver = hitResolver,
	}

	return setmetatable(data, CombatSimulation)
end

function CombatSimulation.Step(self: CombatSimulation, dt: number): ()
	self.Weapons:Update(dt)
	self.Projectiles:AdvanceProjectiles(dt)
	self.Projectiles:CommitProjectileMoves(self._hitResolver:Resolve())
	self.Stepped:Fire(dt)
end

function CombatSimulation.Destroy(self: CombatSimulation): ()
	self.Stepped:Destroy()
	self.Projectiles:Destroy()
	self._hitResolver:Destroy()
	self.HitboxRegistry:Destroy()
	self.HurtboxRegistry:Destroy()
	setmetatable(self :: any, nil)
end

return CombatSimulation
