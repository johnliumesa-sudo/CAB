-- AdvancedMapBuilder.server.lua
-- Pro map generation with dynamic bases, trampolines, and revenue zones
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local existing = Workspace:FindFirstChild("CatchABrainrot_ProceduralMap")
if existing then existing:Destroy() end

local MapFolder = Instance.new("Folder")
MapFolder.Name = "CatchABrainrot_ProceduralMap"
MapFolder.Parent = Workspace

local RevenueZones = Instance.new("Folder", MapFolder)
RevenueZones.Name = "RevenueZones"

local UpgradesFolder = Instance.new("Folder", MapFolder)
UpgradesFolder.Name = "Upgrades"

-- Create/Get Remote Events synchronously to avoid client infinite yields
local Events = ReplicatedStorage:FindFirstChild("Events")
if not Events then
	Events = Instance.new("Folder", ReplicatedStorage)
	Events.Name = "Events"
end

local ToggleLockdownEvent = Events:FindFirstChild("ToggleLockdownEvent")
if not ToggleLockdownEvent then
	ToggleLockdownEvent = Instance.new("RemoteEvent", Events)
	ToggleLockdownEvent.Name = "ToggleLockdownEvent"
end

local NotifyEvent = Events:FindFirstChild("NotifyEvent")
if not NotifyEvent then
	NotifyEvent = Instance.new("RemoteEvent", Events)
	NotifyEvent.Name = "NotifyEvent"
end

local function createPart(name, size, pos, color, parent, mat)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.Position = pos; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.Anchored = true; p.Parent = parent
	return p
end

local function addRevenueZone(name, size, pos, color, rate, labelText, parent)
	local rz = createPart(name, size, pos, color, parent)
	rz.Transparency = 0.8; rz.CanCollide = false
	
	local bg = Instance.new("BillboardGui", rz)
	bg.Size = UDim2.new(0, 150, 0, 50); bg.StudsOffset = Vector3.new(0, 5, 0); bg.AlwaysOnTop = true
	local tl = Instance.new("TextLabel", bg)
	tl.Size = UDim2.new(1,0,1,0); tl.BackgroundTransparency = 1; tl.Text = labelText .. "\n+" .. rate .. "/tick"
	tl.TextColor3 = Color3.fromRGB(100, 255, 100); tl.Font = Enum.Font.GothamBold; tl.TextScaled = true

	rz.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player and player:FindFirstChild("RevenueRate") then
			-- If base is in lockdown, revenue generation is halved!
			local base = parent.Parent:FindFirstChild("PlayerBase_" .. player.UserId) or parent.Parent
			local multiplier = 1
			local isLocked = base:FindFirstChild("IsLocked")
			if isLocked and isLocked.Value then
				multiplier = 0.5
			end
			player.RevenueRate.Value = math.floor(rate * multiplier)
		end
	end)
	rz.TouchEnded:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player and player:FindFirstChild("RevenueRate") then player.RevenueRate.Value = 0 end
	end)
end

local function addUpgradePad(name, pos, color, cost, boostAmt, parent)
	local pad = createPart(name, Vector3.new(10, 1, 10), pos, color, parent, Enum.Material.Neon)
	local bg = Instance.new("BillboardGui", pad)
	bg.Size = UDim2.new(0, 150, 0, 60); bg.StudsOffset = Vector3.new(0, 4, 0); bg.AlwaysOnTop = true
	local tl = Instance.new("TextLabel", bg)
	tl.Size = UDim2.new(1,0,1,0); tl.BackgroundTransparency = 1
	tl.Text = "UPGRADE\nCost: " .. cost .. "\n+" .. boostAmt .. " Multiplier"
	tl.TextColor3 = Color3.fromRGB(255, 200, 50); tl.Font = Enum.Font.GothamBold; tl.TextScaled = true

	local db = false
	pad.Touched:Connect(function(hit)
		if db then return end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player and player:FindFirstChild("leaderstats") then
			local b = player.leaderstats:FindFirstChild("Brainrots")
			if b and b.Value >= cost then
				db = true; b.Value -= cost
				player.RiskMultiplier.Value += boostAmt
				ReplicatedStorage.Events.NotifyEvent:FireClient(player, "Upgraded Multiplier!")
				task.wait(3); db = false
			end
		end
	end)
