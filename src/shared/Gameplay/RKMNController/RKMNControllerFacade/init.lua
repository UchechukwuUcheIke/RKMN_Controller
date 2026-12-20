--!strict
local RKMNControllerFacade = {}
RKMNControllerFacade.__index = RKMNControllerFacade

local RKMNControllerFolder = script.Parent
local TimerRegistry = require(RKMNControllerFolder.TimerRegistry)
local CollisionQueryFacade = require(RKMNControllerFolder.CollisionQuery.CollisionQueryFacade)
local PlayerInputFacade = require(game:GetService("ReplicatedStorage").Gameplay.Input.PlayerInput.PlayerInputFacade)
local StateMachineContext = require(RKMNControllerFolder.StateMachineContext)
local PlayerMovementStateMachine = require(RKMNControllerFolder.PlayerMovementStateMachine)
local PhysicsResolverFacade = require(RKMNControllerFolder.PhysicsResolver.PhysicsResolverFacade)
local AnimationControllerFacade = require(RKMNControllerFolder.AnimationController.AnimationControllerFacade)
local SFXEmitterFacade = require(game:GetService("ReplicatedStorage").Gameplay.SFXEmitter.SFXEmitterFacade)

local MovementState = require(RKMNControllerFolder.MovementStateIDs)


type TimerRegistry = TimerRegistry.TimerRegistry
type CollisionQueryFacade = CollisionQueryFacade.CollisionQueryFacade
type PlayerInputFacade = PlayerInputFacade.PlayerInputFacade
type PlayerMovementStateMachine = PlayerMovementStateMachine.PlayerMovementStateMachine
type PhysicsResolverFacade = PhysicsResolverFacade.PhysicsResolverFacade
type AnimationControllerFacade = AnimationControllerFacade.AnimationControllerFacade
type SFXEmitterFacade = SFXEmitterFacade.SFXEmitterFacade

type RKMNControllerFacadeData = {
    _inputEnabled: boolean,

    TimerRegistry: TimerRegistry,
    CollisionQuery: CollisionQueryFacade,
    PlayerInput: PlayerInputFacade,
    PlayerMovementStateMachine: PlayerMovementStateMachine,
    PhysicsResolver: PhysicsResolverFacade,
    AnimationController: AnimationControllerFacade,
    SFXEmitter: SFXEmitterFacade,
}

type StateMachineContext = StateMachineContext.StateMachineContext
type StateMachineContextDependencies = StateMachineContext.StateMachineContextDependencies

export type RKMNControllerFacadeDependencies = {
    TimerRegistry: TimerRegistry,
    CollisionQuery: CollisionQueryFacade,
    PlayerInput: PlayerInputFacade,
    PlayerMovementStateMachine: PlayerMovementStateMachine,
    PhysicsResolver: PhysicsResolverFacade,
    AnimationController: AnimationControllerFacade,
    SFXEmitter: SFXEmitterFacade,
}

export type RKMNControllerFacade = typeof(setmetatable({} :: RKMNControllerFacadeData, RKMNControllerFacade))

function RKMNControllerFacade.new(dependencies: RKMNControllerFacadeDependencies): RKMNControllerFacade
    local self = {}

    self._inputEnabled = true
    self.TimerRegistry = dependencies.TimerRegistry
    self.CollisionQuery = dependencies.CollisionQuery
    self.PlayerInput = dependencies.PlayerInput
    self.PhysicsResolver = dependencies.PhysicsResolver
    self.PlayerMovementStateMachine = dependencies.PlayerMovementStateMachine
    self.AnimationController = dependencies.AnimationController
    self.SFXEmitter = dependencies.SFXEmitter

    setmetatable(self, RKMNControllerFacade)
    return self
end

function RKMNControllerFacade.Update(self: RKMNControllerFacade, deltaTime: number): ()
    self.TimerRegistry:Step(deltaTime)
    self.PlayerInput:Poll(deltaTime)
    self.CollisionQuery:UpdateState()
    self.PlayerMovementStateMachine:Update(deltaTime)
    self.PhysicsResolver:Resolve(deltaTime)
    self.AnimationController:Update(deltaTime)
end

function RKMNControllerFacade.Reset(self: RKMNControllerFacade): ()
	self.PlayerMovementStateMachine:ChangeState(MovementState.Idle)
	self.TimerRegistry:FlushAll()
end

function RKMNControllerFacade.Stun(self: RKMNControllerFacade): ()
	self.PlayerMovementStateMachine:ChangeState(MovementState.Stun)
end

function RKMNControllerFacade.RespawnAt(self: RKMNControllerFacade, position: Vector3): ()
	self:Reset()
	self.PhysicsResolver:TeleportTo(position)
end

function RKMNControllerFacade.IsInputEnabled(self: RKMNControllerFacade): boolean
    return self._inputEnabled
end


function RKMNControllerFacade.SetInputEnabled(self: RKMNControllerFacade, isEnabled: boolean)
	self._inputEnabled = isEnabled
	self.PlayerInput:SetEnabled(isEnabled)
end

function RKMNControllerFacade.Destroy(self: RKMNControllerFacade)	
	self.AnimationController:Destroy()
	self.SFXEmitter:Destroy()
	self.PhysicsResolver:Destroy()
	self.PlayerMovementStateMachine:Destroy()
	self.CollisionQuery:Destroy()
end


return RKMNControllerFacade