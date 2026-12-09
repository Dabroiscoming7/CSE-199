-- @ScriptType: Script
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_HEALTH = 10
local STARTING_CASH = 350
local RESTART_DELAY = 10

local baseHealth = Instance.new("IntValue")
baseHealth.Name = "BaseHealth"
baseHealth.Value = MAX_HEALTH
baseHealth.Parent = ReplicatedStorage

local gameOver = Instance.new("BoolValue")
gameOver.Name = "GameOver"
gameOver.Value = false
gameOver.Parent = ReplicatedStorage

local enemiesFolder = workspace:WaitForChild("Enemies")
local towersFolder = workspace:WaitForChild("PlacedTowers")
local spawner = script.Parent:WaitForChild("WaveSpawner")

baseHealth.Changed:Connect(function(health)
	if health > 0 or gameOver.Value then
		return
	end

	gameOver.Value = true
	spawner.Disabled = true

	for _, enemy in ipairs(enemiesFolder:GetChildren()) do
		enemy:Destroy()
	end

	task.wait(RESTART_DELAY)

	for _, tower in ipairs(towersFolder:GetChildren()) do
		tower:Destroy()
	end

	for _, player in ipairs(Players:GetPlayers()) do
		local leaderstats = player:FindFirstChild("leaderstats")
		local cash = leaderstats and leaderstats:FindFirstChild("Cash")

		if cash and cash:IsA("IntValue") then
			cash.Value = STARTING_CASH
		else
			warn("Could not reset cash for " .. player.Name)
		end
	end

	baseHealth.Value = MAX_HEALTH
	gameOver.Value = false
	spawner.Disabled = false
end)