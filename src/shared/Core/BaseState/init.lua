--!strict
local ParentDirectory = script.Parent
local StateTypes = require(ParentDirectory:WaitForChild("StateTypes"))

local BaseState = {}
BaseState.__index = BaseState

type StateMachine = StateTypes.StateMachine

export type BaseState = StateTypes.BaseState

function BaseState.new(id: string): BaseState
	local self = setmetatable({
		Id = id,
	}, BaseState)

	return (self :: any) :: BaseState
end

function BaseState.OnEnter(self: BaseState, stateMachine: StateMachine): () end
function BaseState.OnStep(self: BaseState, stateMachine: StateMachine, dt: number): () end
function BaseState.OnExit(self: BaseState, stateMachine: StateMachine): () end

table.freeze(BaseState)

return BaseState
