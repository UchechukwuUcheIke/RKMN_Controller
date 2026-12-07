--!strict
local CombatWidget = {}
CombatWidget.__index = CombatWidget

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WidgetsFolder = script.Parent
local DataRow = require(WidgetsFolder.DataRow)
local CombatRecorder = require(WidgetsFolder.Parent.CombatRecorder)
local CombatSimulation = require(ReplicatedStorage.Gameplay.Combat.CombatSimulation)

type DataRow = DataRow.DataRow
type CombatRecorder = CombatRecorder.CombatRecorder
type CombatSimulation = CombatSimulation.CombatSimulation

const NONE_TEXT = "None"

type CombatWidgetData = {
	IsMounted: boolean,
	_combatSimulation: CombatSimulation,
	_recorder: CombatRecorder,
	_canvas: Frame,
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
	local data = {
		IsMounted = false,
		_combatSimulation = combatSimulation,
		_recorder = recorder,
	} :: CombatWidgetData

	local self = setmetatable(data, CombatWidget)
	self:_createUI()

	return self
end

function CombatWidget.MountTo(self: CombatWidget, parent: Instance): ()
	self._canvas.Parent = parent
	self.IsMounted = true
end

function CombatWidget.Dismount(self: CombatWidget): ()
	self._canvas.Parent = nil
	self.IsMounted = false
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

function CombatWidget.Destroy(self: CombatWidget): ()
	self._canvas:Destroy()
	setmetatable(self :: any, nil)
	table.freeze(self)
end

function CombatWidget._createDataRows(self: CombatWidget): ()
	self._hitboxCountRow = self:_createRow("Hitboxes", "0")
	self._hurtboxCountRow = self:_createRow("Hurtboxes", "0")
	self._projectileCountRow = self:_createRow("Projectiles", "0")
	self._lastHitRow = self:_createRow("Last Hit", NONE_TEXT)
	self._lastDespawnRow = self:_createRow("Last Despawn", NONE_TEXT)
end

function CombatWidget._createRow(self: CombatWidget, label: string, initialValue: string): DataRow
	local row = DataRow.new(label, initialValue)
	row:MountTo(self._canvas)
	return row
end

function CombatWidget._createCanvas(self: CombatWidget): ()
	self._canvas = Instance.new("Frame")
	self._canvas.Name = "CombatWidget"
	self._canvas.BackgroundTransparency = 1
end

function CombatWidget._createListLayout(self: CombatWidget): ()
	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = self._canvas
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.ItemLineAlignment = Enum.ItemLineAlignment.Automatic
	listLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
	listLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
end

function CombatWidget._createUI(self: CombatWidget): ()
	self:_createCanvas()
	self:_createListLayout()
	self:_createDataRows()
end

table.freeze(CombatWidget)

return CombatWidget
