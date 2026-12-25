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
			Hurtbox = makeRecorder(calls, "hurtbox", { "Step", "Destroy" }),
			Respawn = makeRecorder(calls, "respawn", { "Step", "Destroy" }),
			Blink = makeRecorder(calls, "blink", { "Step", "Destroy" }),
			HealthBar = makeRecorder(calls, "healthBar", { "Destroy" }),
			DeathCutscene = makeRecorder(calls, "cutscene", { "Step", "Destroy" }),
			DebugTool = makeRecorder(calls, "debugTool", { "Destroy" }),
		})
	end)

	it("should step every part, with the cutscene after the respawn", function()
		playerCharacter:Step(FRAME)

		expect(calls).toEqual({
			`dialogue.Step {FRAME}`,
			"checkpoints.Step nil",
			`hurtbox.Step {FRAME}`,
			"respawn.Step nil",
			`blink.Step {FRAME}`,
			`cutscene.Step {FRAME}`,
		})
	end)

	it("should destroy every part", function()
		playerCharacter:Destroy()

		expect(calls).toEqual({
			"debugTool.Destroy nil",
			"dialogue.Destroy nil",
			"combat.Destroy nil",
			"checkpoints.Destroy nil",
			"hurtbox.Destroy nil",
			"respawn.Destroy nil",
			"blink.Destroy nil",
			"healthBar.Destroy nil",
			"cutscene.Destroy nil",
		})
	end)
end)
