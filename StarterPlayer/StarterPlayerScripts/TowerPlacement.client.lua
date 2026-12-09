-- @ScriptType: LocalScript
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local requestPlaceTower = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RequestPlaceTower")
local towerTemplates = ReplicatedStorage:WaitForChild("Towers")

local hotkeys = {
	[Enum.KeyCode.One] = "BasicTower",
	[Enum.KeyCode.Two] = "SniperTower",
	[Enum.KeyCode.Three] = "InfantryTower",
	[Enum.KeyCode.Four] = "OfficerTower",
}

local selectedName = nil
local ghost = nil
local heightOffset = 0
local lastPosition = nil

local rangeCircle = nil

local function hideRange()
	if rangeCircle then
		rangeCircle:Destroy()
		rangeCircle = nil
	end
end

local function showRange(radius)
	hideRange()
	rangeCircle = Instance.new("Part")
	rangeCircle.Name = "RangeCircle"
	rangeCircle.Shape = Enum.PartType.Cylinder
	rangeCircle.Size = Vector3.new(0.2, radius * 2, radius * 2)
	rangeCircle.Anchored = true
	rangeCircle.CanCollide = false
	rangeCircle.CanQuery = false
	rangeCircle.CanTouch = false
	rangeCircle.CastShadow = false
	rangeCircle.Material = Enum.Material.SmoothPlastic
	rangeCircle.Color = Color3.fromRGB(0, 200, 225)
	rangeCircle.Transparency = 0.6
	rangeCircle.Parent = workspace
end

local function moveRange(groundPosition)
	if rangeCircle then
		rangeCircle.CFrame = CFrame.new(groundPosition + Vector3.new(0, 0.1, 0)) 
			* CFrame.Angles(0, 0, math.rad(90))
	end
end

local towerCosts = require(ReplicatedStorage:WaitForChild("TowerCosts"))

-- false = empty slot. true = occupied. Towers go here (will be changed later)
local slotTowers = { "BasicTower", "SniperTower", "InfantryTower", "OfficerTower", false}
local slotButtons = {}

local function refreshHotbar()
	for i, slot in ipairs(slotButtons) do
		local active = selectedName ~= nil and slotTowers[i] == selectedName
		slot.stroke.Color = active and Color3.fromRGB(255, 220, 80) or Color3.fromRGB(90, 90, 90)
		slot.stroke.Thickness = active and 4 or 2
	end
end

local function clearSelection()
	if ghost then
		ghost:Destroy()
	end
	ghost = nil
	selectedName = nil
	lastPosition = nil
	mouse.TargetFilter = nil
	hideRange()
	refreshHotbar()
end

