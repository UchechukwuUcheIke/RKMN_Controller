--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.DevPackages.goodsignal)
local BaseState = require(ReplicatedStorage.Gameplay.RKMNController.BaseState)
local EnemyStateContext = require(script.Parent.EnemyStateContext)

type BaseState = BaseState.BaseState
type EnemyStateContext = EnemyStateContext.EnemyStateContext
type Signal = typeof(Signal.new())

local EnemyStateMachine = {}
EnemyStateMachine.__index = EnemyStateMachine

type EnemyStateMachineData = {
	Context: EnemyStateContext,
	CurrentStateId: string?,
	OnStateChanged: Signal,

	_states: { [string]: BaseState },
}

type EnemyStateMachinePrototype = typeof(EnemyStateMachine)

export type EnemyStateMachine = typeof(setmetatable(
	{} :: EnemyStateMachineData,
	{} :: EnemyStateMachinePrototype
))

function EnemyStateMachine.new(
	context: EnemyStateContext,
	states: { [string]: BaseState },
	initialStateId: string
): EnemyStateMachine
	local data: EnemyStateMachineData = {
		Context = context,
		CurrentStateId = nil,
		OnStateChanged = Signal.new(),

		_states = states,
	}

	local machine = setmetatable(data, EnemyStateMachine)
	machine:ChangeState(initialStateId)
	return machine
end

function EnemyStateMachine._currentState(self: EnemyStateMachine): BaseState?
	local currentStateId = self.CurrentStateId
	return if currentStateId then self._states[currentStateId] else nil
end

function EnemyStateMachine._exitCurrentState(self: EnemyStateMachine): ()
	local currentState = self:_currentState()
	if not currentState then
		return
	end

	self.Context.PreviousStateId = self.CurrentStateId
	currentState:OnExit(self :: any)
end

function EnemyStateMachine.ChangeState(self: EnemyStateMachine, newStateId: string): ()
	if self.CurrentStateId == newStateId then
		return
	end

	local newState = self._states[newStateId]
	assert(newState, `Enemy state not found: {newStateId}`)

	local previousStateId = self.CurrentStateId
	self:_exitCurrentState()
	self.CurrentStateId = newStateId
	newState:OnEnter(self :: any)
	self.OnStateChanged:Fire(newStateId, previousStateId)
end

function EnemyStateMachine.Update(self: EnemyStateMachine, dt: number): ()
	local currentState = self:_currentState()
	if currentState then
		currentState:OnStep(self :: any, dt)
	end
end

function EnemyStateMachine.Destroy(self: EnemyStateMachine): ()
	self.OnStateChanged:DisconnectAll()
end

return EnemyStateMachine
