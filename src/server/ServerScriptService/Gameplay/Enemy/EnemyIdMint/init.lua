--!strict
local EnemyIdMint = {}
EnemyIdMint.__index = EnemyIdMint

type EnemyIdMintData = {
	_nextId: number,
}

type EnemyIdMintPrototype = typeof(EnemyIdMint)

export type EnemyIdMint = typeof(setmetatable(
	{} :: EnemyIdMintData,
	{} :: EnemyIdMintPrototype
))

function EnemyIdMint.new(firstId: number): EnemyIdMint
	local data: EnemyIdMintData = {
		_nextId = firstId,
	}

	return setmetatable(data, EnemyIdMint)
end

function EnemyIdMint.MintId(self: EnemyIdMint): number
	local id = self._nextId
	self._nextId -= 1
	return id
end

return EnemyIdMint
