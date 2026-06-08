-- ShopAndCashUI.client.lua
-- Final high-polish Shop + Cash HUD
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Events = ReplicatedStorage:WaitForChild("Events")
local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- ============================================
-- THEMES & CONSTANTS
-- ============================================
local THEME = {
	BG = Color3.fromRGB(10, 10, 20),
	ACCENT = Color3.fromRGB(0, 180, 255),
	GOLD = Color3.fromRGB(255, 215, 0),
	RED = Color3.fromRGB(255, 60, 60),
	GREEN = Color3.fromRGB(0, 220, 120),
	CARD = Color3.fromRGB(20, 25, 40),
}

-- ============================================
-- UTILS
-- ============================================
local function createButtonFeedback(btn)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = btn.BackgroundColor3:Lerp(Color3.new(1,1,1), 0.2)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = btn:GetAttribute("OrigColor") or btn.BackgroundColor3}):Play()
	end)
end

-- ============================================
-- CASH HUD
-- ============================================
local cashGui = Instance.new("ScreenGui", playerGui)
cashGui.Name = "CashHUD"; cashGui.ResetOnSpawn = false

local cashFrame = Instance.new("Frame", cashGui)
cashFrame.Size = UDim2.new(0, 250, 0, 50)
cashFrame.Position = UDim2.new(0.5, -125, 0, 15)
cashFrame.BackgroundColor3 = THEME.BG; cashFrame.BackgroundTransparency = 0.2
Instance.new("UICorner", cashFrame).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", cashFrame)
stroke.Color = THEME.GOLD; stroke.Thickness = 2

local cashLabel = Instance.new("TextLabel", cashFrame)
cashLabel.Size = UDim2.new(1, -50, 1, 0); cashLabel.Position = UDim2.new(0, 45, 0, 0)
cashLabel.BackgroundTransparency = 1; cashLabel.Text = "0"
cashLabel.TextColor3 = THEME.GOLD; cashLabel.Font = Enum.Font.GothamBlack; cashLabel.TextScaled = true; cashLabel.TextXAlignment = Enum.TextXAlignment.Left

local cashIcon = Instance.new("TextLabel", cashFrame)
cashIcon.Size = UDim2.new(0, 40, 1, 0); cashIcon.BackgroundTransparency = 1; cashIcon.Text = "🧠"; cashIcon.TextScaled = true

-- Lockdown Button
local lockBtn = Instance.new("TextButton", cashGui)
lockBtn.Name = "LockBtn"
lockBtn.Size = UDim2.new(0, 150, 0, 40)
lockBtn.Position = UDim2.new(1, -160, 0, 15)
lockBtn.BackgroundColor3 = THEME.RED
lockBtn.Text = "🔒 LOCK BASE"
lockBtn.TextColor3 = Color3.new(1,1,1)
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextScaled = true
Instance.new("UICorner", lockBtn)
createButtonFeedback(lockBtn)

local myBase = nil

local function updateLockState()
	if not myBase then return end
	local isLockedVal = myBase:FindFirstChild("IsLocked")
	if isLockedVal then
		local locked = isLockedVal.Value
		lockBtn.Text = locked and "🔓 UNLOCK BASE" or "🔒 LOCK BASE"
		lockBtn.BackgroundColor3 = locked and THEME.GREEN or THEME.RED
	end
end

task.spawn(function()
	while not myBase do
		local map = workspace:FindFirstChild("CatchABrainrot_ProceduralMap")
		if map then
			for _, child in ipairs(map:GetChildren()) do
				if child.Name:match("PlayerBase") then
					local owner = child:FindFirstChild("Owner")
					if owner and owner.Value == player then
						myBase = child
						break
					end
				end
			end
		end
		task.wait(0.5)
	end
	
	local isLockedVal = myBase:WaitForChild("IsLocked")
	isLockedVal.Changed:Connect(updateLockState)
	updateLockState()
end)

lockBtn.MouseButton1Click:Connect(function()
	Events.ToggleLockdownEvent:FireServer()
end)

-- Notifications
local notifyFrame = Instance.new("Frame", cashGui)
notifyFrame.Size = UDim2.new(0, 300, 0, 80)
notifyFrame.Position = UDim2.new(0.5, -150, 0, -100) -- Hidden
notifyFrame.BackgroundColor3 = THEME.CARD; notifyFrame.BackgroundTransparency = 0.2
Instance.new("UICorner", notifyFrame)
local nt = Instance.new("TextLabel", notifyFrame)
nt.Size = UDim2.new(1, -20, 1, -20); nt.Position = UDim2.new(0, 10, 0, 10)
nt.BackgroundTransparency = 1; nt.TextColor3 = Color3.new(1,1,1)
nt.Font = Enum.Font.GothamBold; nt.TextScaled = true; nt.Text = ""

local function showNotify(msg)
	nt.Text = msg
	notifyFrame:TweenPosition(UDim2.new(0.5, -150, 0, 80), "Out", "Back", 0.5, true)
	task.delay(3, function()
		notifyFrame:TweenPosition(UDim2.new(0.5, -150, 0, -100), "In", "Quad", 0.5, true)
	end)
end

Events.NotifyEvent.OnClientEvent:Connect(showNotify)

task.spawn(function()
	while true do
		local ls = player:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Brainrots") then
			cashLabel.Text = tostring(ls.Brainrots.Value)
		end
		task.wait(0.3)
	end
end)

-- ============================================
-- SHOP GUI
-- ============================================
local shopGui = Instance.new("ScreenGui", playerGui)
shopGui.Name = "ShopGUI"; shopGui.Enabled = false; shopGui.ResetOnSpawn = false

