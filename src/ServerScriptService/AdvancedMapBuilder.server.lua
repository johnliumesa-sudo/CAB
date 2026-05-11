local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local existing = Workspace:FindFirstChild("CatchABrainrot_ProceduralMap")
if existing then existing:Destroy() end

local MapFolder = Instance.new("Folder")
MapFolder.Name = "CatchABrainrot_ProceduralMap"
MapFolder.Parent = Workspace

local RevenueZones = Instance.new("Folder")
RevenueZones.Name = "RevenueZones"
RevenueZones.Parent = MapFolder

local UpgradesFolder = Instance.new("Folder")
UpgradesFolder.Name = "Upgrades"
UpgradesFolder.Parent = MapFolder

local function createPart(name, size, pos, color, parent, mat)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Parent = parent
	return p
end

local function addRevenueZone(name, size, pos, color, rate, labelText, parent)
	local rz = createPart(name, size, pos, color, parent)
	rz.Transparency = 0.8
	rz.CanCollide = false
	
	local bg = Instance.new("BillboardGui")
	bg.Size = UDim2.new(0, 150, 0, 50)
	bg.StudsOffset = Vector3.new(0, 5, 0)
	bg.AlwaysOnTop = true
	bg.Parent = rz
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1,0,1,0)
	tl.BackgroundTransparency = 1
	tl.Text = labelText .. "\n+" .. rate .. "/tick"
	tl.TextColor3 = Color3.fromRGB(100, 255, 100)
	tl.Font = Enum.Font.GothamBold
	tl.TextScaled = true
	tl.Parent = bg

	rz.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if player and player:FindFirstChild("RevenueRate") then
			-- In tycoon style, usually only the owner gets it, but for simplicity, stepping on it grants it
			player.RevenueRate.Value = rate
		end
	end)
	rz.TouchEnded:Connect(function(hit)
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if player and player:FindFirstChild("RevenueRate") then
			player.RevenueRate.Value = 0
		end
	end)
end

local function addUpgradePad(name, pos, color, cost, boostAmt, parent)
	local pad = createPart(name, Vector3.new(10, 1, 10), pos, color, parent, Enum.Material.Neon)
	local bg = Instance.new("BillboardGui")
	bg.Size = UDim2.new(0, 150, 0, 60)
	bg.StudsOffset = Vector3.new(0, 4, 0)
	bg.AlwaysOnTop = true
	bg.Parent = pad
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1,0,1,0)
	tl.BackgroundTransparency = 1
	tl.Text = "UPGRADE\nCost: " .. cost .. "\n+" .. boostAmt .. " Multiplier"
	tl.TextColor3 = Color3.fromRGB(255, 200, 50)
	tl.Font = Enum.Font.GothamBold
	tl.TextScaled = true
	tl.Parent = bg

	local db = false
	pad.Touched:Connect(function(hit)
		if db then return end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player and player:FindFirstChild("leaderstats") then
			local b = player.leaderstats:FindFirstChild("Brainrots")
			local rm = player:FindFirstChild("RiskMultiplier")
			if b and rm and b.Value >= cost then
				db = true
				b.Value = b.Value - cost
				rm.Value = rm.Value + boostAmt
				local ev = ReplicatedStorage:FindFirstChild("Events")
				if ev and ev:FindFirstChild("NotifyEvent") then
					ev.NotifyEvent:FireClient(player, "Upgraded Multiplier by " .. boostAmt .. "!")
				end
				pad.Color = Color3.fromRGB(100, 255, 100)
				task.wait(1)
				pad.Color = color
				task.wait(2)
				db = false
			end
		end
	end)
end

-- Center Arena
local Arena = createPart("ArenaBase", Vector3.new(300, 2, 300), Vector3.new(0, -1, 0), Color3.fromRGB(50, 60, 70), MapFolder, Enum.Material.Concrete)

-- Dynamic Player Bases (Tycoon Style)
local BASE_COUNT = 8
local BASE_RADIUS = 380

local baseColors = {
	Color3.fromRGB(255, 100, 100), Color3.fromRGB(100, 255, 100),
	Color3.fromRGB(100, 100, 255), Color3.fromRGB(255, 255, 100),
	Color3.fromRGB(255, 100, 255), Color3.fromRGB(100, 255, 255),
	Color3.fromRGB(255, 150, 50),  Color3.fromRGB(150, 50, 255)
}

