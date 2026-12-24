--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VisualizerFolder = script.Parent
local DebugFolder = VisualizerFolder.Parent
local BoxSpecification = require(VisualizerFolder.Data.BoxSpecification)
local BoxColors = require(DebugFolder.Data.BoxColors)
local DiagnosticCollisionQuery = require(DebugFolder.DiagnosticCollisionQuery)
local CastResult = require(ReplicatedStorage.Gameplay.RKMNController.CastResult)

type BoxSpecification = BoxSpecification.BoxSpecification
type DiagnosticCollisionQuery = DiagnosticCollisionQuery.DiagnosticCollisionQuery
type CastResult = CastResult.CastResult

const TRANSPARENCY = 0.5

local function colorFor(castResult: CastResult): Color3
	if castResult.Success then
		return BoxColors.CollisionSuccess
	end

	return BoxColors.CollisionFailure
end

local function addCastBoxSpecification(boxSpecifications: { BoxSpecification }, castResult: CastResult?): ()
	if not castResult then
		return
	end

	local bounds = castResult.CastBounds
	local visualizationColor: Color3 = colorFor(castResult)
	local boxSpecification = BoxSpecification.new(bounds.Center, bounds.Size, visualizationColor, TRANSPARENCY)
	table.insert(boxSpecifications, boxSpecification)
end

return function(collisionQuery: DiagnosticCollisionQuery): { BoxSpecification }
	local boxSpecifications: { BoxSpecification } = {}
	local snapshot = collisionQuery.Snapshot
	local sweepResolution = snapshot.SweepResolution

	addCastBoxSpecification(boxSpecifications, snapshot.GroundContactCheck)
	addCastBoxSpecification(boxSpecifications, snapshot.WallContactCheck)
	addCastBoxSpecification(boxSpecifications, sweepResolution and sweepResolution.CastResult)

	return boxSpecifications
end