local shopBG = Instance.new("Frame", shopGui)
shopBG.Size = UDim2.new(0.6, 0, 0.7, 0); shopBG.Position = UDim2.new(0.2, 0, 0.15, 0)
shopBG.BackgroundColor3 = THEME.BG; shopBG.BackgroundTransparency = 0.1
Instance.new("UICorner", shopBG).CornerRadius = UDim.new(0, 16)
Instance.new("UIStroke", shopBG).Color = THEME.ACCENT; Instance.new("UIStroke", shopBG).Thickness = 2

local title = Instance.new("TextLabel", shopBG)
title.Size = UDim2.new(1, 0, 0, 60); title.BackgroundTransparency = 1
title.Text = "BRAINROT EMPORIUM"; title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBlack; title.TextScaled = true
local grad = Instance.new("UIGradient", title)
grad.Color = ColorSequence.new(THEME.ACCENT, THEME.GOLD)

-- Tabs
local tabFrame = Instance.new("Frame", shopBG)
tabFrame.Size = UDim2.new(1, 0, 0, 45); tabFrame.Position = UDim2.new(0, 0, 0, 65)
tabFrame.BackgroundTransparency = 1

local currentTab = "TOOLS"
local scroll = Instance.new("ScrollingFrame", shopBG)
scroll.Size = UDim2.new(1, -30, 1, -120); scroll.Position = UDim2.new(0, 15, 0, 110)
scroll.BackgroundTransparency = 1; scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.ScrollBarThickness = 4
local grid = Instance.new("UIGridLayout", scroll)
grid.CellSize = UDim2.new(0, 180, 0, 220); grid.CellPadding = UDim2.new(0, 12, 0, 12)

local function populateShop(tab)
	for _, v in ipairs(scroll:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
	local items = tab == "TOOLS" and Config.TOOLS or Config.FOOD
	
	for _, item in ipairs(items) do
		local card = Instance.new("Frame", scroll)
		card.BackgroundColor3 = THEME.CARD; Instance.new("UICorner", card)
		local s = Instance.new("UIStroke", card); s.Color = THEME.ACCENT; s.Transparency = 0.8
		
		local iname = Instance.new("TextLabel", card)
		iname.Size = UDim2.new(1, -10, 0, 40); iname.Position = UDim2.new(0, 5, 0, 5)
		iname.BackgroundTransparency = 1; iname.Text = item.name; iname.TextColor3 = Color3.new(1,1,1)
		iname.Font = Enum.Font.GothamBold; iname.TextScaled = true
		
		local info = Instance.new("TextLabel", card)
		info.Size = UDim2.new(1, -10, 0, 80); info.Position = UDim2.new(0, 5, 0, 50)
		info.BackgroundTransparency = 1; info.TextColor3 = Color3.fromRGB(180, 180, 180)
		info.Font = Enum.Font.Gotham; info.TextScaled = true
		info.Text = tab == "TOOLS" and ("Tier: " .. item.tier .. "\nCategory: " .. (item.category or "Net") .. "\nPower: " .. item.power .. "x") or item.desc
		
		local buy = Instance.new("TextButton", card)
		buy.Size = UDim2.new(0.9, 0, 0, 40); buy.Position = UDim2.new(0.05, 0, 1, -50)
		buy.BackgroundColor3 = THEME.GREEN; buy.Text = "🧠 " .. (item.cost or item.price or 0)
		buy.TextColor3 = Color3.new(1,1,1); buy.Font = Enum.Font.GothamBlack; buy.TextScaled = true
		Instance.new("UICorner", buy)
		buy:SetAttribute("OrigColor", THEME.GREEN); createButtonFeedback(buy)
		
		buy.MouseButton1Click:Connect(function()
			if tab == "TOOLS" then
				Events.BuyToolEvent:FireServer(item.name)
			else
				Events.BuyFoodEvent:FireServer(item.name)
			end
		end)
	end
end

local function createTab(name, pos)
	local btn = Instance.new("TextButton", tabFrame)
	btn.Size = UDim2.new(0.5, -10, 1, 0); btn.Position = pos
	btn.Text = name; btn.Font = Enum.Font.GothamBold; btn.TextScaled = true
	btn.BackgroundColor3 = THEME.CARD; btn.TextColor3 = Color3.new(1,1,1)
	Instance.new("UICorner", btn)
	btn.MouseButton1Click:Connect(function()
		currentTab = name
		populateShop(name)
	end)
end

createTab("TOOLS", UDim2.new(0, 5, 0, 0))
createTab("FOOD", UDim2.new(0.5, 5, 0, 0))

-- Close
local close = Instance.new("TextButton", shopBG)
close.Size = UDim2.new(0, 40, 0, 40); close.Position = UDim2.new(1, -45, 0, 5)
close.BackgroundColor3 = THEME.RED; close.Text = "X"; close.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", close)
close.MouseButton1Click:Connect(function() shopGui.Enabled = false end)

-- Toggle
local toggle = Instance.new("TextButton", cashGui)
toggle.Name = "ShopBtn"
toggle.Size = UDim2.new(0, 120, 0, 50); toggle.Position = UDim2.new(1, -135, 1, -65)
toggle.BackgroundColor3 = THEME.ACCENT; toggle.Text = "🛒 SHOP"; toggle.TextColor3 = Color3.new(1,1,1)
toggle.Font = Enum.Font.GothamBlack; toggle.TextScaled = true
Instance.new("UICorner", toggle); toggle:SetAttribute("OrigColor", THEME.ACCENT); createButtonFeedback(toggle)
toggle.MouseButton1Click:Connect(function() shopGui.Enabled = not shopGui.Enabled end)

populateShop("TOOLS")
print("[CLIENT] New Shop UI Loaded")