end

local function addTrampoline(name, pos, targetPos, color, parent)
	local tramp = createPart(name, Vector3.new(12, 2, 12), pos, color, parent, Enum.Material.Neon)
	tramp.Touched:Connect(function(hit)
		local hrp = hit.Parent:FindFirstChild("HumanoidRootPart")
		local humanoid = hit.Parent:FindFirstChildOfClass("Humanoid")
		if hrp and humanoid then
			-- Change state to Falling to prevent walk velocity override
			humanoid:ChangeState(Enum.HumanoidStateType.Falling)
			
			local t = 1.2; local gravity = workspace.Gravity
			local d = targetPos - hrp.Position
			local vx = d.X / t; local vz = d.Z / t
			local vy = (d.Y + 0.5 * gravity * t^2) / t
			
			hrp.AssemblyLinearVelocity = Vector3.new(vx, vy, vz)
			
			-- SFX and Visuals for professional feel
			local sfx = Workspace:FindFirstChild("SFX_Fling") or Instance.new("Sound")
			sfx.Name = "SFX_Fling"; sfx.SoundId = "rbxassetid://9125829631"; sfx.Volume = 0.5
			local cloneSFX = sfx:Clone(); cloneSFX.Parent = hrp; cloneSFX:Play()
			Debris:AddItem(cloneSFX, 2)

			-- Create dynamic neon trail
			local att0 = Instance.new("Attachment", hrp)
			att0.Position = Vector3.new(0, -2, 0)
			local att1 = Instance.new("Attachment", hrp)
			att1.Position = Vector3.new(0, 2, 0)
			
			local trail = Instance.new("Trail", hrp)
			trail.Attachment0 = att0
			trail.Attachment1 = att1
			trail.Color = ColorSequence.new(color)
			trail.FaceCamera = true
			trail.Lifetime = 0.5
			trail.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
			
			Debris:AddItem(trail, 1.8)
			Debris:AddItem(att0, 1.8)
			Debris:AddItem(att1, 1.8)
		end
	end)
end

-- Center Arena (Bigger 450x2x450 platform for the Catch Zone)
createPart("ArenaBase", Vector3.new(450, 2, 450), Vector3.new(0, -1, 0), Color3.fromRGB(20, 20, 25), MapFolder, Enum.Material.Concrete)

