-- ShopAndCashUI.client.lua
-- Full client-side Shop GUI + Cash HUD overlay
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for events
local Events = ReplicatedStorage:WaitForChild("Events", 10)
local BuyToolEvent = Events and Events:WaitForChild("BuyToolEvent", 5)
local StealEvent = Events and Events:WaitForChild("StealEvent", 5)

-- Wait for tool storage
local ToolStorage = ReplicatedStorage:WaitForChild("ToolStorage", 10)

-- ============================================
-- CASH HUD (top-center, always visible)
-- ============================================
local cashGui = Instance.new("ScreenGui")
cashGui.Name = "CashHUD"
cashGui.ResetOnSpawn = false
cashGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
cashGui.Parent = playerGui

local cashFrame = Instance.new("Frame")
cashFrame.Size = UDim2.new(0, 280, 0, 50)
cashFrame.Position = UDim2.new(0.5, -140, 0, 10)
cashFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
cashFrame.BackgroundTransparency = 0.15
cashFrame.Parent = cashGui
Instance.new("UICorner", cashFrame).CornerRadius = UDim.new(0, 12)
local cashStroke = Instance.new("UIStroke", cashFrame)
cashStroke.Color = Color3.fromRGB(255, 215, 0)
cashStroke.Thickness = 2

local cashIcon = Instance.new("TextLabel")
cashIcon.Size = UDim2.new(0, 50, 1, 0)
cashIcon.BackgroundTransparency = 1
cashIcon.Text = "🧠"
cashIcon.TextScaled = true
cashIcon.Parent = cashFrame

local cashLabel = Instance.new("TextLabel")
cashLabel.Size = UDim2.new(1, -60, 1, 0)
cashLabel.Position = UDim2.new(0, 55, 0, 0)
cashLabel.BackgroundTransparency = 1
cashLabel.Text = "0 Brainrots"
cashLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
cashLabel.Font = Enum.Font.GothamBold
cashLabel.TextScaled = true
cashLabel.TextXAlignment = Enum.TextXAlignment.Left
cashLabel.Parent = cashFrame

-- Update cash display
task.spawn(function()
	while true do
		local ls = player:FindFirstChild("leaderstats")
		if ls then
			local b = ls:FindFirstChild("Brainrots")
			if b then
				cashLabel.Text = tostring(b.Value) .. " Brainrots"
				-- Flash gold on change
			end
		end
		task.wait(0.2)
	end
end)

-- ============================================
-- SHOP GUI
-- ============================================
local shopGui = Instance.new("ScreenGui")
shopGui.Name = "ShopGUI"
shopGui.ResetOnSpawn = false
shopGui.Enabled = false
shopGui.Parent = playerGui

-- Shop background
local shopBG = Instance.new("Frame")
shopBG.Size = UDim2.new(0.7, 0, 0.75, 0)
shopBG.Position = UDim2.new(0.15, 0, 0.125, 0)
shopBG.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
shopBG.BackgroundTransparency = 0.05
shopBG.Parent = shopGui
Instance.new("UICorner", shopBG).CornerRadius = UDim.new(0, 16)
local shopStroke = Instance.new("UIStroke", shopBG)
shopStroke.Color = Color3.fromRGB(0, 200, 255)
shopStroke.Thickness = 3

-- Title
local shopTitle = Instance.new("TextLabel")
shopTitle.Size = UDim2.new(1, 0, 0, 50)
shopTitle.BackgroundTransparency = 1
shopTitle.Text = "🛒 TOOL SHOP"
shopTitle.TextColor3 = Color3.new(1, 1, 1)
shopTitle.Font = Enum.Font.GothamBlack
shopTitle.TextScaled = true
shopTitle.Parent = shopBG

local titleGradient = Instance.new("UIGradient")
titleGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 200)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
})
titleGradient.Parent = shopTitle

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -50, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextScaled = true
closeBtn.Parent = shopBG
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function()
	shopGui.Enabled = false
end)

-- Scroll frame for tools
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -60)
scroll.Position = UDim2.new(0, 10, 0, 55)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 255)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = shopBG

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 180, 0, 220)
gridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = scroll

