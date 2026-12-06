--!strict
local Team = require(game:GetService("ReplicatedStorage").Gameplay.Combat.Data.Team)

type Team = Team.Team

local TeamColors: { [Team]: Color3 } = {
	Player = Color3.fromRGB(70, 140, 255),
	Enemy = Color3.fromRGB(255, 70, 70),
	Neutral = Color3.fromRGB(200, 200, 200),
}

table.freeze(TeamColors)

return TeamColors
