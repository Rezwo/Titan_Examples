--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Titan = require(ReplicatedStorage.Titan)

-- 1. Define Data Type
type PlayerData = {
	Coins : number,
	Level : number,
	IsVip : boolean
}

-- 2. Define Schema
local DataSchema = Titan.Dictionary({
	Coins = Titan.UInt32():SetDefault(100),
	Level = Titan.UInt16():SetDefault(1),
	IsVip = Titan.Boolean():SetDefault(false)
})

-- 3. Initialize Engine
local GameStore = Titan.New({
	StoreName = "SimpleGameData_V1",
	Schema = DataSchema,
	MemoryExpirationSeconds = 300,
	WriteCooldownSeconds = 6,
	AutoSaveIntervalSeconds = 60
}) :: Titan.TitanEngine<PlayerData>

-- 4. Player Lifecycle
local function OnPlayerAdded(Player : Player)
	local Data = GameStore:ExpectData(Player.UserId)

	if Data then
		print(string.format("Loaded %s | Coins: %d | Level: %d", Player.Name, Data.Coins, Data.Level))
	else
		Player:Kick("Data failed to load")
	end
end

local function OnPlayerRemoving(Player : Player)
	GameStore:ReleaseData(Player.UserId)
	print("Saved data for " .. Player.Name)
end

Players.PlayerAdded:Connect(OnPlayerAdded)
Players.PlayerRemoving:Connect(OnPlayerRemoving)

game:BindToClose(function()
	for _, Player in Players:GetPlayers() do
		GameStore:ReleaseData(Player.UserId)
	end
end)

-- 5. Example Gameplay Loop (Give +100 Coins every 2 seconds)
task.spawn(function()
	while true do
		task.wait(2)

		for _, Player in Players:GetPlayers() do
			GameStore:UpdateData(Player.UserId, function(Data : PlayerData)
				Data.Coins += 100
				return true -- Return true to save changes
			end)
		end
	end
end)