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

-- LOCKDOWN BUTTON (Bottom-right of screen)
local LockBtn = Instance.new("TextButton")
LockBtn.Size = UDim2.new(0, 160, 0, 50)
LockBtn.Position = UDim2.new(1, -170, 1, -110)
LockBtn.BackgroundColor3 = Color3.fromRGB(180, 20, 20)
LockBtn.Text = "🔒 LOCKDOWN"
LockBtn.TextColor3 = Color3.new(1, 1, 1)
LockBtn.Font = Enum.Font.GothamBlack
LockBtn.TextScaled = true
LockBtn.Parent = ScreenGui
Instance.new("UICorner", LockBtn).CornerRadius = UDim.new(0, 12)
local lockStroke = Instance.new("UIStroke", LockBtn)
lockStroke.Thickness = 2
lockStroke.Color = Color3.new(1, 1, 1)

LockBtn.MouseButton1Click:Connect(function()
	local event = ReplicatedStorage.Events:FindFirstChild("ToggleLockdownEvent")
	if event then
		event:FireServer()
	end
end)

-- Tool Selector removed, using default Roblox Backpack for the 20 dynamic tools.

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
	
	-- Large Popup for escapes
	if text:lower():find("escaped") or text:lower():find("stolen") then
		local popup = Instance.new("TextLabel")
		popup.Size = UDim2.new(0, 400, 0, 100)
		popup.Position = UDim2.new(0.5, -200, 0.4, -50)
		popup.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		popup.TextColor3 = Color3.new(1, 1, 1)
		popup.Font = Enum.Font.GothamBlack
		popup.TextScaled = true
		popup.Text = text
		popup.Parent = ScreenGui
		Instance.new("UICorner", popup).CornerRadius = UDim.new(0, 20)
		local stroke = Instance.new("UIStroke", popup)
		stroke.Thickness = 4
		stroke.Color = Color3.new(1,1,1)
		
		TweenService:Create(popup, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Size = UDim2.new(0, 450, 0, 120), Position = UDim2.new(0.5, -225, 0.4, -60)}):Play()
		task.delay(3, function()
			TweenService:Create(popup, TweenInfo.new(0.5), {TextTransparency = 1, BackgroundTransparency = 1}):Play()
			task.wait(0.5)
			popup:Destroy()
		end)
	end
	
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
-- Jailbreak logic removed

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
		
		-- Team logic removed
	end
end)
