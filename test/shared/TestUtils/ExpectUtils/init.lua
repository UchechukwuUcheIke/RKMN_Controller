--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local expect = JestGlobals.expect

local ExpectUtils = {}

local DEFAULT_PRECISION = 3

function ExpectUtils.expectVector3CloseTo(actual: Vector3, expected: Vector3, precision: number?)
    local digits = precision or DEFAULT_PRECISION
    expect(actual.X).toBeCloseTo(expected.X, digits)
    expect(actual.Y).toBeCloseTo(expected.Y, digits)
    expect(actual.Z).toBeCloseTo(expected.Z, digits)
end

return ExpectUtils
