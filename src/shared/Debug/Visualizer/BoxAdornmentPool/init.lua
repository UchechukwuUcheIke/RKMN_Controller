--!strict
local BoxSpecification = require(script.Parent.Data.BoxSpecification)

type BoxSpecification = BoxSpecification.BoxSpecification

local BoxAdornmentPool = {}
BoxAdornmentPool.__index = BoxAdornmentPool

const DEPTH = 1
const Z_INDEX = 10

type BoxAdornmentPoolData = {
	_folder: Folder,
	_boxes: { BoxHandleAdornment },
}

type BoxAdornmentPoolPrototype = typeof(BoxAdornmentPool)

export type BoxAdornmentPool = typeof(setmetatable(
	{} :: BoxAdornmentPoolData,
	{} :: BoxAdornmentPoolPrototype
))

local function createFolder(world: WorldRoot, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = world

	return folder
end

local function createBox(parent: Folder): BoxHandleAdornment
	local box = Instance.new("BoxHandleAdornment")
	box.ZIndex = Z_INDEX
	box.AlwaysOnTop = true
	box.Adornee = workspace.Terrain
	box.Visible = false
	box.Parent = parent

	return box
end

function BoxAdornmentPool.new(world: WorldRoot, name: string): BoxAdornmentPool
	local data: BoxAdornmentPoolData = {
		_folder = createFolder(world, name),
		_boxes = {},
	}

	return setmetatable(data, BoxAdornmentPool)
end

function BoxAdornmentPool._getBox(self: BoxAdornmentPool, index: number): BoxHandleAdornment
	local box = self._boxes[index]
	if not box then
		box = createBox(self._folder)
		self._boxes[index] = box
	end

	return box
end

local function applySpecificationToBox(box: BoxHandleAdornment, specification: BoxSpecification): ()
	box.Size = Vector3.new(specification.Size.X, specification.Size.Y, DEPTH)
	box.CFrame = CFrame.new(specification.Center.X, specification.Center.Y, 0)
	box.Color3 = specification.Color
	box.Transparency = specification.Transparency
	box.Visible = true
end

function BoxAdornmentPool._hideBoxesFromPoolIndex(self: BoxAdornmentPool, firstIndex: number): ()
	for index = firstIndex, #self._boxes do
		self._boxes[index].Visible = false
	end
end

function BoxAdornmentPool.DrawBoxes(self: BoxAdornmentPool, boxSpecifications: { BoxSpecification }): ()
	for index, specification in boxSpecifications do
		local box = self:_getBox(index)
		applySpecificationToBox(box, specification)
	end

	self:_hideBoxesFromPoolIndex(#boxSpecifications + 1)
end

function BoxAdornmentPool.Clear(self: BoxAdornmentPool): ()
	self:_hideBoxesFromPoolIndex(1)
end

function BoxAdornmentPool.Destroy(self: BoxAdornmentPool): ()
	self._folder:Destroy()
	table.clear(self._boxes)
	setmetatable(self :: any, nil)
end

return BoxAdornmentPool
