-- HUDController.client.lua
-- Full HUD: Score, Multiplier, Tool Selector, Notifications, Revenue Display

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================
-- MAIN HUD
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GameHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = playerGui

-- SCORE PANEL (Top-left)
local ScorePanel = Instance.new("Frame")
ScorePanel.Size = UDim2.new(0.22, 0, 0.14, 0)
ScorePanel.Position = UDim2.new(0.01, 0, 0.01, 0)
ScorePanel.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
ScorePanel.BackgroundTransparency = 0.15
ScorePanel.Parent = ScreenGui
Instance.new("UICorner", ScorePanel).CornerRadius = UDim.new(0, 12)
local scoreStroke = Instance.new("UIStroke")
scoreStroke.Thickness = 2
scoreStroke.Color = Color3.new(1, 1, 1)
scoreStroke.Transparency = 0.7
scoreStroke.Parent = ScorePanel

local ScoreLabel = Instance.new("TextLabel")
ScoreLabel.Size = UDim2.new(1, -16, 0.4, 0)
ScoreLabel.Position = UDim2.new(0, 8, 0.05, 0)
ScoreLabel.BackgroundTransparency = 1
ScoreLabel.Text = "🧠 Brainrots: 0"
ScoreLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
ScoreLabel.Font = Enum.Font.GothamBold
ScoreLabel.TextScaled = true
ScoreLabel.TextXAlignment = Enum.TextXAlignment.Left
ScoreLabel.Parent = ScorePanel

local MultiplierLabel = Instance.new("TextLabel")
MultiplierLabel.Size = UDim2.new(1, -16, 0.25, 0)
MultiplierLabel.Position = UDim2.new(0, 8, 0.45, 0)
MultiplierLabel.BackgroundTransparency = 1
MultiplierLabel.Text = "⚡ Multiplier: 1x"
MultiplierLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
MultiplierLabel.Font = Enum.Font.GothamMedium
MultiplierLabel.TextScaled = true
MultiplierLabel.TextXAlignment = Enum.TextXAlignment.Left
MultiplierLabel.Parent = ScorePanel

local RevenueLabel = Instance.new("TextLabel")
RevenueLabel.Size = UDim2.new(1, -16, 0.25, 0)
RevenueLabel.Position = UDim2.new(0, 8, 0.72, 0)
RevenueLabel.BackgroundTransparency = 1
RevenueLabel.Text = "💰 Revenue: +0/tick"
RevenueLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
RevenueLabel.Font = Enum.Font.GothamMedium
RevenueLabel.TextScaled = true
RevenueLabel.TextXAlignment = Enum.TextXAlignment.Left
RevenueLabel.Parent = ScorePanel

-- ============================================
-- TOOL SELECTOR (Bottom-center)
-- ============================================
local ToolBar = Instance.new("Frame")
ToolBar.Size = UDim2.new(0.4, 0, 0.1, 0)
ToolBar.Position = UDim2.new(0.3, 0, 0.88, 0)
ToolBar.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
ToolBar.BackgroundTransparency = 0.15
ToolBar.Parent = ScreenGui
Instance.new("UICorner", ToolBar).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", ToolBar).Thickness = 1

local ToolListLayout = Instance.new("UIListLayout")
ToolListLayout.FillDirection = Enum.FillDirection.Horizontal
ToolListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ToolListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ToolListLayout.Padding = UDim.new(0, 10)
ToolListLayout.Parent = ToolBar

local tools = {
	{name = "Net", icon = "🥅", key = "1"},
	{name = "Lasso", icon = "🪢", key = "2"},
	{name = "FishingRod", icon = "🎣", key = "3"},
}

local selectedTool = "Net"
local toolButtons = {}

for _, tool in ipairs(tools) do
	local btn = Instance.new("TextButton")
	btn.Name = tool.name
	btn.Size = UDim2.new(0.28, 0, 0.8, 0)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
	btn.Text = tool.icon .. " " .. tool.name .. " [" .. tool.key .. "]"
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.AutoButtonColor = false
	btn.Parent = ToolBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = Color3.fromRGB(100, 100, 100)
	btnStroke.Thickness = 2
	btnStroke.Parent = btn
	
	toolButtons[tool.name] = {button = btn, stroke = btnStroke}
	
	btn.MouseButton1Click:Connect(function()
		selectedTool = tool.name
		local events = ReplicatedStorage:FindFirstChild("Events")
		if events then
			local equipEvent = events:FindFirstChild("ToolEquipEvent")
			if equipEvent then
				equipEvent:FireServer(tool.name)
			end
		end
	end)
	
	-- Hover effects
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60, 60, 90)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		if selectedTool ~= tool.name then
			TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 40, 60)}):Play()
		end
	end)