-- Decorate Base function
local function decorateBase(baseModel, isPrison, baseColor)
	local floor = baseModel:FindFirstChild("Floor")
	local bridge = baseModel:FindFirstChild("Bridge")
	local leftR = baseModel:FindFirstChild("RailingLeft")
	local rightR = baseModel:FindFirstChild("RailingRight")
	local forceField = baseModel:FindFirstChild("ForceField")

	if isPrison then
		-- PRISON THEME: High security metal
		if floor then
			floor.Color = Color3.fromRGB(45, 45, 50)
			floor.Material = Enum.Material.CorrodedMetal
		end
		if bridge then
			bridge.Color = Color3.fromRGB(25, 25, 25)
			bridge.Material = Enum.Material.DiamondPlate
		end
		if leftR then
			leftR.Color = Color3.fromRGB(255, 0, 0)
			leftR.Material = Enum.Material.Neon
		end
		if rightR then
			rightR.Color = Color3.fromRGB(255, 0, 0)
			rightR.Material = Enum.Material.Neon
		end
		if forceField then
			forceField.Color = Color3.fromRGB(255, 30, 30)
		end

		-- Add Prison Iron Bars around the display slots
		local slots = baseModel:FindFirstChild("DisplaySlots")
		if slots then
			for _, slot in ipairs(slots:GetChildren()) do
				local cage = Instance.new("Model", slot)
				cage.Name = "Cage"
				local size = slot.Size
				local pos = slot.Position
				local offsets = {
					Vector3.new(-size.X/2 + 0.3, size.Y/2, -size.Z/2 + 0.3),
					Vector3.new(size.X/2 - 0.3, size.Y/2, -size.Z/2 + 0.3),
					Vector3.new(-size.X/2 + 0.3, size.Y/2, size.Z/2 - 0.3),
					Vector3.new(size.X/2 - 0.3, size.Y/2, size.Z/2 - 0.3)
				}
				for _, offset in ipairs(offsets) do
					local bar = Instance.new("Part", cage)
					bar.Name = "Bar"
					bar.Size = Vector3.new(0.2, 5.5, 0.2)
					bar.Position = pos + offset + Vector3.new(0, 2.75, 0)
					bar.Anchored = true
					bar.Color = Color3.fromRGB(70, 70, 75)
					bar.Material = Enum.Material.Metal
				end
			end
		end

		-- Add searchlight tower
		local searchlight = Instance.new("Part", baseModel)
		searchlight.Name = "SearchlightTower"
		searchlight.Size = Vector3.new(4, 15, 4)
		searchlight.Position = (baseModel.Floor.CFrame * CFrame.new(0, 7.5, 40)).Position
		searchlight.Anchored = true
		searchlight.Color = Color3.fromRGB(35, 35, 40)
		searchlight.Material = Enum.Material.Concrete

		local lamp = Instance.new("Part", baseModel)
		lamp.Name = "SearchlightLamp"
		lamp.Size = Vector3.new(3, 3, 3)
		lamp.Position = searchlight.Position + Vector3.new(0, 8, 0)
		lamp.Anchored = true
		lamp.Color = Color3.fromRGB(255, 50, 50)
		lamp.Material = Enum.Material.Neon

		local spot = Instance.new("SpotLight", lamp)
		spot.Color = Color3.fromRGB(255, 30, 30)
		spot.Range = 85
		spot.Angle = 40
		spot.Brightness = 10
		spot.Face = Enum.NormalId.Front

		-- Spin the searchlight
		task.spawn(function()
			local theta = math.random() * math.pi
			while lamp and lamp.Parent do
				lamp.CFrame = CFrame.new(lamp.Position) * CFrame.Angles(0.3, theta, 0)
				theta = theta + 0.02
				task.wait()
			end
		end)
	else
		-- PARADISE THEME: Dreamy tropical neon vibes
		if floor then
			floor.Color = Color3.fromRGB(0, 200, 150)
			floor.Material = Enum.Material.Grass
		end
		if bridge then
			bridge.Color = Color3.fromRGB(100, 230, 255)
			bridge.Material = Enum.Material.Glass
			bridge.Transparency = 0.2
		end
		if leftR then
			leftR.Color = Color3.fromRGB(0, 255, 255)
			leftR.Material = Enum.Material.Neon
		end
		if rightR then
			rightR.Color = Color3.fromRGB(255, 200, 50)
			rightR.Material = Enum.Material.Neon
		end
		if forceField then
			forceField.Color = Color3.fromRGB(0, 255, 255)
		end

		-- Bubble sparkles floating in paradise
		for x = -30, 30, 15 do
			local attPart = Instance.new("Part", baseModel)
			attPart.Size = Vector3.new(1,1,1)
			attPart.Position = (baseModel.Floor.CFrame * CFrame.new(x, 1, 0)).Position
			attPart.Transparency = 1; attPart.Anchored = true; attPart.CanCollide = false
			
			local sparkles = Instance.new("Sparkles", attPart)
			sparkles.SparkleColor = Color3.fromRGB(100, 255, 200)
		end

		-- Paradise columns
		local columnPositions = {
			Vector3.new(-45, 6, -45),
			Vector3.new(45, 6, -45),
			Vector3.new(-45, 6, 45),
			Vector3.new(45, 6, 45)
		}
		for _, offset in ipairs(columnPositions) do
			local cPos = (baseModel.Floor.CFrame * CFrame.new(offset)).Position
			local col = Instance.new("Part", baseModel)
			col.Name = "ParadiseColumn"
			col.Size = Vector3.new(3, 12, 3)
			col.Position = cPos
			col.Anchored = true
			col.Color = Color3.fromRGB(240, 240, 245)
			col.Material = Enum.Material.Marble

			local glowRing = Instance.new("Part", baseModel)
			glowRing.Size = Vector3.new(4, 1, 4)
			glowRing.Position = cPos + Vector3.new(0, 6, 0)
			glowRing.Anchored = true
			glowRing.Color = Color3.fromRGB(0, 255, 255)
			glowRing.Material = Enum.Material.Neon
		end
	end
