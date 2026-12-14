--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local DataFolder = CombatFolder.Data
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local DamageTemplate = require(DataFolder.DamageTemplate)
local Hitbox = require(CombatFolder.Hitbox.Hitbox)
local ModelBox = require(CombatFolder.Model.ModelBox)
local Team = require(DataFolder.Team)

type Direction = Direction.Direction
type DamageTemplate = DamageTemplate.DamageTemplate
type Hitbox = Hitbox.Hitbox
type ModelBox = ModelBox.ModelBox
type Team = Team.Team

local ModelHitbox = {}
ModelHitbox.__index = ModelHitbox

export type ModelHitboxConfig = {
	OwnerId: number,
	Team: Team,
	Damage: DamageTemplate,
	Direction: Direction,
	OnHit: Hitbox.OnHitCallback?,
	Enabled: boolean?,
	HitsRepeatedly: boolean?,
}

type ModelHitboxData = {
	Hitbox: Hitbox,

	_box: ModelBox,
}

type ModelHitboxPrototype = typeof(ModelHitbox)

export type ModelHitbox = typeof(setmetatable(
	{} :: ModelHitboxData,
	{} :: ModelHitboxPrototype
))

function ModelHitbox.new(model: Model, config: ModelHitboxConfig): ModelHitbox
	local box = ModelBox.new(model)

	local data: ModelHitboxData = {
		Hitbox = Hitbox.new({
			OwnerId = config.OwnerId,
			Team = config.Team,
			Center = box:GetCenter(),
			Size = box.Size,
			Damage = config.Damage,
			Direction = config.Direction,
			OnHit = config.OnHit,
			Enabled = config.Enabled,
			HitsRepeatedly = config.HitsRepeatedly,
		}),

		_box = box,
	}

	return setmetatable(data, ModelHitbox)
end

function ModelHitbox.Update(self: ModelHitbox): ()
	self.Hitbox:MoveTo(self._box:GetCenter())
end

return ModelHitbox
