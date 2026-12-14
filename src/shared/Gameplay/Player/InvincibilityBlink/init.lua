--!strict
local InvincibilityBlink = {}
InvincibilityBlink.__index = InvincibilityBlink

InvincibilityBlink.PhaseSeconds = 0.08

type InvincibilityBlinkData = {
	_character: Model,
	_isInvincible: () -> boolean,
	_secondsBlinking: number,
}

type InvincibilityBlinkPrototype = typeof(InvincibilityBlink)

export type InvincibilityBlink = typeof(setmetatable(
	{} :: InvincibilityBlinkData,
	{} :: InvincibilityBlinkPrototype
))

function InvincibilityBlink.new(character: Model, isInvincible: () -> boolean): InvincibilityBlink
	local data: InvincibilityBlinkData = {
		_character = character,
		_isInvincible = isInvincible,
		_secondsBlinking = 0,
	}

	return setmetatable(data, InvincibilityBlink)
end

-- LocalTransparencyModifier leaves Transparency alone, which the death effect saves and restores.
function InvincibilityBlink._setHidden(self: InvincibilityBlink, isHidden: boolean): ()
	local modifier = if isHidden then 1 else 0
	for _, descendant in self._character:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			(descendant :: any).LocalTransparencyModifier = modifier
		end
	end
end

function InvincibilityBlink._isInHiddenPhase(self: InvincibilityBlink): boolean
	return math.floor(self._secondsBlinking / InvincibilityBlink.PhaseSeconds) % 2 == 0
end

function InvincibilityBlink.Step(self: InvincibilityBlink, dt: number): ()
	if not self._isInvincible() then
		self._secondsBlinking = 0
		self:_setHidden(false)
		return
	end

	self:_setHidden(self:_isInHiddenPhase())
	self._secondsBlinking += dt
end

function InvincibilityBlink.Destroy(self: InvincibilityBlink): ()
	self:_setHidden(false)
	setmetatable(self :: any, nil)
end

return InvincibilityBlink