local function selectTower(name)
	local template = towerTemplates:FindFirstChild(name)
	if not template then
		warn("Tower template not found:", name)
		return
	end
	
	clearSelection()
	
	selectedName = name
	ghost = template:Clone()
	for _, d in ipairs(ghost:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.Transparency = 0.5
		end
	end
	ghost.Parent = workspace
	mouse.TargetFilter = ghost
	local boxCFrame, boxSize = ghost:GetBoundingBox()
	local bottomY = boxCFrame.Position.Y - boxSize.Y / 2
	heightOffset = ghost:GetPivot().Position.Y - bottomY
	local templateConfig = template:FindFirstChild("Configuration")
	local templateRange = templateConfig and templateConfig:FindFirstChild("Range")
	if templateRange then
		showRange(templateRange.Value)
	end
	refreshHotbar()
end

local towerUpgrades = require(ReplicatedStorage:WaitForChild("TowerUpgradeData"))
local requestUpgrade = ReplicatedStorage:WaitForChild("Remotes")
	:WaitForChild("RequestUpgradeTower")
local placedTowers = workspace:WaitForChild("PlacedTowers")

local playerGui = player:WaitForChild("PlayerGui")
local panel = playerGui:WaitForChild("GameGui"):WaitForChild("UpgradePanel")
local infoLabel = panel:WaitForChild("InfoLabel")
local upgradeButton = panel:WaitForChild("UpgradeButton")
local closeButton = panel:WaitForChild("CloseButton")
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")

local selectedTower = nil
local connections = {}

local function closePanel()
	hideRange()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	connections = {}
	panel.Visible = false
	selectedTower = nil
end

local function updatePanel()
	if not selectedTower then
		return
	end
	
	local level = selectedTower:GetAttribute("UpgradeLevel")
	local config = selectedTower:FindFirstChild("Configuration")
	local damage = config and config:FindFirstChild("Damage")
	local range = config and config:FindFirstChild("Range")
	local fireRate = config and config:FindFirstChild("Firerate")
	if not level or not damage or not range or not fireRate then
		closePanel()
		return
	end
	if rangeCircle then
		rangeCircle.Size = Vector3.new(0.2, range.Value * 2, range.Value * 2)
	end

	
	local upgrade = towerUpgrades[selectedTower.Name][level]
	local nextText = "Maximum level"
	if upgrade then
		nextText = "Next: " .. upgrade.Cost .. " cash"
	end
	
	infoLabel.Text = selectedTower.Name .. " - level " .. level
		.. "\nDamage: " .. damage.Value
		.. " | Range: " .. range.Value
		.. "\nFire rate: " .. string.format("%.2f", fireRate.Value) .. "s"
		.. "\n" .. nextText
	
	upgradeButton.Text = upgrade and "Upgrade" or "Max level"
end

local function selectPlacedTower()
	local part = mouse.Target
	local tower = part
	
	while tower and tower.Parent ~= placedTowers do 
		tower = tower.Parent
	end
	
	closePanel()
	
	if not tower or not rawget(towerUpgrades, tower.Name)
		or tower:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end

	local config = tower:FindFirstChild("Configuration")
	local damage = config and config:FindFirstChild("Damage")
	local range = config and config:FindFirstChild("Range")
	local fireRate = config and config:FindFirstChild("Firerate")
	if not damage or not range or not fireRate then
		warn("BasicTower is missing Damage, Range, or fireRate")
		return
	end
	
	selectedTower = tower
	panel.Visible = true
	local boxCFrame, boxSize = tower:GetBoundingBox()
	local pivotPosition = tower:GetPivot().Position
	showRange(range.Value)
	moveRange(Vector3.new(pivotPosition.X, boxCFrame.Position.Y - boxSize.Y / 2, pivotPosition.Z))
	
	table.insert(connections, tower:GetAttributeChangedSignal("UpgradeLevel"):Connect(updatePanel))
	table.insert(connections, damage:GetPropertyChangedSignal("Value"):Connect(updatePanel))
	table.insert(connections, range:GetPropertyChangedSignal("Value"):Connect(updatePanel))
	table.insert(connections, fireRate:GetPropertyChangedSignal("Value"):Connect(updatePanel))
	table.insert(connections, tower.AncestryChanged:Connect(function()
		if tower.Parent ~= placedTowers then
			closePanel()
		end
	end))
	
	updatePanel()
end

upgradeButton.MouseButton1Click:Connect(function()
	if selectedTower then 
		requestUpgrade:FireServer(selectedTower)
	end
end)

closeButton.MouseButton1Click:Connect(closePanel)

local hotbarGui = Instance.new("ScreenGui")
hotbarGui.Name = "TowerHotbar"
hotbarGui.ResetOnSpawn = false
hotbarGui.Parent = playerGui

local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.AnchorPoint = Vector2.new(0.5, 1)
bar.Position = UDim2.new(0.5, 0, 1, -20)
bar.Size = UDim2.fromOffset(5 * 80 + 4 * 10, 80)
bar.BackgroundTransparency = 1
bar.Parent = hotbarGui

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 10)
layout.Parent = bar

for i = 1, 5 do
	local towerName = slotTowers[i]
	
	local button = Instance.new("TextButton")
	button.Name = "Slot" .. i
	button.LayoutOrder = i 
	button.Size = UDim2.fromOffset(80, 80)
	button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	button.BackgroundTransparency = towerName and 0.2 or 0.6
	button.AutoButtonColor = towerName ~= false
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextScaled = true
	button.Parent = bar
	
	if towerName then
		local displayName = (string.gsub(towerName, "Tower$", ""))
		button.Text = i .. "\n" .. displayName .. "\n" .. (towerCosts[towerName] or "?")
	else
		button.Text = tostring(i)
	end
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button
	
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(90, 90, 90)
	stroke.Parent = button
	
	slotButtons[i] = { button = button, stroke = stroke }
	
	button.MouseButton1Click:Connect(function()
		if not towerName then return end
		closePanel()
		if selectedName == towerName then
			clearSelection()
		else
			selectTower(towerName)
		end
	end)
end

RunService.RenderStepped:Connect(function()
	if ghost and mouse.Hit then
		lastPosition = mouse.Hit.Position + Vector3.new(0, heightOffset, 0)
		ghost:PivotTo(CFrame.new(lastPosition))
		moveRange(mouse.Hit.Position)
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	
	local hotkeyTower = hotkeys[input.KeyCode]
	if hotkeyTower then
		closePanel()
		if selectedName == hotkeyTower then
			clearSelection()
		else
			selectTower(hotkeyTower)
		end
		return
	end
	
	if input.KeyCode == Enum.KeyCode.Q or input.UserInputType == Enum.UserInputType.MouseButton2 then
		clearSelection()
		return
	end
	
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if selectedName and lastPosition then
			requestPlaceTower:FireServer(selectedName, lastPosition)
			clearSelection()
		else if not selectedName then
				selectPlacedTower()
			end
		end
	end
end)