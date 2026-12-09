-- @ScriptType: Script
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local enemiesFolder = workspace:WaitForChild("Enemies")
local towersFolder = workspace:WaitForChild("PlacedTowers")

PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Enemies")
PhysicsService:RegisterCollisionGroup("Towers")
PhysicsService:CollisionGroupSetCollidable("Players", "Enemies", false)
PhysicsService:CollisionGroupSetCollidable("Enemies", "Enemies", false)
PhysicsService:CollisionGroupSetCollidable("Players", "Towers", false)
PhysicsService:CollisionGroupSetCollidable("Towers", "Towers", false)
PhysicsService:CollisionGroupSetCollidable("Enemies", "Towers", false)

local function setGroup(model, group)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CollisionGroup = group
		end
	end
	
	-- Catches parts that were added later
	model.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			d.CollisionGroup = group
		end
	end)
end

enemiesFolder.ChildAdded:Connect(function(enemy)
	setGroup(enemy, "Enemies")
end)

for _, enemy in ipairs(enemiesFolder:GetChildren()) do
	setGroup(enemy, "Enemies")
end

towersFolder.ChildAdded:Connect(function(tower)
	setGroup(tower, "Towers")
end)

for _, tower in ipairs(towersFolder:GetChildren()) do
	setGroup(tower, "Towers")
end

local function onPlayer(player)
	player.CharacterAdded:Connect(function(character)
		setGroup(character, "Players")
	end)
	if player.Character then
		setGroup(player.Character, "Players")
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayer(player)
end