-- Portals
local function addPortal(name, pos, targetPos, color, parent)
	local portal = createPart(name, Vector3.new(10, 15, 2), pos, color, parent, Enum.Material.Neon)
	portal.CanCollide = false
	portal.Transparency = 0.5
	
	local frame = createPart(name.."_Frame", Vector3.new(12, 17, 3), pos, Color3.fromRGB(50,50,50), parent, Enum.Material.Metal)
	frame.CanCollide = false
	local hole = Instance.new("BlockMesh")
	hole.Parent = frame
	
	local pEmit = Instance.new("ParticleEmitter")
	pEmit.Color = ColorSequence.new(color)
	pEmit.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 0)})
	pEmit.Rate = 50
	pEmit.Speed = NumberRange.new(2, 5)
	pEmit.Lifetime = NumberRange.new(1, 2)
	pEmit.EmissionDirection = Enum.NormalId.Front
	pEmit.Parent = portal
	
	local db = false
	portal.Touched:Connect(function(hit)
		if db then return end
		local hrp = hit.Parent:FindFirstChild("HumanoidRootPart")
		if hrp then
			db = true
			hrp.CFrame = CFrame.new(targetPos)
			local sfx = game.Workspace:FindFirstChild("SFX_Catch")
			if sfx then
				local clone = sfx:Clone()
				clone.Pitch = 1.5
				clone.Parent = hit.Parent
				clone:Play()
				game:GetService("Debris"):AddItem(clone, 2)
			end
			task.wait(1)
			db = false
		end
	end)
end

for i = 1, BASE_COUNT do
	local angle = (math.pi * 2 / BASE_COUNT) * i
	local pos = Vector3.new(math.cos(angle) * BASE_RADIUS, 0, math.sin(angle) * BASE_RADIUS)
	local cColor = baseColors[i]
	
	local BGroup = Instance.new("Model")
	BGroup.Name = "PlayerBase_" .. i
	BGroup.Parent = MapFolder
	
	createPart("Floor", Vector3.new(80, 2, 80), pos + Vector3.new(0, -1, 0), cColor, BGroup, Enum.Material.Plastic)
	
	-- Walls
	createPart("WallN", Vector3.new(80, 15, 2), pos + Vector3.new(0, 6.5, -39), Color3.fromRGB(50, 50, 50), BGroup, Enum.Material.Concrete)
	createPart("WallS", Vector3.new(80, 15, 2), pos + Vector3.new(0, 6.5, 39), Color3.fromRGB(50, 50, 50), BGroup, Enum.Material.Concrete)
	createPart("WallE", Vector3.new(2, 15, 80), pos + Vector3.new(39, 6.5, 0), Color3.fromRGB(50, 50, 50), BGroup, Enum.Material.Concrete)
	createPart("WallW", Vector3.new(2, 15, 80), pos + Vector3.new(-39, 6.5, 0), Color3.fromRGB(50, 50, 50), BGroup, Enum.Material.Concrete)
	
	-- Spawn
	local Spawn = Instance.new("SpawnLocation")
	Spawn.Size = Vector3.new(10, 1, 10)
	Spawn.Position = pos + Vector3.new(0, 0.5, 20)
	Spawn.TeamColor = BrickColor.random() -- We can ignore teams for now and just let players spawn
	Spawn.Parent = BGroup
	
	-- Revenue and Upgrades
	addRevenueZone("BaseCell_"..i, Vector3.new(20, 5, 20), pos + Vector3.new(-20, 2.5, -20), cColor, 10, "Dropper Pad", RevenueZones)
	addRevenueZone("BaseCell2_"..i, Vector3.new(20, 5, 20), pos + Vector3.new(20, 2.5, -20), cColor, 20, "Super Dropper", RevenueZones)
	
	addUpgradePad("Upgrade_"..i, pos + Vector3.new(0, 0.5, 0), Color3.fromRGB(255, 255, 255), 150, 1.0, UpgradesFolder)
	
	-- Portal to arena
	local arenaPos = Vector3.new(math.cos(angle) * 50, 5, math.sin(angle) * 50)
	addPortal("PortalToArena_"..i, pos + Vector3.new(0, 7.5, -30), arenaPos, cColor, MapFolder)
	addPortal("PortalToBase_"..i, arenaPos + Vector3.new(0, 2.5, 0), pos + Vector3.new(0, 5, 0), cColor, MapFolder)
end

print("[SYSTEM] AdvancedMapBuilder deployed 8 Dynamic Bases.")
