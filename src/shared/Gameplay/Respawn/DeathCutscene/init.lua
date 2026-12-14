--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RespawnFolder = ReplicatedStorage.Gameplay.Respawn
local DeathEffect = require(RespawnFolder.DeathEffect)
local GameOverMessage = require(RespawnFolder.GameOverMessage)
local ScreenFade = require(RespawnFolder.ScreenFade)

type DeathEffect = DeathEffect.DeathEffect
type GameOverMessage = GameOverMessage.GameOverMessage
type ScreenFade = ScreenFade.ScreenFade

local DeathCutscene = {}
DeathCutscene.__index = DeathCutscene

DeathCutscene.HoldSeconds = 0.2
DeathCutscene.FadeOutSeconds = 0.45
DeathCutscene.FadeInSeconds = 0.3
DeathCutscene.GameOverSeconds = 2

export type DeathCutsceneDependencies = {
	Effect: DeathEffect,
	Fade: ScreenFade,
	Message: GameOverMessage,
}

type DeathCutsceneData = {
	_dependencies: DeathCutsceneDependencies,
	_holdSecondsLeft: number?,
	_gameOverSecondsLeft: number?,
}

type DeathCutscenePrototype = typeof(DeathCutscene)

export type DeathCutscene = typeof(setmetatable(
	{} :: DeathCutsceneData,
	{} :: DeathCutscenePrototype
))

function DeathCutscene.new(dependencies: DeathCutsceneDependencies): DeathCutscene
	local data: DeathCutsceneData = {
		_dependencies = dependencies,
		_holdSecondsLeft = nil,
		_gameOverSecondsLeft = nil,
	}

	return setmetatable(data, DeathCutscene)
end

function DeathCutscene.Play(self: DeathCutscene, isGameOver: boolean): ()
	self._holdSecondsLeft = DeathCutscene.HoldSeconds
	self._gameOverSecondsLeft = if isGameOver then DeathCutscene.GameOverSeconds else nil
	self._dependencies.Effect:BurstAndHideCharacter()
end

function DeathCutscene._holdBeforeFading(self: DeathCutscene, holdSecondsLeft: number, dt: number): ()
	local secondsLeft = holdSecondsLeft - dt
	if secondsLeft > 0 then
		self._holdSecondsLeft = secondsLeft
		return
	end

	self._holdSecondsLeft = nil
	self._dependencies.Fade:FadeToBlack(DeathCutscene.FadeOutSeconds)
end

function DeathCutscene._showGameOver(self: DeathCutscene, gameOverSecondsLeft: number, dt: number): ()
	self._dependencies.Message:Show()

	local secondsLeft = gameOverSecondsLeft - dt
	self._gameOverSecondsLeft = if secondsLeft > 0 then secondsLeft else nil
end

function DeathCutscene._isScreenBlack(self: DeathCutscene): boolean
	return self._holdSecondsLeft == nil and self._dependencies.Fade:IsBlack()
end

function DeathCutscene.Step(self: DeathCutscene, dt: number): ()
	self._dependencies.Effect:Step(dt)
	self._dependencies.Fade:Step(dt)

	local holdSecondsLeft = self._holdSecondsLeft
	if holdSecondsLeft and self._dependencies.Effect:IsBurstFinished() then
		self:_holdBeforeFading(holdSecondsLeft, dt)
	end

	local gameOverSecondsLeft = self._gameOverSecondsLeft
	if gameOverSecondsLeft and self:_isScreenBlack() then
		self:_showGameOver(gameOverSecondsLeft, dt)
	end
end

function DeathCutscene.IsFinished(self: DeathCutscene): boolean
	return self._gameOverSecondsLeft == nil and self:_isScreenBlack()
end

function DeathCutscene.End(self: DeathCutscene): ()
	self._holdSecondsLeft = nil
	self._gameOverSecondsLeft = nil
	self._dependencies.Message:Hide()
	self._dependencies.Effect:RestoreCharacter()
	self._dependencies.Fade:FadeBackIn(DeathCutscene.FadeInSeconds)
end

function DeathCutscene.Destroy(self: DeathCutscene): ()
	self._dependencies.Effect:Destroy()
	self._dependencies.Fade:Destroy()
	self._dependencies.Message:Destroy()
	setmetatable(self :: any, nil)
end

return DeathCutscene
