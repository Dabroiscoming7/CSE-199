-- @ScriptType: LocalScript
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local label = script.Parent
local gameOverLabel = label.Parent:WaitForChild("GameOverLabel")
local baseHealth = ReplicatedStorage:WaitForChild("BaseHealth")
local gameOver = ReplicatedStorage:WaitForChild("GameOver")

local function update()
	label.Text = "Base HP: " .. baseHealth.Value
	gameOverLabel.Visible = gameOver.Value
end

baseHealth.Changed:Connect(update)
gameOver.Changed:Connect(update)
update()