--!strict
local Players = game:GetService("Players")
local PlayerPositionStore = require(script.Parent.PlayerPositionStore)

type PlayerPositionStore = PlayerPositionStore.PlayerPositionStore

local PlayerPositionRelay = {}

function PlayerPositionRelay.Setup(store: PlayerPositionStore, positionPacket: any): ()
	positionPacket.OnServerEvent:Connect(function(player: Player, position: Vector3)
		store:RecordPlayerPosition(player, position)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		store:ForgetPlayer(player)
	end)
end

return PlayerPositionRelay
