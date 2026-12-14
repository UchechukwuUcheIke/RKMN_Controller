--!strict
type SpawnRequestPacket = { OnServerEvent: any }

local CharacterLoader = {}

local function loadCharacter(player: any, loadingPlayers: { [any]: true }): ()
	loadingPlayers[player] = true
	local isLoaded, failure = pcall(function()
		player:LoadCharacter()
	end)
	loadingPlayers[player] = nil

	if not isLoaded then
		warn("Could not load a character:", failure)
	end
end

function CharacterLoader.Setup(spawnRequestPacket: SpawnRequestPacket): ()
	local loadingPlayers: { [any]: true } = {}

	spawnRequestPacket.OnServerEvent:Connect(function(player: any)
		local hasCharacter = player.Character ~= nil or loadingPlayers[player]
		if not hasCharacter then
			loadCharacter(player, loadingPlayers)
		end
	end)
end

return CharacterLoader