-- Category colors
local CAT_COLORS = {
	Net = Color3.fromRGB(100, 200, 255),
	FishingRod = Color3.fromRGB(139, 90, 43),
	Lasso = Color3.fromRGB(200, 150, 80),
	Glove = Color3.fromRGB(255, 100, 100),
}

local TIER_LABELS = {"⭐", "⭐⭐", "⭐⭐⭐", "⭐⭐⭐⭐", "⭐⭐⭐⭐⭐"}

-- Populate shop
if ToolStorage then
	local tools = ToolStorage:GetChildren()
	table.sort(tools, function(a, b)
		local catA = a:GetAttribute("Category") or ""
		local catB = b:GetAttribute("Category") or ""
		if catA ~= catB then return catA < catB end
		return (a:GetAttribute("Tier") or 0) < (b:GetAttribute("Tier") or 0)
	end)

	for i, tool in ipairs(tools) do
		local cat = tool:GetAttribute("Category") or "Net"
		local tier = tool:GetAttribute("Tier") or 1
		local price = tool:GetAttribute("Price") or 0
		local catColor = CAT_COLORS[cat] or Color3.fromRGB(200, 200, 200)

		local card = Instance.new("Frame")
		card.Name = tool.Name
		card.LayoutOrder = i
		card.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
		card.Parent = scroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
		local cardStroke = Instance.new("UIStroke", card)
		cardStroke.Color = catColor
		cardStroke.Thickness = 2

		-- Tool name
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, -10, 0, 30)
		nameLabel.Position = UDim2.new(0, 5, 0, 5)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = tool.Name
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextScaled = true
		nameLabel.Parent = card

		-- Category badge
		local catLabel = Instance.new("TextLabel")
		catLabel.Size = UDim2.new(1, -10, 0, 20)
		catLabel.Position = UDim2.new(0, 5, 0, 35)
		catLabel.BackgroundTransparency = 1
		catLabel.Text = "📦 " .. cat
		catLabel.TextColor3 = catColor
		catLabel.Font = Enum.Font.GothamMedium
		catLabel.TextScaled = true
		catLabel.Parent = card

		-- Tier stars
		local tierLabel = Instance.new("TextLabel")
		tierLabel.Size = UDim2.new(1, -10, 0, 25)
		tierLabel.Position = UDim2.new(0, 5, 0, 55)
		tierLabel.BackgroundTransparency = 1
		tierLabel.Text = TIER_LABELS[tier] or "⭐"
		tierLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
		tierLabel.Font = Enum.Font.Gotham
		tierLabel.TextScaled = true
		tierLabel.Parent = card

		-- Catch bonus info
		local bonusLabel = Instance.new("TextLabel")
		bonusLabel.Size = UDim2.new(1, -10, 0, 20)
		bonusLabel.Position = UDim2.new(0, 5, 0, 85)
		bonusLabel.BackgroundTransparency = 1
		bonusLabel.Text = "+" .. ((tier - 1) * 10) .. "% catch rate"
		bonusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
		bonusLabel.Font = Enum.Font.Gotham
		bonusLabel.TextScaled = true
		bonusLabel.Parent = card

		-- Types label
		local typeText = ""
		if cat == "Net" then typeText = "Catches: Normal, Water, Shadow, Golden"
		elseif cat == "FishingRod" then typeText = "Catches: Water, Normal, Golden"
		elseif cat == "Lasso" then typeText = "Catches: Flying, Normal, Golden"
		elseif cat == "Glove" then typeText = "Catches: ALL + Can STEAL!"
		end
		local typesLabel = Instance.new("TextLabel")
		typesLabel.Size = UDim2.new(1, -10, 0, 30)
		typesLabel.Position = UDim2.new(0, 5, 0, 110)
		typesLabel.BackgroundTransparency = 1
		typesLabel.Text = typeText
		typesLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
		typesLabel.Font = Enum.Font.Gotham
		typesLabel.TextScaled = true
		typesLabel.TextWrapped = true
		typesLabel.Parent = card

		-- Buy button
		local buyBtn = Instance.new("TextButton")
		buyBtn.Size = UDim2.new(1, -20, 0, 40)
		buyBtn.Position = UDim2.new(0, 10, 1, -50)
		buyBtn.BackgroundColor3 = price == 0 and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(0, 150, 255)
		buyBtn.Text = price == 0 and "FREE! Equip" or ("🧠 " .. price)
		buyBtn.TextColor3 = Color3.new(1, 1, 1)
		buyBtn.Font = Enum.Font.GothamBold
		buyBtn.TextScaled = true
		buyBtn.Parent = card
		Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 8)

		buyBtn.MouseButton1Click:Connect(function()
			if BuyToolEvent then
				BuyToolEvent:FireServer(tool.Name)
			end
			-- Flash feedback
			buyBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
			task.wait(0.3)
			buyBtn.BackgroundColor3 = price == 0 and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(0, 150, 255)
		end)
	end

	-- Fix canvas size
	scroll.CanvasSize = UDim2.new(0, 0, 0, gridLayout.AbsoluteContentSize.Y + 20)
	gridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		scroll.CanvasSize = UDim2.new(0, 0, 0, gridLayout.AbsoluteContentSize.Y + 20)
	end)
