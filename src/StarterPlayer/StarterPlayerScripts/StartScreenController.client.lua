-- StartScreenController.client.lua
-- Dynamically creates a beautiful start screen GUI with music and animations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Disable default reset and chat while in lobby
pcall(function() StarterGui:SetCore("ResetButtonCallback", false) end)
task.wait(0.5)

-- 1. Create the UI dynamically
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "StartScreen"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 100
ScreenGui.Parent = playerGui

-- Hide other HUDs
local otherGuis = {}
for _, v in ipairs(playerGui:GetChildren()) do
    if v:IsA("ScreenGui") and v.Name ~= "StartScreen" then
        otherGuis[v] = v.Enabled
        v.Enabled = false
    end
end

local Background = Instance.new("Frame")
Background.Name = "Background"
Background.Size = UDim2.new(1, 0, 1, 0)
Background.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Background.Parent = ScreenGui

-- Add a cool gradient to the background
local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 15)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 20, 60))
}
UIGradient.Rotation = 45
UIGradient.Parent = Background

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0.3, 0)
Title.Position = UDim2.new(0, 0, 0.1, 0)
Title.BackgroundTransparency = 1
Title.Text = "CATCH A BRAINROT"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextScaled = true
Title.Parent = Background

-- Add a subtle glow to the title
local TitleGlow = Title:Clone()
TitleGlow.Name = "Glow"
TitleGlow.TextColor3 = Color3.fromRGB(150, 50, 255)
TitleGlow.TextTransparency = 0.5
TitleGlow.ZIndex = Title.ZIndex - 1
TitleGlow.Parent = Title
local blur = Instance.new("UIStroke")
blur.Thickness = 5
blur.Color = Color3.fromRGB(150, 50, 255)
blur.Parent = TitleGlow

-- Create Buttons function
local function createButton(text, color, positionX)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, 0, 0.15, 0)
    btn.Position = UDim2.new(positionX, 0, 0.6, 0)
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextScaled = true
    btn.AutoButtonColor = false
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 3
    stroke.Color = Color3.new(1,1,1)
    stroke.Transparency = 0.5
    stroke.Parent = btn

    btn.Name = text:match("^%a+") .. "Btn"
    btn.Parent = Background
    
    -- Hover Animations
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {Size = UDim2.new(0.32, 0, 0.17, 0)}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 0}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {Size = UDim2.new(0.3, 0, 0.15, 0)}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 0.5}):Play()
    end)
    
    return btn
end

local PrisonBtn = createButton("PRISON\n(High Risk, High Return)", Color3.fromRGB(180, 20, 20), 0.3)
local ParadiseBtn = createButton("PARADISE\n(Low Risk, Low Return)", Color3.fromRGB(20, 150, 180), 0.7)

-- 2. Setup Epic Music
local Music = Instance.new("Sound")
Music.SoundId = "rbxassetid://1848354536" -- Epic cinematic royalty free music
Music.Looped = true
Music.Volume = 0.5
Music.Parent = Background
Music:Play()

-- 3. Handle Clicks
local function transitionOut()
    -- Fade out music
    TweenService:Create(Music, TweenInfo.new(1.5), {Volume = 0}):Play()
    -- Fade out screen
    local fadeTween = TweenService:Create(Background, TweenInfo.new(1.5), {BackgroundTransparency = 1})
    for _, child in ipairs(Background:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            TweenService:Create(child, TweenInfo.new(1.5), {TextTransparency = 1}):Play()
            if child.BackgroundTransparency < 1 then
                TweenService:Create(child, TweenInfo.new(1.5), {BackgroundTransparency = 1}):Play()
            end
        elseif child:IsA("UIStroke") then
            TweenService:Create(child, TweenInfo.new(1.5), {Transparency = 1}):Play()
        end
    end
    
    fadeTween:Play()
    fadeTween.Completed:Wait()
    ScreenGui:Destroy()
    
    -- Restore other HUDs
    for gui, wasEnabled in pairs(otherGuis) do
        if gui and gui.Parent then
            gui.Enabled = wasEnabled
        end
    end
    
    -- Re-enable reset
    pcall(function() StarterGui:SetCore("ResetButtonCallback", true) end)
end

PrisonBtn.MouseButton1Click:Connect(function()
    ReplicatedStorage.Events.TeamSelectEvent:FireServer("PRISON")
    transitionOut()
end)

ParadiseBtn.MouseButton1Click:Connect(function()
    ReplicatedStorage.Events.TeamSelectEvent:FireServer("PARADISE")
    transitionOut()
end)
