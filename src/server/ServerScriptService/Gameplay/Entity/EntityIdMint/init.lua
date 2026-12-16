--!strict
local EntityIdMint = {}
EntityIdMint.__index = EntityIdMint

type EntityIdMintData = {
	_nextId: number,
}

type EntityIdMintPrototype = typeof(EntityIdMint)

export type EntityIdMint = typeof(setmetatable(
	{} :: EntityIdMintData,
	{} :: EntityIdMintPrototype
))

function EntityIdMint.new(firstId: number): EntityIdMint
	local data: EntityIdMintData = {
		_nextId = firstId,
	}

	return setmetatable(data, EntityIdMint)
end

function EntityIdMint.MintId(self: EntityIdMint): number
	local id = self._nextId
	self._nextId -= 1
	return id
end

return EntityIdMint
