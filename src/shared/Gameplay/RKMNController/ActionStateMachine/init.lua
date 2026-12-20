--!strict

local ActionStateMachine = {}
ActionStateMachine.__index = ActionStateMachine

local StateTypes = require(game:GetService("ReplicatedStorage").Core.StateTypes)
local PlayerInputFacadeModule = require(game:GetService("ReplicatedStorage").Gameplay.Input.PlayerInput.PlayerInputFacade)

export type ActionStateMachine = typeof(setmetatable({} :: StateTypes.ActionStateMachineData, ActionStateMachine))

function ActionStateMachine.new(PlayerInput: PlayerInputFacadeModule.PlayerInputFacade): ActionStateMachine
    local self = setmetatable({}, ActionStateMachine)

    return self
end


return ActionStateMachine