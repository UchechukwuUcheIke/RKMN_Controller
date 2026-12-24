--!strict
local VisualizerFolder = script.Parent
local BoxAdornmentPool = require(VisualizerFolder.BoxAdornmentPool)
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)

type BoxAdornmentPool = BoxAdornmentPool.BoxAdornmentPool
type BoxSpecification = BoxSpecification.BoxSpecification

local VisualizerRenderer = {}
VisualizerRenderer.__index = VisualizerRenderer

type VisualizerRendererData = {
	_pool: BoxAdornmentPool,
	_collectBoxes: () -> { BoxSpecification },
}

type VisualizerRendererPrototype = typeof(VisualizerRenderer)

export type VisualizerRenderer = typeof(setmetatable(
	{} :: VisualizerRendererData,
	{} :: VisualizerRendererPrototype
))

function VisualizerRenderer.new(world: WorldRoot, folderName: string, collectBoxes: () -> { BoxSpecification }): VisualizerRenderer
	local data: VisualizerRendererData = {
		_pool = BoxAdornmentPool.new(world, folderName),
		_collectBoxes = collectBoxes,
	}

	return setmetatable(data, VisualizerRenderer)
end

function VisualizerRenderer.Render(self: VisualizerRenderer): ()
	self._pool:DrawBoxes(self._collectBoxes())
end

function VisualizerRenderer.Hide(self: VisualizerRenderer): ()
	self._pool:Clear()
end

function VisualizerRenderer.Destroy(self: VisualizerRenderer): ()
	self._pool:Destroy()
	setmetatable(self :: any, nil)
end

return VisualizerRenderer
