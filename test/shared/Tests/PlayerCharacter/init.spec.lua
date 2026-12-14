--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local it = JestGlobals.it
local expect = JestGlobals.expect
local beforeEach = JestGlobals.beforeEach

local PlayerCharacter = require(ReplicatedStorage.Gameplay.Player.PlayerCharacter)

const FRAME = 1 / 60

local function makeRecorder(calls, owner, names)
	local fake = {}
	for _, name in names do
		fake[name] = function(_, value)
			table.insert(calls, `{owner}.{name} {value}`)
		end
	end
	return fake
end

describe("PlayerCharacter", function()
	local calls
	local playerCharacter

	beforeEach(function()
		calls = {}
		playerCharacter = PlayerCharacter.new({
			Dialogue = makeRecorder(calls, "dialogue", { "Step", "Destroy" }),
			Combat = makeRecorder(calls, "combat", { "Destroy" }),
			Checkpoints = makeRecorder(calls, "checkpoints", { "Step", "Destroy" }),
			Respawn = makeRecorder(calls, "respawn", { "Step", "Destroy" }),
			DeathEffect = makeRecorder(calls, "effect", { "Step", "Destroy" }),
			ScreenFade = makeRecorder(calls, "fade", { "Step", "Destroy" }),
		})
	end)

	it("should step every part, with the effects after the respawn", function()
		playerCharacter:Step(FRAME)

		expect(calls).toEqual({
			`dialogue.Step {FRAME}`,
			"checkpoints.Step nil",
			`respawn.Step {FRAME}`,
			`effect.Step {FRAME}`,
			`fade.Step {FRAME}`,
		})
	end)

	it("should destroy every part", function()
		playerCharacter:Destroy()

		expect(calls).toEqual({
			"dialogue.Destroy nil",
			"combat.Destroy nil",
			"checkpoints.Destroy nil",
			"respawn.Destroy nil",
			"effect.Destroy nil",
			"fade.Destroy nil",
		})
	end)
end)