end

-- Center Octagon Prison Construction
local OctagonPrison = Instance.new("Model", MapFolder)
OctagonPrison.Name = "OctagonPrison"
local DoorsFolder = Instance.new("Folder", OctagonPrison)
DoorsFolder.Name = "Doors"

local R = 80
local wallHeight = 22
local wallThickness = 3

local vertices = {}
for j = 1, 8 do
	local angle = (math.pi * 2 / 8) * j
	table.insert(vertices, Vector3.new(math.cos(angle) * R, wallHeight / 2 - 1, math.sin(angle) * R))
end

for j = 1, 8 do
	local p1 = vertices[j]
	local p2 = vertices[j == 8 and 1 or j + 1]
	local midpoint = (p1 + p2) / 2
	local diff = p2 - p1
	local wallLength = diff.Magnitude
	local wallCFrame = CFrame.lookAt(midpoint, midpoint + diff:Cross(Vector3.new(0, 1, 0)))

	local postLength = wallLength * 0.35
	local doorLength = wallLength * 0.30

	-- Left wall post
	local leftPart = createPart("WallLeft_" .. j, Vector3.new(wallThickness, wallHeight, postLength), (wallCFrame * CFrame.new(0, 0, -wallLength / 2 + postLength / 2)).Position, Color3.fromRGB(45, 50, 55), OctagonPrison, Enum.Material.Metal)
	-- Right wall post
	local rightPart = createPart("WallRight_" .. j, Vector3.new(wallThickness, wallHeight, postLength), (wallCFrame * CFrame.new(0, 0, wallLength / 2 - postLength / 2)).Position, Color3.fromRGB(45, 50, 55), OctagonPrison, Enum.Material.Metal)
	-- Top Header beam
	local headerBeam = createPart("WallHeader_" .. j, Vector3.new(wallThickness + 1, 4, wallLength), (wallCFrame * CFrame.new(0, wallHeight / 2 - 2, 0)).Position, Color3.fromRGB(30, 30, 35), OctagonPrison, Enum.Material.Concrete)

	-- Alert Light
	local alarmLight = createPart("AlarmLight_" .. j, Vector3.new(2, 2, 2), (wallCFrame * CFrame.new(0, wallHeight / 2, 0)).Position, Color3.fromRGB(150, 0, 0), OctagonPrison, Enum.Material.Neon)
	alarmLight.Shape = Enum.PartType.Ball
	local pLight = Instance.new("PointLight", alarmLight)
	pLight.Color = Color3.fromRGB(255, 0, 0)
	pLight.Range = 20
	pLight.Brightness = 0
	pLight.Enabled = true

	-- Octagon Door
	local door = createPart("Door", Vector3.new(wallThickness - 0.2, wallHeight - 4, doorLength + 0.2), (wallCFrame * CFrame.new(0, -2, 0)).Position, Color3.fromRGB(255, 50, 50), DoorsFolder, Enum.Material.Neon)
	door.Transparency = 0.5
	door.CanCollide = true
	door:SetAttribute("OriginalCFrame", door.CFrame)
	door:SetAttribute("OriginalSize", door.Size)
