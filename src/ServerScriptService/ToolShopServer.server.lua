-- ToolShopServer.server.lua
-- Handles tool purchases, stealing, and shop remote events (NO ASSET SCRIPTS)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Events
local Events = ReplicatedStorage:FindFirstChild("Events") or Instance.new("Folder")
Events.Name = "Events"
Events.Parent = ReplicatedStorage

local BuyToolEvent = Events:FindFirstChild("BuyToolEvent") or Instance.new("RemoteEvent")
BuyToolEvent.Name = "BuyToolEvent"
BuyToolEvent.Parent = Events

local StealEvent = Events:FindFirstChild("StealEvent") or Instance.new("RemoteEvent")
StealEvent.Name = "StealEvent"
StealEvent.Parent = Events

local NotifyEvent = Events:FindFirstChild("NotifyEvent") or Instance.new("RemoteEvent")
NotifyEvent.Name = "NotifyEvent"
NotifyEvent.Parent = Events

local BrainrotCollectedEvent = Events:FindFirstChild("BrainrotCollectedEvent") or Instance.new("RemoteEvent")
BrainrotCollectedEvent.Name = "BrainrotCollectedEvent"
BrainrotCollectedEvent.Parent = Events

local ToolStorage = ReplicatedStorage:FindFirstChild("ToolStorage")
if not ToolStorage then
	ToolStorage = Instance.new("Folder")
	ToolStorage.Name = "ToolStorage"
	ToolStorage.Parent = ReplicatedStorage
end

local Config = require(ReplicatedStorage:WaitForChild("GameConfig", 10))
if Config and Config.TOOLS then
	for toolName, toolData in pairs(Config.TOOLS) do
		if not ToolStorage:FindFirstChild(toolName) then
			local t = Instance.new("Tool")
			t.Name = toolName
			t.RequiresHandle = true
			t:SetAttribute("Price", toolData.price)
			t:SetAttribute("Category", toolData.category)
			t:SetAttribute("Tier", toolData.tier)
			
			local handle = Instance.new("Part")
			handle.Name = "Handle"
			handle.Size = Vector3.new(1, 4, 1)
			handle.Color = Color3.new(math.random(), math.random(), math.random())
			handle.Material = Enum.Material.Neon
			handle.Parent = t
			
			t.Parent = ToolStorage
		end
	end
end

-- Track owned tools per player
local playerOwnedTools = {}

Players.PlayerAdded:Connect(function(player)
	playerOwnedTools[player] = {"Starter Net"} -- Everyone starts with this
end)

Players.PlayerRemoving:Connect(function(player)
	playerOwnedTools[player] = nil
end)

BuyToolEvent.OnServerEvent:Connect(function(player, toolName)
	if not ToolStorage then return end
	
	local toolTemplate = ToolStorage:FindFirstChild(toolName)
	if not toolTemplate then return end
	
	local price = toolTemplate:GetAttribute("Price") or 0
	local ls = player:FindFirstChild("leaderstats")
	if not ls then return end
	local brainrots = ls:FindFirstChild("Brainrots")
	if not brainrots then return end
	
	-- Check if already owned
	local owned = playerOwnedTools[player] or {}
	for _, name in ipairs(owned) do
		if name == toolName then
			-- Already owned, equip it instead
			local char = player.Character
			if char then
				-- Remove current tools from character backpack
				for _, child in ipairs(player.Backpack:GetChildren()) do
					if child:IsA("Tool") then child:Destroy() end
				end
				for _, child in ipairs(char:GetChildren()) do
					if child:IsA("Tool") then child:Destroy() end
				end
				-- Give tool
				local clone = toolTemplate:Clone()
				clone.Parent = player.Backpack
			end
			
			local ev = ReplicatedStorage:FindFirstChild("Events")
			if ev and ev:FindFirstChild("NotifyEvent") then
				ev.NotifyEvent:FireClient(player, "🛠️ Equipped: " .. toolName)
			end
			return
		end
	end
	
	-- Purchase
	if brainrots.Value < price then
		local ev = ReplicatedStorage:FindFirstChild("Events")
		if ev and ev:FindFirstChild("NotifyEvent") then
			ev.NotifyEvent:FireClient(player, "❌ Not enough Brainrots! Need " .. price)
		end
		return
	end
	
	brainrots.Value = brainrots.Value - price
	table.insert(owned, toolName)
	playerOwnedTools[player] = owned
	
	-- Give tool
	local char = player.Character
	if char then
		for _, child in ipairs(player.Backpack:GetChildren()) do
			if child:IsA("Tool") then child:Destroy() end
		end
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then child:Destroy() end
		end
		local clone = toolTemplate:Clone()
		clone.Parent = player.Backpack
	end
	
	local ev = ReplicatedStorage:FindFirstChild("Events")
	if ev and ev:FindFirstChild("NotifyEvent") then
		ev.NotifyEvent:FireClient(player, "✅ Bought " .. toolName .. " for " .. price .. " Brainrots!")
	end
end)

