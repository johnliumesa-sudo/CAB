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

local function addTrampolineAndWalkway(name, pos, targetPos, color, parent)
	-- Walkway
	local dist = (Vector3.new(targetPos.X, 0, targetPos.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
	local dir = (targetPos - pos).Unit
	local walkPos = pos + dir * (dist / 2)
	
	-- Trampoline
	local tramp = createPart(name.."_Trampoline", Vector3.new(15, 2, 15), pos, color, parent, Enum.Material.Neon)
	local trampDb = false
	
	tramp.Touched:Connect(function(hit)
		if trampDb then return end
		local hrp = hit.Parent:FindFirstChild("HumanoidRootPart")
		if hrp then
			trampDb = true
			tramp.Color = Color3.fromRGB(255, 0, 0)
			local sfx = game.Workspace:FindFirstChild("SFX_Catch")
			if sfx then
				local clone = sfx:Clone()
				clone.Pitch = 0.5
				clone.Parent = hit.Parent
				clone:Play()
				game:GetService("Debris"):AddItem(clone, 2)
			end
			local t = 1.5
			local gravity = workspace.Gravity
			local dx = targetPos.X - hrp.Position.X
			local dz = targetPos.Z - hrp.Position.Z
			local dy = targetPos.Y - hrp.Position.Y
			local vx = dx / t
			local vz = dz / t
			local vy = (dy + 0.5 * gravity * t^2) / t
			hrp.AssemblyLinearVelocity = Vector3.new(vx, vy, vz)
			task.wait(3)
			tramp.Color = color
			trampDb = false
		end
	end)
end

for i = 1, BASE_COUNT do
	local angle = (math.pi * 2 / BASE_COUNT) * i
	local pos = Vector3.new(math.cos(angle) * BASE_RADIUS, 0, math.sin(angle) * BASE_RADIUS)
	local cColor = baseColors[i]
	
	-- CFrame that looks at the center (0,0,0)
	local baseCFrame = CFrame.new(pos, Vector3.new(0, 0, 0))
	
	local BGroup = Instance.new("Model")
	BGroup.Name = "PlayerBase_" .. i
	BGroup.Parent = MapFolder
	
	local function createRelativePart(name, size, offset, color, mat)
		local p = Instance.new("Part")
		p.Name = name; p.Size = size
		p.CFrame = baseCFrame * CFrame.new(offset)
		p.Anchored = true; p.Color = color; p.Material = mat
		p.Parent = BGroup
		return p
	end

	createRelativePart("Floor", Vector3.new(80, 2, 80), Vector3.new(0, -1, 0), cColor, Enum.Material.Plastic)
	
	-- Walls
	createRelativePart("WallN_Left", Vector3.new(35, 15, 2), Vector3.new(-22.5, 6.5, -39), Color3.fromRGB(50, 50, 50), Enum.Material.Concrete)
	createRelativePart("WallN_Right", Vector3.new(35, 15, 2), Vector3.new(22.5, 6.5, -39), Color3.fromRGB(50, 50, 50), Enum.Material.Concrete)
	createRelativePart("WallS", Vector3.new(80, 15, 2), Vector3.new(0, 6.5, 39), Color3.fromRGB(50, 50, 50), Enum.Material.Concrete)
	createRelativePart("WallE", Vector3.new(2, 15, 80), Vector3.new(39, 6.5, 0), Color3.fromRGB(50, 50, 50), Enum.Material.Concrete)
	createRelativePart("WallW", Vector3.new(2, 15, 80), Vector3.new(-39, 6.5, 0), Color3.fromRGB(50, 50, 50), Enum.Material.Concrete)
	
	-- Walkway to arena
	local distToArena = BASE_RADIUS - 150 - 40 -- center(0) -> arenaedge(150), baseedge(40)
	createRelativePart("Walkway", Vector3.new(10, 2, distToArena), Vector3.new(0, -1, -39 - distToArena/2), cColor, Enum.Material.Concrete)
	
	local Spawn = Instance.new("SpawnLocation")
	Spawn.Size = Vector3.new(10, 1, 10)
	Spawn.CFrame = baseCFrame * CFrame.new(0, 0.5, 20)
	Spawn.TeamColor = BrickColor.random() -- We can ignore teams for now and just let players spawn
	Spawn.Parent = BGroup
	
	local OwnerVal = Instance.new("ObjectValue")
	OwnerVal.Name = "Owner"
	OwnerVal.Parent = BGroup
	
	-- Base Claiming Logic
	local ClaimPad = createRelativePart("ClaimPad", Vector3.new(6, 1, 6), Vector3.new(0, 0.6, 10), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	local claimDb = false
	ClaimPad.Touched:Connect(function(hit)
		if claimDb or OwnerVal.Value then return end
		local p = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
		if p then
			-- Check if they own another base
			for _, base in ipairs(MapFolder:GetChildren()) do
				if base.Name:match("PlayerBase") and base:FindFirstChild("Owner") and base.Owner.Value == p then
					return
				end
			end
			claimDb = true
			OwnerVal.Value = p
			ClaimPad.Color = cColor
			local surface = Instance.new("SurfaceGui", ClaimPad)
			surface.Face = Enum.NormalId.Top
			local txt = Instance.new("TextLabel", surface)
			txt.Size = UDim2.new(1,0,1,0)
			txt.Text = p.Name .. "'s Base"
			txt.TextScaled = true
			txt.BackgroundTransparency = 1
			game:GetService("ReplicatedStorage").Events.NotifyEvent:FireClient(p, "You claimed a base!")
		end
	end)
	
	-- Lockdown System
	local LockdownField = createRelativePart("LockdownField", Vector3.new(80, 20, 80), Vector3.new(0, 10, 0), cColor, Enum.Material.ForceField)
	LockdownField.Transparency = 1
	LockdownField.CanCollide = false
	
	local LockBtn = createRelativePart("LockdownButton", Vector3.new(3, 3, 3), Vector3.new(-10, 2, 0), Color3.fromRGB(255, 0, 0), Enum.Material.Neon)
	local lockPrompt = Instance.new("ProximityPrompt")
	lockPrompt.ActionText = "Toggle Lockdown"
	lockPrompt.Parent = LockBtn
	
	local isLocked = Instance.new("BoolValue")
	isLocked.Name = "IsLocked"
	isLocked.Value = false
	isLocked.Parent = BGroup
	
	local function updateLockdownUI()
		local locked = isLocked.Value
		LockdownField.Transparency = locked and 0.7 or 1
		LockdownField.CanCollide = locked
		LockBtn.Color = locked and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
	end
	
	isLocked.Changed:Connect(updateLockdownUI)

	lockPrompt.Triggered:Connect(function(player)
		if OwnerVal.Value == player then
			isLocked.Value = not isLocked.Value
			game:GetService("ReplicatedStorage").Events.NotifyEvent:FireClient(player, isLocked.Value and "Base Locked Down!" or "Base Unlocked!")
		else
			game:GetService("ReplicatedStorage").Events.NotifyEvent:FireClient(player, "Not your base!")
		end
	end)
	
	game:GetService("ReplicatedStorage").Events.ToggleLockdownEvent.OnServerEvent:Connect(function(player)
		if OwnerVal.Value == player then
			isLocked.Value = not isLocked.Value
			game:GetService("ReplicatedStorage").Events.NotifyEvent:FireClient(player, isLocked.Value and "Base Locked Down!" or "Base Unlocked!")
		end
	end)
	
	-- Brainrot Display Slots
	local SlotsFolder = Instance.new("Folder")
	SlotsFolder.Name = "DisplaySlots"
	SlotsFolder.Parent = BGroup
	for s = 1, 20 do
		local slotAngle = (math.pi * 2 / 20) * s
		local slotOffset = Vector3.new(math.cos(slotAngle)*30, 1, math.sin(slotAngle)*30)
		createRelativePart("Slot_"..s, Vector3.new(4, 1, 4), slotOffset, Color3.fromRGB(150, 150, 150), Enum.Material.Neon).Parent = SlotsFolder
	end
	
	-- Revenue and Upgrades
	addRevenueZone("BaseCell_"..i, Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(-20, 2.5, -20)).Position, cColor, 10, "Dropper Pad", RevenueZones)
	addRevenueZone("BaseCell2_"..i, Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(20, 2.5, -20)).Position, cColor, 20, "Super Dropper", RevenueZones)
	addRevenueZone("BaseCell3_"..i, Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(0, 2.5, -20)).Position, cColor, 30, "Mega Dropper", RevenueZones)
	addRevenueZone("BaseCell4_"..i, Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(-20, 2.5, 20)).Position, cColor, 40, "Ultra Cell", RevenueZones)
	addRevenueZone("BaseCell5_"..i, Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(20, 2.5, 20)).Position, cColor, 50, "God Cell", RevenueZones)
	addRevenueZone("Bed1_"..i, Vector3.new(15, 3, 20), (baseCFrame * CFrame.new(0, 1.5, 20)).Position, cColor, 15, "Sleep Bed", RevenueZones)
	
	addUpgradePad("Upgrade_"..i, (baseCFrame * CFrame.new(0, 0.5, 0)).Position, Color3.fromRGB(255, 255, 255), 150, 1.0, UpgradesFolder)
	
	-- Trampolines to arena (placed at the end of the walkway)
	local trampPos = (baseCFrame * CFrame.new(0, 1.5, -39 - distToArena)).Position
	addTrampolineAndWalkway("TrampToArena_"..i, trampPos, Vector3.new(0, 5, 0), cColor, MapFolder)
	
	-- Return to base trampoline (placed in the arena)
	local returnPos = Vector3.new(math.cos(angle) * 130, 2.5, math.sin(angle) * 130)
	local trampBasePos = (baseCFrame * CFrame.new(0, 5, 0)).Position
	addTrampolineAndWalkway("TrampToBase_"..i, returnPos, trampBasePos, cColor, MapFolder)
end

print("[SYSTEM] AdvancedMapBuilder deployed 8 Dynamic Bases.")
