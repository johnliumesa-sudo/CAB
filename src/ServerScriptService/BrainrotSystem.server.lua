-- BrainrotSystem.server.lua
-- Types, Rarity, Walking/Running AI, BillboardGuis, Tool-Based Catching, Effects

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_BRAINROTS = 40
local CATCH_ZONE_RADIUS = 220

local BrainrotsFolder = Workspace:FindFirstChild("ActiveBrainrots")
if not BrainrotsFolder then
	BrainrotsFolder = Instance.new("Folder")
	BrainrotsFolder.Name = "ActiveBrainrots"
	BrainrotsFolder.Parent = Workspace
end

local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- ============================================
-- ASSET DATABASE (entries with REAL textures)
-- ============================================
local brainrotAssets = {
	{Name = "LaserDown",     MeshId = "rbxassetid://14884214647",     TextureID = "rbxassetid://14884214739"},
	{Name = "leftmesh4",     MeshId = "rbxassetid://14972373862",     TextureID = "rbxassetid://14972374196"},
	{Name = "DynamicHead",   MeshId = "rbxassetid://7672942160",      TextureID = "rbxassetid://7657196146"},
	{Name = "Handle",        MeshId = "rbxassetid://4092899858",      TextureID = "rbxassetid://4095670477"},
	{Name = "Toilet",        MeshId = "rbxassetid://14654949322",     TextureID = "rbxassetid://14604916481"},
	{Name = "Toilet2",       MeshId = "rbxassetid://14891455691",     TextureID = "rbxassetid://14681887671"},
	{Name = "scientist",     MeshId = "rbxassetid://14991288836",     TextureID = "rbxassetid://15049630210"},
	{Name = "Toilet3",       MeshId = "rbxassetid://14817539565",     TextureID = "rbxassetid://14817621112"},
	{Name = "Object35",      MeshId = "rbxassetid://16402474636",     TextureID = "rbxassetid://16402605207"},
	{Name = "TV",            MeshId = "rbxassetid://13822717130",     TextureID = "rbxassetid://13801137962"},
	{Name = "Spider1",       MeshId = "rbxassetid://4873208747",      TextureID = "rbxassetid://4873149723"},
	{Name = "toiltoil",      MeshId = "rbxassetid://15287413987",     TextureID = "rbxassetid://15287447514"},
	{Name = "Cube",          MeshId = "rbxassetid://128787968723307", TextureID = "rbxassetid://99621377159313"},
	{Name = "trippitroppi",  MeshId = "rbxassetid://92983493042296",  TextureID = "rbxassetid://123181229238667"},
	{Name = "Borbardillo",   MeshId = "rbxassetid://134898165797925", TextureID = "rbxassetid://76188612582285"},
	{Name = "Tralalelo",     MeshId = "rbxassetid://93112902198457",  TextureID = "rbxassetid://93700426357888"},
	{Name = "Circle001",     MeshId = "rbxassetid://125113017477684", TextureID = "rbxassetid://115477776657934"},
	{Name = "Cube010",       MeshId = "rbxassetid://133290460944865", TextureID = "rbxassetid://76481043396581"},
	{Name = "Cube012",       MeshId = "rbxassetid://89669946437234",  TextureID = "rbxassetid://102193368456602"},
	{Name = "Cube001",       MeshId = "rbxassetid://132557376058255", TextureID = "rbxassetid://140163581335225"},
}

-- Split into TEXTURED (built-in, above) and UNTEXTURED (BrainrotIDs) pools
local texturedAssets = {}
local untexturedAssets = {}
for _, a in ipairs(brainrotAssets) do
	if a.TextureID and a.TextureID ~= "" and a.TextureID ~= "rbxassetid://" then
		table.insert(texturedAssets, a)
	else
		table.insert(untexturedAssets, a)
	end
end

