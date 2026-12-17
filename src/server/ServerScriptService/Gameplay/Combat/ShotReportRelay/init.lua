--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatFolder = ReplicatedStorage.Gameplay.Combat
local Direction = require(ReplicatedStorage.Core.Data.Direction)
local Hurtbox = require(CombatFolder.Hurtbox.Hurtbox)
local ShotFiredPacket = require(CombatFolder.Network.ShotFiredPacket)
local ShotHitPacket = require(CombatFolder.Network.ShotHitPacket)
local WallQuery = require(CombatFolder.Projectile.WallQuery)
local XBuster = require(CombatFolder.Weapon.XBuster)
local XBusterLemon = require(CombatFolder.Weapon.XBusterLemon)
local PausableClock = require(script.Parent.Parent.Parent.Core.PausableClock)
local PlayerPositionStore = require(script.Parent.Parent.Player.PlayerPositionStore)
local ShotFireValidationRules = require(script.Parent.Data.ShotFireValidationRules)
local ShotFireValidator = require(script.Parent.ShotFireValidator)
local ShotHitApplier = require(script.Parent.ShotHitApplier)
local ShotHitValidator = require(script.Parent.ShotHitValidator)
local ShotRecorder = require(script.Parent.ShotRecorder)
local ShotRegistry = require(script.Parent.ShotRegistry)
local ShotValidationTolerances = require(script.Parent.Data.ShotValidationTolerances)
local ShotValidationVerdict = require(script.Parent.Data.ShotValidationVerdict)

type Hurtbox = Hurtbox.Hurtbox
type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore
type PausableClock = PausableClock.PausableClock
type ShotValidationVerdict = ShotValidationVerdict.ShotValidationVerdict
type EnemyHurtboxFinder = (enemyId: number) -> Hurtbox?

local SHOT_RETENTION_SLACK = 1
local FIRE_ALLOWANCE = 2
local MAX_ORIGIN_DISTANCE = 8
local HIT_TIME_TOLERANCE = 0.15
local HIT_DISTANCE_TOLERANCE = 2

local ShotReportRelay = {}

local function warnIfRejected(report: string, player: Player, shotId: number, verdict: ShotValidationVerdict): ()
	if verdict ~= ShotValidationVerdict.Accepted then
		warn(`Rejected {report} for shot {shotId} from {player.Name}: {verdict}`)
	end
end

function ShotReportRelay.Setup(
	findEnemyHurtbox: EnemyHurtboxFinder,
	clock: PausableClock,
	playerPositionStore: PlayerPositionStore
): ()
	local function findShooterPosition(player: Player): Vector2?
		local position: Vector3? = playerPositionStore:FindPlayerPosition(player)
		if position == nil then
			return nil
		end

		return Vector2.new(position.X, position.Y)
	end

	local function now(): number
		return clock:Now()
	end

	local registry = ShotRegistry.new(SHOT_RETENTION_SLACK, now)
	local fireRules = ShotFireValidationRules.new(XBuster.Cooldown, FIRE_ALLOWANCE, MAX_ORIGIN_DISTANCE)
	local fireValidator = ShotFireValidator.new(registry, fireRules, now)
	local hitTolerances = ShotValidationTolerances.new(HIT_TIME_TOLERANCE, HIT_DISTANCE_TOLERANCE)
	local hitValidator = ShotHitValidator.new(WallQuery.new(workspace), hitTolerances, now)
	local shotRecorder = ShotRecorder.new(registry, fireValidator, XBusterLemon, findShooterPosition)
	local hitApplier = ShotHitApplier.new(registry, hitValidator, findEnemyHurtbox)

	ShotFiredPacket.OnServerEvent:Connect(function(player: Player, shotId, origin, isFacingRight)
		local direction = if isFacingRight then Direction.Right else Direction.Left
		local verdict = shotRecorder:RecordShot(player, shotId, origin, direction)
		warnIfRejected("fire", player, shotId, verdict :: ShotValidationVerdict)
	end)

	ShotHitPacket.OnServerEvent:Connect(function(player: Player, shotId, enemyId)
		local verdict = hitApplier:ApplyHit(player, shotId, enemyId)
		warnIfRejected("hit", player, shotId, verdict :: ShotValidationVerdict)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		shotRecorder:ForgetPlayer(player)
	end)
end

return ShotReportRelay