-- STEALING SYSTEM: Slap another player to steal 10% of their brainrots
StealEvent.OnServerEvent:Connect(function(attacker, targetPlayer)
	if not attacker or not targetPlayer then return end
	if attacker == targetPlayer then return end
	
	local aChar = attacker.Character
	local tChar = targetPlayer.Character
	if not aChar or not tChar then return end
	
	local aRoot = aChar:FindFirstChild("HumanoidRootPart")
	local tRoot = tChar:FindFirstChild("HumanoidRootPart")
	if not aRoot or not tRoot then return end
	
	-- Must be within 15 studs
	if (aRoot.Position - tRoot.Position).Magnitude > 15 then return end
	
	-- Check attacker has a Glove tool equipped
	local hasGlove = false
	for _, child in ipairs(aChar:GetChildren()) do
		if child:IsA("Tool") and child:GetAttribute("Category") == "Glove" then
			hasGlove = true
			break
		end
	end
	if not hasGlove then
		local ev = ReplicatedStorage:FindFirstChild("Events")
		if ev and ev:FindFirstChild("NotifyEvent") then
			ev.NotifyEvent:FireClient(attacker, "❌ Need a Glove/Hand to steal!")
		end
		return
	end
	
	local aLS = attacker:FindFirstChild("leaderstats")
	local tLS = targetPlayer:FindFirstChild("leaderstats")
	if not aLS or not tLS then return end
	
	local aB = aLS:FindFirstChild("Brainrots")
	local tB = tLS:FindFirstChild("Brainrots")
	if not aB or not tB then return end
	
	local stolen = math.floor(tB.Value * 0.10)
	if stolen < 1 then stolen = 1 end
	
	tB.Value = tB.Value - stolen
	aB.Value = aB.Value + stolen
	
	-- Knockback target
	tRoot.AssemblyLinearVelocity = (tRoot.Position - aRoot.Position).Unit * 60 + Vector3.new(0, 40, 0)
	
	-- STOLEN! Tag
	local tag = Instance.new("BillboardGui", tRoot)
	tag.Size = UDim2.new(0, 150, 0, 50)
	tag.StudsOffset = Vector3.new(0, 3, 0)
	tag.AlwaysOnTop = true
	local tl = Instance.new("TextLabel", tag)
	tl.Size = UDim2.new(1,0,1,0)
	tl.BackgroundTransparency = 1
	tl.Text = "STOLEN!"
	tl.TextColor3 = Color3.fromRGB(255, 100, 0)
	tl.TextScaled = true
	tl.Font = Enum.Font.GothamBold
	game:GetService("Debris"):AddItem(tag, 2)
	
	local ev = ReplicatedStorage:FindFirstChild("Events")
	if ev then
		if ev:FindFirstChild("NotifyEvent") then
			ev.NotifyEvent:FireClient(attacker, "👋 Stole " .. stolen .. " Brainrots from " .. targetPlayer.Name .. "!")
			ev.NotifyEvent:FireClient(targetPlayer, "😱 " .. attacker.Name .. " stole " .. stolen .. " Brainrots from you!")
		end
	end
end)

print("[SYSTEM] ToolShopServer Active! 20 tools, buy/equip/steal system.")
