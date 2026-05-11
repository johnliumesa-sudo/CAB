-- Catch a Brainrot - Map Builder Script
-- Place this script in ServerScriptService and run the game, or run it in the command bar in Roblox Studio.

local InsertService = game:GetService("InsertService")

local MapFolder = Instance.new("Folder")
MapFolder.Name = "CatchABrainrot_Map"
MapFolder.Parent = workspace

local Assets = {
    PrisonBases = {
        87540760992605, -- Military Base With Cells
    },
    ParadiseBases = {
        96874206431036, -- Stylized Low Poly Tropical Island
    },
    BrainRotPrison = {
        81658152520374, -- Dystopian Chamber
    }
}

-- Function to safely load and position a model
local function loadModel(assetId, position, name)
    local success, model = pcall(function()
        return InsertService:LoadAsset(assetId)
    end)
    
    if success and model then
        model.Name = name
        model.Parent = MapFolder
        -- Move the model to the target position
        model:MoveTo(position)
        print("Successfully loaded " .. name)
    else
        warn("Failed to load asset " .. tostring(assetId) .. ": " .. tostring(model))
    end
end

-- 1. Create the Catch Zone (Large central area)
local CatchZone = Instance.new("Part")
CatchZone.Name = "CatchZone"
CatchZone.Size = Vector3.new(800, 10, 800)
CatchZone.Position = Vector3.new(0, 0, 0)
CatchZone.Anchored = true
CatchZone.BrickColor = BrickColor.new("Bright blue")
CatchZone.Material = Enum.Material.Glass
CatchZone.Transparency = 0.5
CatchZone.Parent = MapFolder

-- 2. Load Brain Rot Prison (Center, inside Catch Zone)
loadModel(Assets.BrainRotPrison[1], Vector3.new(0, 10, 0), "BrainRotPrison")

-- 3. Load Prison Bases (Left side - High Risk)
loadModel(Assets.PrisonBases[1], Vector3.new(-600, 10, 0), "PrisonBase_Left")

-- 4. Load Paradise Bases (Right side - Low Risk)
loadModel(Assets.ParadiseBases[1], Vector3.new(600, 10, 0), "ParadiseBase_Right")

print("Map generation complete! Check the 'CatchABrainrot_Map' folder in the Workspace.")