end

-- Bases
local BASE_COUNT = 8
local BASE_RADIUS = 400
local baseColors = {
	Color3.fromRGB(255, 80, 80), Color3.fromRGB(80, 255, 80), Color3.fromRGB(80, 80, 255), Color3.fromRGB(255, 255, 80),
	Color3.fromRGB(255, 80, 255), Color3.fromRGB(80, 255, 255), Color3.fromRGB(255, 150, 50), Color3.fromRGB(150, 50, 255)
}

for i = 1, BASE_COUNT do
	local angle = (math.pi * 2 / BASE_COUNT) * i
	local pos = Vector3.new(math.cos(angle) * BASE_RADIUS, 0, math.sin(angle) * BASE_RADIUS)
	local cColor = baseColors[i]
	local baseCFrame = CFrame.new(pos, Vector3.new(0, 0, 0))
	
	local BGroup = Instance.new("Model", MapFolder)
	BGroup.Name = "PlayerBase_" .. i
	
	local function relPart(name, size, offset, color, mat)
		local p = Instance.new("Part", BGroup)
		p.Name = name; p.Size = size; p.CFrame = baseCFrame * CFrame.new(offset)
		p.Anchored = true; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
		return p
	end

	-- Base Floor
	relPart("Floor", Vector3.new(100, 2, 100), Vector3.new(0, -1, 0), cColor, Enum.Material.Concrete)
	
	-- Beautiful Glass Walkway Bridge with Glowing Neon Railings connecting Base to Arena Base
	-- Bridge goes from Z = -50 (base edge) to Z = -175 (arena edge, which is radius 225 from map center)
	local bridgeLength = 125
	local bridgeCenterZ = -112.5
	local bridge = relPart("Bridge", Vector3.new(14, 2, bridgeLength), Vector3.new(0, -1, bridgeCenterZ), Color3.fromRGB(40, 40, 50), Enum.Material.Glass)
	bridge.Transparency = 0.3
	
	-- Glowing Neon Railings
	local leftRailing = relPart("RailingLeft", Vector3.new(1, 3, bridgeLength), Vector3.new(-7, 1.5, bridgeCenterZ), cColor, Enum.Material.Neon)
	leftRailing.Transparency = 0.3
	local rightRailing = relPart("RailingRight", Vector3.new(1, 3, bridgeLength), Vector3.new(7, 1.5, bridgeCenterZ), cColor, Enum.Material.Neon)
	rightRailing.Transparency = 0.3

	-- Claiming
	local OwnerVal = Instance.new("ObjectValue", BGroup)
	OwnerVal.Name = "Owner"
	local ClaimPad = relPart("ClaimPad", Vector3.new(8, 1, 8), Vector3.new(0, 0.6, 20), Color3.new(1,1,1), Enum.Material.Neon)
	ClaimPad.Touched:Connect(function(hit)
		if OwnerVal.Value then return end
		local p = Players:GetPlayerFromCharacter(hit.Parent)
		if p then
			-- Ensure no other base owned
			for _, b in ipairs(MapFolder:GetChildren()) do
				if b:FindFirstChild("Owner") and b.Owner.Value == p then return end
			end
			OwnerVal.Value = p
			ClaimPad.Color = cColor
			ReplicatedStorage.Events.NotifyEvent:FireClient(p, "Base Claimed!")
			
			-- Update base name to base owned by player for reference
			BGroup.Name = "PlayerBase_" .. p.UserId

			-- Decorate base dynamically based on Prison or Paradise choice
			local isPrison = (p:FindFirstChild("RiskMultiplier") and p.RiskMultiplier.Value >= 2.0) or false
			decorateBase(BGroup, isPrison, cColor)
		end
	end)

	-- Lockdown
	local isLocked = Instance.new("BoolValue", BGroup)
	isLocked.Name = "IsLocked"
	local field = relPart("ForceField", Vector3.new(100, 30, 100), Vector3.new(0, 15, 0), cColor, Enum.Material.ForceField)
	field.Transparency = 1; field.CanCollide = false
	isLocked.Changed:Connect(function()
		field.Transparency = isLocked.Value and 0.6 or 1
		field.CanCollide = isLocked.Value
		
		-- Suspend/Halve revenue rates on lockdown activation for balance
		local owner = OwnerVal.Value
		if owner then
			local rr = owner:FindFirstChild("RevenueRate")
			if rr and rr.Value > 0 then
				rr.Value = isLocked.Value and math.floor(rr.Value * 0.5) or rr.Value
			end
		end
	end)

	-- Slots (40 High-Tech Display slots placed perfectly on Left and Right walls to avoid overlap!)
	local Slots = Instance.new("Folder", BGroup)
	Slots.Name = "DisplaySlots"
	
	-- Spacing for 20 slots per wall along Z axis (from Z = -40 to 40)
	local startZ = -40
	local endZ = 40
	local slotCountPerSide = 20
	local spacing = (endZ - startZ) / (slotCountPerSide - 1)
	
	for s = 1, 40 do
		local isLeft = (s <= 20)
		local idx = isLeft and s or (s - 20)
		local zOffset = startZ + (idx - 1) * spacing
		local xOffset = isLeft and -45 or 45
		
		-- base plate
		local slotPlate = relPart("Slot_"..s, Vector3.new(4.5, 0.8, 4.5), Vector3.new(xOffset, 0.4, zOffset), Color3.fromRGB(30, 30, 35), Enum.Material.SmoothPlastic)
		slotPlate.Parent = Slots
		
		-- neon border glow
		local slotGlow = relPart("SlotGlow_"..s, Vector3.new(4.8, 0.2, 4.8), Vector3.new(xOffset, 0.05, zOffset), cColor, Enum.Material.Neon)
		slotGlow.Transparency = 0.4
		slotGlow.Parent = slotPlate
	end

	-- Revenue Cells
	addRevenueZone("Cell1", Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(-30, 2.5, -30)).Position, cColor, 10, "Tier 1 Cell", RevenueZones)
	addRevenueZone("Cell2", Vector3.new(20, 5, 20), (baseCFrame * CFrame.new(30, 2.5, -30)).Position, cColor, 50, "Tier 2 Cell", RevenueZones)
	
	-- Trampolines (Offset symmetrically from bridge at X = -25 and X = 25!)
	-- Left side launches player to Catch Zone center
	local trampPos = (baseCFrame * CFrame.new(-25, 1.5, -30)).Position
	addTrampoline("ToArena_"..i, trampPos, Vector3.new(0, 10, 0), cColor, MapFolder)
	
	-- Right side is the Arena return pad that launches back to player base floor
	local returnPos = (baseCFrame * CFrame.new(25, 1.5, -175)).Position -- Edge of Arena
	addTrampoline("ToBase_"..i, returnPos, (baseCFrame * CFrame.new(0, 10, 0)).Position, cColor, MapFolder)
end

-- Connect Server-Side ToggleLockdown Handler
ToggleLockdownEvent.OnServerEvent:Connect(function(player)
	for _, base in ipairs(MapFolder:GetChildren()) do
		if base.Name:match("PlayerBase") and base:FindFirstChild("Owner") and base.Owner.Value == player then
			local isLocked = base:FindFirstChild("IsLocked")
			if isLocked then
				isLocked.Value = not isLocked.Value
				local msg = isLocked.Value and "🚨 Base Lockdown Activated!" or "🔓 Base Lockdown Deactivated!"
				ReplicatedStorage.Events.NotifyEvent:FireClient(player, msg)
			end
			break
		end
	end
end)

print("[SYSTEM] AdvancedMapBuilder deployed with walkways, arena border, grid-slots, and lockdown events.")