end

-- Keyboard shortcuts
game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.One then
		selectedTool = "Net"
	elseif input.KeyCode == Enum.KeyCode.Two then
		selectedTool = "Lasso"
	elseif input.KeyCode == Enum.KeyCode.Three then
		selectedTool = "FishingRod"
	else
		return
	end
	local events = ReplicatedStorage:FindFirstChild("Events")
	if events then
		local equipEvent = events:FindFirstChild("ToolEquipEvent")
		if equipEvent then
			equipEvent:FireServer(selectedTool)
		end
	end
end)

-- ============================================
-- NOTIFICATION SYSTEM (Right side)
-- ============================================
local NotifContainer = Instance.new("Frame")
NotifContainer.Size = UDim2.new(0.3, 0, 0.6, 0)
NotifContainer.Position = UDim2.new(0.69, 0, 0.15, 0)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = ScreenGui
NotifContainer.ClipsDescendants = true

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 5)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.Parent = NotifContainer

local notifOrder = 0

local function showNotification(text, color)
	notifOrder = notifOrder + 1
	local notif = Instance.new("TextLabel")
	notif.Size = UDim2.new(1, 0, 0, 35)
	notif.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	notif.BackgroundTransparency = 0.2
	notif.TextColor3 = color or Color3.new(1, 1, 1)
	notif.Font = Enum.Font.GothamBold
	notif.TextScaled = true
	notif.Text = text
	notif.LayoutOrder = notifOrder
	notif.Parent = NotifContainer
	Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)
	
	-- Slide in
	notif.Position = UDim2.new(1, 0, 0, 0)
	TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Position = UDim2.new(0, 0, 0, 0)}):Play()
	
	-- Fade out after 4 seconds
	task.delay(4, function()
		if notif and notif.Parent then
			local fadeOut = TweenService:Create(notif, TweenInfo.new(0.5), {BackgroundTransparency = 1, TextTransparency = 1})
			fadeOut:Play()
			fadeOut.Completed:Wait()
			notif:Destroy()
		end
	end)
end

-- ============================================
-- EVENT LISTENERS
-- ============================================
local Events = ReplicatedStorage:WaitForChild("Events")

Events:WaitForChild("BrainrotCollectedEvent").OnClientEvent:Connect(function(msg)
	showNotification(msg, Color3.fromRGB(255, 200, 50))
end)

Events:WaitForChild("NotifyEvent").OnClientEvent:Connect(function(msg)
	showNotification(msg, Color3.fromRGB(255, 100, 100))
end)

Events:WaitForChild("JailbreakEvent").OnClientEvent:Connect(function()
	-- Flash screen red
	local flash = Instance.new("Frame")
	flash.Size = UDim2.new(1, 0, 1, 0)
	flash.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	flash.BackgroundTransparency = 0.7
	flash.ZIndex = 100
	flash.Parent = ScreenGui
	TweenService:Create(flash, TweenInfo.new(2), {BackgroundTransparency = 1}):Play()
	task.delay(2, function() flash:Destroy() end)
end)

-- ============================================
-- UPDATE LOOP
-- ============================================
task.spawn(function()
	while task.wait(0.3) do
		-- Score
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local brainrots = leaderstats:FindFirstChild("Brainrots")
			if brainrots then
				ScoreLabel.Text = "🧠 Brainrots: " .. tostring(brainrots.Value)
			end
		end
		
		-- Multiplier
		local mult = player:FindFirstChild("RiskMultiplier")
		if mult then
			MultiplierLabel.Text = "⚡ Multiplier: " .. tostring(mult.Value) .. "x"
		end
		
		-- Revenue
		local rev = player:FindFirstChild("RevenueRate")
		if rev then
			RevenueLabel.Text = "💰 Revenue: +" .. tostring(math.floor(rev.Value)) .. "/tick"
			if rev.Value > 0 then
				RevenueLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
			else
				RevenueLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
			end
		end
		
		-- Tool highlight
		for name, data in pairs(toolButtons) do
			if selectedTool == name then
				data.stroke.Color = Color3.fromRGB(255, 200, 50)
				data.stroke.Thickness = 3
				data.button.BackgroundColor3 = Color3.fromRGB(60, 50, 20)
			else
				data.stroke.Color = Color3.fromRGB(80, 80, 80)
				data.stroke.Thickness = 1
				data.button.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
			end
		end
		
		-- Team color on score panel
		if player.Team then
			scoreStroke.Color = player.Team.TeamColor.Color
			scoreStroke.Transparency = 0.2
		end
	end
end)
