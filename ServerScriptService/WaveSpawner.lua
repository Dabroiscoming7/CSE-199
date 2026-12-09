-- @ScriptType: Script
local ServerStorage = game:GetService("ServerStorage")

local enemyTemplates = ServerStorage:WaitForChild("Enemies")
local enemiesFolder = workspace:WaitForChild("Enemies")
local waypoints = workspace:WaitForChild("Waypoints")

local INTERMISSION = 4

local waves = {
	{
		{ enemy = "BasicEnemy", count = 5, delay = 1.5},
	},
	{
		{ enemy = "BasicEnemy", count = 8, delay = 0.9},
	},
	{
		{ enemy = "FastEnemy", count = 8, delay = 0.5},
	},
	{
		{ enemy = "BasicEnemy", count = 5, delay = 0.5},
		{ enemy = "SlowEnemy", count = 5, delay = 0.75},
	},
	{
		{ enemy = "SlowEnemy", count = 5, delay = 0.5},
		{ enemy = "BasicEnemy", count = 5, delay = 0.5},
		{ enemy = "FastEnemy", count = 5, delay = 0.5},
	},
	{
		{ enemy = "ToughEnemy", count = 10, delay = 1},
	},
	{
		{ enemy = "ToughEnemy", count = 6, delay = 0.45},
		{ enemy = "BasicBoss", count = 1, delay = 1},
		{ enemy = "SlowEnemy", count = 10, delay = 3},
	},
	{
		{ enemy = "BasicEnemy", count = 8, delay = 0.1},
		{ enemy = "BasicBoss", count = 2, delay = 1},
	},
	{
		{ enemy = "RustedEnemy", count = 10, delay = 0.1},
	},
	{
		{ enemy = "ElectricEnemy", count = 8, delay = 0.8},
	},
	{
		{ enemy = "ElectricEnemy", count = 10, delay = 0.6},
		{ enemy = "BasicBoss", count = 1, delay = 1},
	},
	{
		{ enemy = "RustedEnemy", count = 10, delay = 0.35},
		{ enemy = "ToughEnemy", count = 10, delay = 0.1, pause = 5},
		{ enemy = "BasicBoss", count = 1, delay = 0.2},
	},
	{
		{ enemy = "ToughBrute", count = 1, delay = 1},
	},
	{
		{ enemy = "BasicBoss", count = 5, delay = 0.5, pause = 3},
		{ enemy = "ToughEnemy", count = 10, delay = 0.1},
		{ enemy = "ToughBrute", count = 1, delay = 0},
	},
	{
		{ enemy = "ElectricEnemy", count = 10, delay = 0.15},
		{ enemy = "ToughBrute", count = 1, delay = 0.1},
		{ enemy = "BasicBoss", count = 5, delay = 0.25},
	},
	{
		{ enemy = "ToughBrute", count = 2, delay = 2.5},
	},
	{
		{ enemy = "ToughEnemy", count = 100, delay = 0.2},
	},
	{
		{ enemy = "ToughEnemy", count = 10, delay = 0.1},
		{ enemy = "ToughBrute", count = 1, delay = 0.1},
		{ enemy = "BasicBoss", count = 10, delay = 0.1},
	},
	{
		{ enemy = "ElectricBoss", count = 1, delay = 0},
	},
	{
		{ enemy = "ToughBrute", count = 1, delay = 0.1},
		{ enemy = "ElectricEnemy", count = 10, delay = 0.3},
		{ enemy = "ElectricBoss", count = 1, delay = 0.1},
	},
	{
		{ enemy = "MegaEnemy", count = 3, delay = 3},
	},
	{
		{ enemy = "ToughBrute", count = 10, delay = 0.25},
	},
	{
		{ enemy = "MegaEnemy", count = 2, delay = 0.3},
	},
	{
		{ enemy = "GuardEnemy", count = 4, delay = 3, pause = 5},
		{ enemy = "ElectricKing", count = 1, delay = 0, pause = 2},
		{ enemy = "ElectricEnemy", count = 20, delay = 0.2, pause = 2},
		{ enemy = "MegaEnemy", count = 3, delay = 1},
	},
}

local function spawnEnemy(name)
	local template = enemyTemplates:FindFirstChild(name)
	if not template then
		warn("Enemy template not found:", name)
		return
	end
	
	local enemy = template:Clone()
	local start = waypoints:WaitForChild("1")
	enemy:PivotTo(start.CFrame + Vector3.new(0, 3, 0))
	enemy.Parent = enemiesFolder
	enemy:WaitForChild("HumanoidRootPart"):SetNetworkOwner(nil)
	
	local humanoid = enemy:WaitForChild("Humanoid")
	local animator = humanoid:FindFirstChild("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	
	local walk = Instance.new("Animation")
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		walk.AnimationId = "rbxassetid://180426354"
	else
		walk.AnimationId = "rbxassetid://180426354"
	end
	
	local track = animator:LoadAnimation(walk)
	track.Looped = true
	track:Play()
	
	humanoid.DisplayName = " "
	humanoid.NameDisplayDistance = 0
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoid.HealthDisplayDistance = 100
	humanoid.Died:Connect(function()
		task.wait(0.5)
		enemy:Destroy()
	end)
end

task.wait(5)  -- time for players to join and place towers(Temporary)

for waveNumber, wave in ipairs(waves) do
	print("Wave", waveNumber, "starting")
	
	for _, group in ipairs(wave) do
		for _ = 1, group.count do
			spawnEnemy(group.enemy)
			task.wait(group.delay)
		end
	end
	
	-- wait for the wave to be cleared before the intermission
	while #enemiesFolder:GetChildren() > 0 do
		task.wait(1)
	end
	
	print("Wave", waveNumber, "cleared")
	if waveNumber < #waves then
		task.wait(INTERMISSION)
	end
end

print("All waves complete!")