local success, extraAssets = pcall(function()
	return require(script.Parent.BrainrotIDs)
end)
if success and extraAssets then
	for _, asset in ipairs(extraAssets) do
		if asset.TextureID and asset.TextureID ~= "" and asset.TextureID ~= "rbxassetid://" then
			table.insert(texturedAssets, asset)
		else
			table.insert(untexturedAssets, asset)
		end
		table.insert(brainrotAssets, asset)
	end
	print("[BrainrotSystem] Loaded extras. Textured: " .. #texturedAssets .. ", Untextured: " .. #untexturedAssets)
else
	warn("[BrainrotSystem] BrainrotIDs not found. Textured: " .. #texturedAssets)
end

local function pickAsset()
	-- 70% chance to use a TEXTURED asset so they look proper
	if #texturedAssets > 0 and (math.random() < 0.70 or #untexturedAssets == 0) then
		return texturedAssets[math.random(1, #texturedAssets)]
	elseif #untexturedAssets > 0 then
		return untexturedAssets[math.random(1, #untexturedAssets)]
	else
		return brainrotAssets[math.random(1, #brainrotAssets)]
	end
end

-- ============================================
-- RARITY ROLLER
-- ============================================
local totalWeight = 0
for _, r in ipairs(Config.RARITY) do
	totalWeight = totalWeight + r.weight
end

local function rollRarity()
	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, r in ipairs(Config.RARITY) do
		cumulative = cumulative + r.weight
		if roll <= cumulative then
			return r
		end
	end
	return Config.RARITY[1]
end

local function rollType()
	return Config.TYPES[math.random(1, #Config.TYPES)]
end

-- ============================================
-- CATCH CHANCE BY RARITY
-- ============================================
local CATCH_CHANCES = {
	Common = 1.0,
	Uncommon = 0.85,
	Rare = 0.65,
	Epic = 0.40,
	Legendary = 0.20,
}

local function getCatchChance(rarityName, toolTier)
	local base = CATCH_CHANCES[rarityName] or 1.0
	local tierBonus = ((toolTier or 1) - 1) * 0.10
	return math.min(base + tierBonus, 1.0)
end

-- ============================================
-- BILLBOARD GUI
-- ============================================
local function createBillboard(part, brainrotType, rarity)
	local bbg = Instance.new("BillboardGui")
	bbg.Size = UDim2.new(5, 0, 2.5, 0)
	bbg.StudsOffset = Vector3.new(0, 4, 0)
	bbg.AlwaysOnTop = false
	bbg.MaxDistance = 80
	bbg.Parent = part

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.BackgroundTransparency = 0.2
	frame.Parent = bbg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", frame)
	stroke.Color = rarity.color
	stroke.Thickness = 2

	local typeLabel = Instance.new("TextLabel")
	typeLabel.Size = UDim2.new(1, 0, 0.5, 0)
	typeLabel.BackgroundTransparency = 1
	typeLabel.Text = brainrotType.emoji .. " " .. brainrotType.name
	typeLabel.TextColor3 = Color3.new(1, 1, 1)
	typeLabel.Font = Enum.Font.GothamBold
	typeLabel.TextScaled = true
	typeLabel.Parent = frame

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size = UDim2.new(1, 0, 0.3, 0)
	rarityLabel.Position = UDim2.new(0, 0, 0.5, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = "⭐ " .. rarity.name .. " | " .. rarity.points .. " pts"
	rarityLabel.TextColor3 = rarity.color
	rarityLabel.Font = Enum.Font.GothamMedium
	rarityLabel.TextScaled = true
	rarityLabel.Parent = frame

	local toolLabel = Instance.new("TextLabel")
	toolLabel.Size = UDim2.new(1, 0, 0.2, 0)
	toolLabel.Position = UDim2.new(0, 0, 0.8, 0)
	toolLabel.BackgroundTransparency = 1
	toolLabel.Text = "🛠️ " .. table.concat(brainrotType.tools, ", ")
	toolLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	toolLabel.Font = Enum.Font.Gotham
	toolLabel.TextScaled = true
	toolLabel.Parent = frame
end

-- ============================================
-- VISUAL EFFECTS
-- ============================================
local function applyEffects(part, brainrotType, rarity)
	if not part:GetAttribute("HasTexture") then
		task.spawn(function()
			while part and part.Parent do
				TweenService:Create(part, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {Color = rarity.color}):Play()
				task.wait(1.6)
			end
		end)
	end

	local attachment = Instance.new("Attachment", part)

	if brainrotType.effect == "Splash" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 15; p.Speed = NumberRange.new(2, 5); p.Lifetime = NumberRange.new(0.5, 1)
	elseif brainrotType.effect == "Feathers" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(255, 255, 230))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 8; p.Speed = NumberRange.new(1, 3); p.SpreadAngle = Vector2.new(180, 180); p.Lifetime = NumberRange.new(1, 2)
	elseif brainrotType.effect == "Smoke" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(50, 50, 50))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 2)})
		p.Rate = 10; p.Speed = NumberRange.new(0.5, 2)
		p.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
		p.Lifetime = NumberRange.new(1, 2)
	elseif brainrotType.effect == "Sparkle" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 20; p.Speed = NumberRange.new(3, 6); p.SpreadAngle = Vector2.new(360, 360)
		p.Lifetime = NumberRange.new(0.3, 0.8); p.LightEmission = 1
	end
end

-- ============================================
-- WALKING / RUNNING AI
-- ============================================
local function applyMovementAI(part, rarity, brainrotType)
	local bv = Instance.new("BodyVelocity", part)
	bv.Velocity = Vector3.zero; bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)

	local bav = Instance.new("BodyAngularVelocity", part)
	bav.AngularVelocity = Vector3.new(0, math.random(-3, 3), 0); bav.MaxTorque = Vector3.new(5e4, 5e4, 5e4)

	local gravOff = brainrotType.name == "Flying" and 1.1 or (brainrotType.name == "Water" and 0.95 or 0.9)
	local bf = Instance.new("BodyForce", part)
	bf.Force = Vector3.new(0, part:GetMass() * workspace.Gravity * gravOff, 0)

	local speed = rarity.speed

	task.spawn(function()
		local wanderTarget, stateTimer = part.Position, 0
		while part and part.Parent do
			local closest, closestDist = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				local c = plr.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 then
					local d = (part.Position - r.Position).Magnitude
					if d < closestDist then closestDist = d; closest = r end
				end
			end

			if closest and closestDist <= 40 then
				local flee = (part.Position - closest.Position).Unit
				bv.Velocity = flee * speed * 1.5 + Vector3.new(math.random(-5,5), 0, math.random(-5,5))
				if brainrotType.name == "Flying" then bv.Velocity = bv.Velocity + Vector3.new(0, math.random(5,15), 0) end
				bav.AngularVelocity = Vector3.new(0, math.random(-10,10), 0)
			elseif closest and closestDist <= 100 then
				stateTimer = stateTimer + 1
				if stateTimer > 5 then wanderTarget = part.Position + Vector3.new(math.random(-50,50), 0, math.random(-50,50)); stateTimer = 0 end
				local dir = wanderTarget - part.Position
				bv.Velocity = dir.Magnitude > 2 and dir.Unit * speed * 0.6 or Vector3.zero
			else
				stateTimer = stateTimer + 1
				if stateTimer > 10 then
					local a = math.random() * math.pi * 2
					wanderTarget = Vector3.new(math.cos(a) * math.random(20, CATCH_ZONE_RADIUS), part.Position.Y, math.sin(a) * math.random(20, CATCH_ZONE_RADIUS))
					stateTimer = 0
				end
				local dir = wanderTarget - part.Position
				if dir.Magnitude > 3 then bv.Velocity = dir.Unit * speed * 0.4
				else bv.Velocity = Vector3.zero; bav.AngularVelocity = Vector3.new(0, math.random(-2,2), 0) end
			end

			if part.Position.Magnitude > CATCH_ZONE_RADIUS + 50 then bv.Velocity = -part.Position.Unit * speed end
			if brainrotType.name == "Flying" then
				if part.Position.Y > 50 then bv.Velocity = bv.Velocity - Vector3.new(0,10,0)
				elseif part.Position.Y < 5 then bv.Velocity = bv.Velocity + Vector3.new(0,10,0) end
			end
			task.wait(0.3)
		end
	end)
end

-- ============================================
-- TOOL CATEGORY DETECTION
-- ============================================
local function getPlayerToolInfo(player)
	local character = player.Character
	if not character then return nil, 1 end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			return child:GetAttribute("Category") or "Net", child:GetAttribute("Tier") or 1
		end
	end
	return nil, 1
end

local function canCatchWithTool(player, brainrotType)
	local toolCat, toolTier = getPlayerToolInfo(player)
	if not toolCat then return false, 1 end
	for _, allowed in ipairs(brainrotType.tools) do
		if toolCat == allowed then return true, toolTier end
	end
	if toolCat == "Glove" then return true, math.max(1, toolTier - 1) end
	return false, toolTier
end

-- ============================================
-- SPAWN BRAINROT
-- ============================================
local function spawnBrainrot()
	if #BrainrotsFolder:GetChildren() >= MAX_BRAINROTS then return end
	if #brainrotAssets == 0 then return end

	local rarity = rollRarity()
	local brainrotType = rollType()
	local chosenData = pickAsset()

	local rot = Instance.new("Part")
	rot.Name = "Brainrot_" .. rarity.name .. "_" .. brainrotType.name
	rot.Size = Vector3.new(3, 3, 3)
	rot.Material = Enum.Material.SmoothPlastic

	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = chosenData.MeshId

	local hasTexture = chosenData.TextureID and chosenData.TextureID ~= "" and chosenData.TextureID ~= "rbxassetid://"
	if hasTexture then
		mesh.TextureId = chosenData.TextureID
		rot.Color = Color3.new(1, 1, 1)
		rot:SetAttribute("HasTexture", true)
	else
		rot.Color = rarity.color
		rot:SetAttribute("HasTexture", false)
	end

	mesh.Scale = Vector3.new(1, 1, 1)
	mesh.Parent = rot

	if rarity.name == "Legendary" or rarity.name == "Epic" then
		local light = Instance.new("PointLight", rot)
		light.Color = rarity.color; light.Range = 20; light.Brightness = 3
	end

	rot:SetAttribute("Rarity", rarity.name)
	rot:SetAttribute("Type", brainrotType.name)
	rot:SetAttribute("Points", rarity.points)
	rot:SetAttribute("AssetName", chosenData.Name)

	local angle = math.random() * math.pi * 2
	local dist = math.random(20, CATCH_ZONE_RADIUS)
	local spawnY = brainrotType.name == "Flying" and math.random(15, 35) or 5
	rot.Position = Vector3.new(math.cos(angle) * dist, spawnY, math.sin(angle) * dist)
	rot.Anchored = false
	rot.CanCollide = true
	rot.Parent = BrainrotsFolder

	createBillboard(rot, brainrotType, rarity)
	applyEffects(rot, brainrotType, rarity)
	applyMovementAI(rot, rarity, brainrotType)

	local debounce = false
	rot.Touched:Connect(function(hit)
		if debounce then return end
		local character = hit.Parent
		if not character then return end
		if character:IsA("Tool") then character = character.Parent end
		if not character then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return end

		local canCatch, toolTier = canCatchWithTool(player, brainrotType)
		if not canCatch then
			local ev = ReplicatedStorage:FindFirstChild("Events")
			if ev and ev:FindFirstChild("NotifyEvent") then
				ev.NotifyEvent:FireClient(player, "❌ Wrong tool! " .. brainrotType.name .. " needs: " .. table.concat(brainrotType.tools, " or "))
			end
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.AssemblyLinearVelocity = (hrp.Position - rot.Position).Unit * 50 + Vector3.new(0, 30, 0) end
			return
		end

		-- Rarity catch chance
		local chance = getCatchChance(rarity.name, toolTier)
		if math.random() > chance then
			debounce = true
			local ev = ReplicatedStorage:FindFirstChild("Events")
			if ev and ev:FindFirstChild("NotifyEvent") then
				ev.NotifyEvent:FireClient(player, "💨 " .. rarity.name .. " " .. brainrotType.name .. " escaped! (" .. math.floor(chance*100) .. "% chance)")
			end
			local bv = rot:FindFirstChildOfClass("BodyVelocity")
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if bv and hrp then bv.Velocity = (rot.Position - hrp.Position).Unit * rarity.speed * 3 end
			task.wait(1.5)
			debounce = false
			return
		end

		debounce = true

		local multiplier = (player:FindFirstChild("RiskMultiplier") and player.RiskMultiplier.Value) or 1

		-- SFX
		local sfx = Workspace:FindFirstChild("SFX_Catch")
		if sfx then
			local c = sfx:Clone(); c.Parent = hit; c:Play(); Debris:AddItem(c, 2)
		end

		-- Particles
		local att = Instance.new("Attachment", hit)
		local p = Instance.new("ParticleEmitter", att)
		p.Color = ColorSequence.new(rarity.color)
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 0; p.Speed = NumberRange.new(5, 12); p.SpreadAngle = Vector2.new(360, 360)
		p.Lifetime = NumberRange.new(0.5, 1); p.LightEmission = 0.8
		p:Emit(30); Debris:AddItem(att, 1.5)

		-- Score
		local ls = player:FindFirstChild("leaderstats")
		if ls then
			local b = ls:FindFirstChild("Brainrots")
			if b then b.Value = b.Value + math.floor(rarity.points * multiplier) end
		end

		-- Notify
		local ev = ReplicatedStorage:FindFirstChild("Events")
		if ev and ev:FindFirstChild("BrainrotCollectedEvent") then
			ev.BrainrotCollectedEvent:FireClient(player, brainrotType.emoji .. " " .. rarity.name .. " " .. brainrotType.name .. " caught! +" .. math.floor(rarity.points * multiplier))
		end

		rot:Destroy()
	end)

	local despawnTime = ({Legendary=15, Epic=20, Rare=25})[rarity.name] or 30
	Debris:AddItem(rot, despawnTime)
end

-- ============================================
-- SPAWN LOOP
-- ============================================
task.spawn(function()
	while true do
		local n = #BrainrotsFolder:GetChildren()
		task.wait(1 + (n / MAX_BRAINROTS) * 3)
		spawnBrainrot()
	end
end)

print("[SYSTEM] BrainrotSystem Active! Part+SpecialMesh, Rarity Catch Chance, Tool Detection.")