end

-- ============================================
-- SHOP TOGGLE BUTTON (bottom right)
-- ============================================
local shopToggle = Instance.new("TextButton")
shopToggle.Size = UDim2.new(0, 120, 0, 45)
shopToggle.Position = UDim2.new(1, -130, 1, -55)
shopToggle.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
shopToggle.Text = "🛒 SHOP"
shopToggle.TextColor3 = Color3.new(1, 1, 1)
shopToggle.Font = Enum.Font.GothamBold
shopToggle.TextScaled = true
shopToggle.Parent = cashGui
Instance.new("UICorner", shopToggle).CornerRadius = UDim.new(0, 10)

shopToggle.MouseButton1Click:Connect(function()
	shopGui.Enabled = not shopGui.Enabled
end)

-- ============================================
-- STEAL BUTTON (appears when near other players with glove equipped)
-- ============================================
local stealBtn = Instance.new("TextButton")
stealBtn.Size = UDim2.new(0, 150, 0, 50)
stealBtn.Position = UDim2.new(0.5, -75, 0.7, 0)
stealBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
stealBtn.Text = "👋 SLAP & STEAL!"
stealBtn.TextColor3 = Color3.new(1, 1, 1)
stealBtn.Font = Enum.Font.GothamBold
stealBtn.TextScaled = true
stealBtn.Visible = false
stealBtn.Parent = cashGui
Instance.new("UICorner", stealBtn).CornerRadius = UDim.new(0, 10)

local stealTarget = nil

task.spawn(function()
	while true do
		local char = player.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local hasGlove = false
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") and child:GetAttribute("Category") == "Glove" then
					hasGlove = true
					break
				end
			end

			if hrp and hasGlove then
				local nearestPlayer = nil
				local nearestDist = 15
				for _, otherPlayer in ipairs(Players:GetPlayers()) do
					if otherPlayer ~= player then
						local otherChar = otherPlayer.Character
						local otherHRP = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
						if otherHRP then
							local d = (hrp.Position - otherHRP.Position).Magnitude
							if d < nearestDist then
								nearestDist = d
								nearestPlayer = otherPlayer
							end
						end
					end
				end

				if nearestPlayer then
					stealTarget = nearestPlayer
					stealBtn.Text = "👋 SLAP " .. nearestPlayer.Name .. "!"
					stealBtn.Visible = true
				else
					stealBtn.Visible = false
					stealTarget = nil
				end
			else
				stealBtn.Visible = false
				stealTarget = nil
			end
		end
		task.wait(0.3)
	end
end)

stealBtn.MouseButton1Click:Connect(function()
	if stealTarget and StealEvent then
		StealEvent:FireServer(stealTarget)
		stealBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
		stealBtn.Text = "✅ SLAPPED!"
		task.wait(1)
		stealBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	end
end)

print("[CLIENT] ShopAndCashUI loaded!")
