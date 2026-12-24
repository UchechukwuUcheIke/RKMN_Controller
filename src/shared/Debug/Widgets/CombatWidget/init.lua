--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WidgetsFolder = script.Parent
local Widget = require(WidgetsFolder.Widget)
local DataRow = require(WidgetsFolder.DataRow)
local CombatRecorder = require(WidgetsFolder.Parent.CombatRecorder)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)

local CombatWidget = setmetatable({}, { __index = Widget })
CombatWidget.__index = CombatWidget

type DataRow = DataRow.DataRow
type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation

const NONE_TEXT = "None"

type CombatWidgetData = Widget.WidgetData & {
	_combatSimulation: CombatSimulation,
	_recorder: CombatRecorder,
	_hitboxCountRow: DataRow,
	_hurtboxCountRow: DataRow,
	_projectileCountRow: DataRow,
	_lastHitRow: DataRow,
	_lastDespawnRow: DataRow,
}

type CombatWidgetPrototype = typeof(CombatWidget)

export type CombatWidget = typeof(setmetatable(
	{} :: CombatWidgetData,
	{} :: CombatWidgetPrototype
))

function CombatWidget.new(combatSimulation: CombatSimulation, recorder: CombatRecorder): CombatWidget
	local self = setmetatable(Widget.new("CombatWidget", "COMBAT") :: any, CombatWidget) :: CombatWidget
	self._combatSimulation = combatSimulation
	self._recorder = recorder
	self:_createDataRows()

	return self
end

local function describeLastHit(recorder: CombatRecorder): string
	local lastHit = recorder:GetLastHit()
	if not lastHit then
		return NONE_TEXT
	end

	return string.format("%s @ %.2f", lastHit.Result, lastHit.ContactFraction)
end

function CombatWidget.Render(self: CombatWidget): ()
	local simulation = self._combatSimulation
	self._hitboxCountRow:UpdateValue(tostring(#simulation.HitboxRegistry:GetEnabledHitboxes()))
	self._hurtboxCountRow:UpdateValue(tostring(#simulation.HurtboxRegistry:GetEnabledHurtboxes()))
	self._projectileCountRow:UpdateValue(tostring(#simulation.Projectiles:GetActiveProjectiles()))
	self._lastHitRow:UpdateValue(describeLastHit(self._recorder))
	self._lastDespawnRow:UpdateValue(tostring(self._recorder:GetLastDespawnOutcome() or NONE_TEXT))
end

function CombatWidget._createDataRows(self: CombatWidget): ()
	self._hitboxCountRow = self:AddRow("Hitboxes", "0")
	self._hurtboxCountRow = self:AddRow("Hurtboxes", "0")
	self._projectileCountRow = self:AddRow("Projectiles", "0")
	self._lastHitRow = self:AddRow("Last Hit", NONE_TEXT)
	self._lastDespawnRow = self:AddRow("Last Despawn", NONE_TEXT)
end

table.freeze(CombatWidget)

return CombatWidget
