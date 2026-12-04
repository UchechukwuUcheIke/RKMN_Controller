--!strict
local Shot = require(script.Parent.Data.Shot)
local ShotConfig = require(script.Parent.Data.ShotConfig)

type Shot = Shot.Shot
type ShotConfig = ShotConfig.ShotConfig
type PlayerShots = { [number]: Shot }

local ShotRegistry = {}
ShotRegistry.__index = ShotRegistry

type ShotRegistryData = {
	_retentionSlack: number,
	_clock: () -> number,
	_shotsByPlayer: { [Player]: PlayerShots },
}

type ShotRegistryPrototype = typeof(ShotRegistry)

export type ShotRegistry = typeof(setmetatable(
	{} :: ShotRegistryData,
	{} :: ShotRegistryPrototype
))

function ShotRegistry.new(retentionSlack: number, clock: (() -> number)?): ShotRegistry
	local data: ShotRegistryData = {
		_retentionSlack = retentionSlack,
		_clock = clock or os.clock,
		_shotsByPlayer = {},
	}

	return setmetatable(data, ShotRegistry)
end

function ShotRegistry._removeExpiredShots(self: ShotRegistry, shots: PlayerShots): ()
	local now = self._clock()
	local retentionSlack = self._retentionSlack
	for shotId, shot in shots do
		local isExpired = now - shot.FiredAt > shot.Definition.Lifetime + retentionSlack
		if isExpired then
			shots[shotId] = nil
		end
	end
end

function ShotRegistry._getPlayerShots(self: ShotRegistry, player: Player): PlayerShots
	local shots = self._shotsByPlayer[player]
	if not shots then
		shots = {}
		self._shotsByPlayer[player] = shots
	end

	return shots
end

function ShotRegistry.RegisterShot(self: ShotRegistry, player: Player, config: ShotConfig): boolean
	local playerShots = self:_getPlayerShots(player)

	self:_removeExpiredShots(playerShots)
	
	local isShotAlreadyRegistered = playerShots[config.ShotId] ~= nil
	if isShotAlreadyRegistered then
		return false
	end

	playerShots[config.ShotId] = Shot.new(config, self._clock())
	return true
end

function ShotRegistry.FindShotByPlayerAndShotId(self: ShotRegistry, player: Player, shotId: number): Shot?
	local shots = self._shotsByPlayer[player]
	if not shots then
		return nil
	end

	self:_removeExpiredShots(shots)
	return shots[shotId]
end

function ShotRegistry.RecordHit(self: ShotRegistry, player: Player, shotId: number, enemyId: number): ()
	local playerShots = self:_getPlayerShots(player)
	local shot = playerShots[shotId]
	assert(shot, `No shot {shotId} to record a hit on`)

	shot.HitCount += 1
	shot.HitEnemyIds[enemyId] = true
end

function ShotRegistry.ForgetPlayer(self: ShotRegistry, player: Player): ()
	self._shotsByPlayer[player] = nil
end

return ShotRegistry
