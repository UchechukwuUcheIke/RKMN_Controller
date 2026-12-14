--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SimulationLoop = require(ReplicatedStorage.Gameplay.SimulationLoop)

type SimulationLoop = SimulationLoop.SimulationLoop
type Connection = { Disconnect: (self: any) -> () }

const PARTICLE_COUNT = 24
const ANCHOR_SIZE = Vector3.new(0.2, 0.2, 0.2)
const FROZEN_TIME_SCALE = 0
const NORMAL_TIME_SCALE = 1

local DeathEffect = {}
DeathEffect.__index = DeathEffect

DeathEffect.DurationSeconds = 0.8

type Burst = {
	Anchor: BasePart,
	Emitter: ParticleEmitter,
	AgeSeconds: number,
}

type DeathEffectData = {
	_character: Model,
	_parent: Instance,
	_emitterTemplate: ParticleEmitter,
	_simulationLoop: SimulationLoop,
	_burst: Burst?,
	_hiddenTransparencies: { [Instance]: number },
	_pausedConnection: Connection?,
}

type DeathEffectPrototype = typeof(DeathEffect)

export type DeathEffect = typeof(setmetatable(
	{} :: DeathEffectData,
	{} :: DeathEffectPrototype
))

local function createAnchor(parent: Instance, position: Vector3): BasePart
	local anchor = Instance.new("Part")
	anchor.Name = "DeathBurstAnchor"
	anchor.Size = ANCHOR_SIZE
	anchor.Position = position
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Parent = parent

	return anchor
end

local function timeScaleFor(isPaused: boolean): number
	return if isPaused then FROZEN_TIME_SCALE else NORMAL_TIME_SCALE
end

function DeathEffect.new(
	character: Model,
	parent: Instance,
	emitterTemplate: ParticleEmitter,
	simulationLoop: SimulationLoop
): DeathEffect
	local data: DeathEffectData = {
		_character = character,
		_parent = parent,
		_emitterTemplate = emitterTemplate,
		_simulationLoop = simulationLoop,
		_burst = nil,
		_hiddenTransparencies = {},
		_pausedConnection = nil,
	}
	local self = setmetatable(data, DeathEffect)

	self._pausedConnection = simulationLoop.PausedChanged:Connect(function(isPaused: boolean)
		self:_setParticlesPaused(isPaused)
	end)

	return self
end

function DeathEffect._setParticlesPaused(self: DeathEffect, isPaused: boolean): ()
	local burst = self._burst
	if burst then
		burst.Emitter.TimeScale = timeScaleFor(isPaused)
	end
end

function DeathEffect._hideCharacter(self: DeathEffect): ()
	for _, descendant in self._character:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			local visible = descendant :: any
			self._hiddenTransparencies[descendant] = visible.Transparency
			visible.Transparency = 1
		end
	end
end

function DeathEffect._showCharacter(self: DeathEffect): ()
	for instance, transparency in self._hiddenTransparencies do
		(instance :: any).Transparency = transparency
	end
	table.clear(self._hiddenTransparencies)
end

function DeathEffect._emitBurst(self: DeathEffect, position: Vector3): ()
	local anchor = createAnchor(self._parent, position)
	local emitter = self._emitterTemplate:Clone()
	emitter.TimeScale = timeScaleFor(self._simulationLoop:IsPaused())
	emitter.Parent = anchor
	emitter:Emit(PARTICLE_COUNT)

	self._burst = { Anchor = anchor, Emitter = emitter, AgeSeconds = 0 }
end

function DeathEffect._removeBurst(self: DeathEffect): ()
	local burst = self._burst
	if burst then
		burst.Anchor:Destroy()
		self._burst = nil
	end
end

function DeathEffect.BurstAndHideCharacter(self: DeathEffect): ()
	self:RestoreCharacter()
	self:_emitBurst(self._character:GetPivot().Position)
	self:_hideCharacter()
end

function DeathEffect.RestoreCharacter(self: DeathEffect): ()
	self:_removeBurst()
	self:_showCharacter()
end

function DeathEffect.IsBurstFinished(self: DeathEffect): boolean
	return self._burst == nil
end

function DeathEffect.Step(self: DeathEffect, dt: number): ()
	local burst = self._burst
	if not burst then
		return
	end

	burst.AgeSeconds += dt
	if burst.AgeSeconds >= DeathEffect.DurationSeconds then
		self:_removeBurst()
	end
end

function DeathEffect.Destroy(self: DeathEffect): ()
	local pausedConnection = self._pausedConnection
	if pausedConnection then
		pausedConnection:Disconnect()
	end
	self:RestoreCharacter()
	setmetatable(self :: any, nil)
end

return DeathEffect
