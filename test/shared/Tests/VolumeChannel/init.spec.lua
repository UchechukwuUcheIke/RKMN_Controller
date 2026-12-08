--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach
local afterEach = JestGlobals.afterEach

local VolumeChannel = require(ReplicatedStorage.Core.VolumeChannel)
local VolumeGroup = require(ReplicatedStorage.Core.Data.VolumeGroup)

describe("VolumeChannel", function()
	local parent
	local channel

	beforeEach(function()
		parent = Instance.new("Folder")
		channel = VolumeChannel.new(parent, VolumeGroup.Dialogue)
	end)

	afterEach(function()
		parent:Destroy()
	end)

	it("should create its SoundGroup under the given parent", function()
		expect(channel:GetSoundGroup().Parent).toBe(parent)
		expect(channel:GetSoundGroup().Name).toBe(VolumeGroup.Dialogue)
	end)

	it("should set the group's volume", function()
		channel:SetVolume(0.4)

		expect(channel:GetSoundGroup().Volume).toBeCloseTo(0.4)
	end)

	it("should never set a negative volume", function()
		channel:SetVolume(-1)

		expect(channel:GetSoundGroup().Volume).toBe(0)
	end)

	it("should silence the group while muted and restore the volume after", function()
		channel:SetVolume(0.6)

		channel:SetMuted(true)
		expect(channel:GetSoundGroup().Volume).toBe(0)

		channel:SetMuted(false)
		expect(channel:GetSoundGroup().Volume).toBeCloseTo(0.6)
	end)

	it("should remember a volume set while muted", function()
		channel:SetMuted(true)
		channel:SetVolume(0.3)
		expect(channel:GetSoundGroup().Volume).toBe(0)

		channel:SetMuted(false)

		expect(channel:GetSoundGroup().Volume).toBeCloseTo(0.3)
	end)

	it("should remove its SoundGroup when destroyed", function()
		local group = channel:GetSoundGroup()

		channel:Destroy()

		expect(group.Parent).toBeNil()
	end)
end)
