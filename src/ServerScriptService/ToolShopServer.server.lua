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

local BuyFoodEvent = Events:FindFirstChild("BuyFoodEvent") or Instance.new("RemoteEvent")
BuyFoodEvent.Name = "BuyFoodEvent"
BuyFoodEvent.Parent = Events

local ToolStorage = ReplicatedStorage:FindFirstChild("ToolStorage")
if not ToolStorage then
	ToolStorage = Instance.new("Folder")
	ToolStorage.Name = "ToolStorage"
	ToolStorage.Parent = ReplicatedStorage
end

local Config = require(ReplicatedStorage:WaitForChild("GameConfig", 10))
if Config and Config.TOOLS then
	for _, toolData in ipairs(Config.TOOLS) do
		local toolName = toolData.name
		if not ToolStorage:FindFirstChild(toolName) then
			local t = Instance.new("Tool")
			t.Name = toolName
			t.RequiresHandle = true
			t:SetAttribute("Price", toolData.cost or 0)
			t:SetAttribute("Category", toolData.category or "Net")
			t:SetAttribute("Tier", toolData.tier or 1)
			
			local handle = Instance.new("Part")
			handle.Name = "Handle"
			handle.Size = Vector3.new(1, 4, 1)
			handle.Color = Color3.new(math.random(), math.random(), math.random())
			handle.Material = Enum.Material.Neon
			handle.Parent = t

			if toolData.meshId and toolData.meshId ~= "" then
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.FileMesh
				mesh.MeshId = toolData.meshId
				mesh.Scale = Vector3.new(2, 2, 2)
				mesh.Parent = handle
				handle.Transparency = 1 -- Hide part, show mesh
			end
			
			t.Parent = ToolStorage
		end
	end
	
	-- Populate StarterPack with the first tool (Cardboard Box) so players spawn with it!
	local starterTool = ToolStorage:FindFirstChild("Cardboard Box")
	if starterTool then
		local clone = starterTool:Clone()
		clone.Parent = game:GetService("StarterPack")
	end
end

-- Track owned tools per player
local playerOwnedTools = {}

Players.PlayerAdded:Connect(function(player)
	playerOwnedTools[player] = {"Cardboard Box"} -- Everyone starts with this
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
	
	-- Play slap sound
	local slapSound = Instance.new("Sound")
	slapSound.SoundId = "rbxassetid://9125829631" -- Punch/Fling impact
	slapSound.Volume = 0.8
	local cloneSFX = slapSound:Clone()
	cloneSFX.Parent = tRoot
	cloneSFX:Play()
	game:GetService("Debris"):AddItem(cloneSFX, 2)

	-- Play slap particle burst
	local slapAtt = Instance.new("Attachment", tRoot)
	local p = Instance.new("ParticleEmitter", slapAtt)
	p.Color = ColorSequence.new(Color3.fromRGB(255, 100, 0))
	p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0)})
	p.Rate = 0; p.Speed = NumberRange.new(8, 16); p.SpreadAngle = Vector2.new(360, 360)
	p.Lifetime = NumberRange.new(0.3, 0.6); p.LightEmission = 0.8
	p:Emit(25)
	game:GetService("Debris"):AddItem(slapAtt, 1.0)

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

BuyFoodEvent.OnServerEvent:Connect(function(player, foodName)
	local foodData = nil
	for _, f in ipairs(Config.FOOD) do
		if f.name == foodName then foodData = f; break end
	end
	if not foodData then return end
	
	local ls = player:FindFirstChild("leaderstats")
	if not ls or not ls:FindFirstChild("Brainrots") then return end
	
	if ls.Brainrots.Value >= foodData.price then
		ls.Brainrots.Value -= foodData.price
		
		-- Apply buff
		local currentMult = player:GetAttribute("PointMultiplier") or 1
		player:SetAttribute("PointMultiplier", currentMult * foodData.multiplier)
		
		NotifyEvent:FireClient(player, "🍕 Consumed " .. foodName .. "! " .. foodData.desc)
		
		local duration = foodData.duration or 30
		
		-- Create visual particle aura around character HumanoidRootPart
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local att = Instance.new("Attachment", hrp)
			att.Name = "FoodBuffAuraAttachment"
			
			local emitter = Instance.new("ParticleEmitter", att)
			emitter.Name = "BuffAura"
			emitter.Color = ColorSequence.new(foodData.color or Color3.fromRGB(255, 215, 0))
			emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
			emitter.Rate = 30
			emitter.Speed = NumberRange.new(2, 4)
			emitter.SpreadAngle = Vector2.new(45, 45)
			emitter.Lifetime = NumberRange.new(0.6, 1.2)
			emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
			emitter.LightEmission = 0.7
			
			game:GetService("Debris"):AddItem(att, duration)
		end

		task.delay(duration, function()
			if player and player.Parent then
				local m = player:GetAttribute("PointMultiplier") or 1
				player:SetAttribute("PointMultiplier", math.max(1, m / foodData.multiplier))
				NotifyEvent:FireClient(player, "⏳ " .. foodName .. " effect expired.")
			end
		end)
	else
		NotifyEvent:FireClient(player, "❌ Not enough brainrots for " .. foodName .. "!")
	end
end)

print("[SERVER] ToolShopServer Fully Loaded with 40 tools and food!")
