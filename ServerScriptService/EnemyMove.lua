-- @ScriptType: Script
local waypoints = workspace:WaitForChild("Waypoints")
local enemiesFolder = workspace:WaitForChild("Enemies")
local baseHealth = game:GetService("ReplicatedStorage"):WaitForChild("BaseHealth")
local movingEnemies = {}

local function moveEnemy(enemy)
	if not enemy:IsA("Model") or movingEnemies[enemy] then
		return
	end
	movingEnemies[enemy] = true
	
	local humanoid = enemy:WaitForChild("Humanoid")
	
	for i = 1, #waypoints:GetChildren() do
		if not enemy.Parent or humanoid.Health <= 0 then
			return
		end
		
		local waypoint = waypoints:WaitForChild(tostring(i))
		local root = enemy:WaitForChild("HumanoidRootPart")
		
		local isLast = i == #waypoints:GetChildren()
		local arriveDistance = isLast and 3 or 2
		local startTime = os.clock()
		
		while enemy.Parent and humanoid.Health > 0
			and (Vector3.new(root.Position.X, 0, root.Position.Z)
				- Vector3.new(waypoint.Position.X, 0, waypoint.Position.Z)).Magnitude > arriveDistance do
			humanoid:MoveTo(waypoint.Position)
			if os.clock() - startTime > 60 then
				break -- If stuck skip to next waypoint
			end
			task.wait(0.1)
		end
	end
	
	if enemy.Parent then
		if humanoid.Health > 0 then
			local damage = enemy:GetAttribute("BaseDamage") or 1
			baseHealth.Value = math.max(0, baseHealth.Value - damage)
		end
		enemy:Destroy()
	end
end

enemiesFolder.ChildAdded:Connect(function(enemy)
	task.spawn(moveEnemy, enemy)
end)

for _, enemy in ipairs(enemiesFolder:GetChildren()) do
	task.spawn(moveEnemy, enemy)
end