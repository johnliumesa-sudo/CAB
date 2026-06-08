local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local EventsFolder = ReplicatedStorage:FindFirstChild("Events")
if not EventsFolder then
	EventsFolder = Instance.new("Folder")
	EventsFolder.Name = "Events"
	EventsFolder.Parent = ReplicatedStorage
end

local function makeEvent(name)
	local e = EventsFolder:FindFirstChild(name)
	if not e then
		e = Instance.new("RemoteEvent")
		e.Name = name
		e.Parent = EventsFolder
	end
	return e
end

local NotifyEvent = makeEvent("NotifyEvent")
local ToggleLockdownEvent = makeEvent("ToggleLockdownEvent")
local BrainrotCollectedEvent = makeEvent("BrainrotCollectedEvent")
local TeamSelectEvent = makeEvent("TeamSelectEvent")
local BuyFoodEvent = makeEvent("BuyFoodEvent")

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player
	local b = Instance.new("IntValue")
	b.Name = "Brainrots"
	b.Value = 0
	b.Parent = ls
	local rm = Instance.new("NumberValue")
	rm.Name = "RiskMultiplier"
	rm.Value = 1.0
	rm.Parent = player
	local rr = Instance.new("NumberValue")
	rr.Name = "RevenueRate"
	rr.Value = 0
	rr.Parent = player
	b.Changed:Connect(function(newVal)
		if newVal <= -100 then
			b.Value = 0
			rm.Value = 1.0
			player:LoadCharacter()
			NotifyEvent:FireClient(player, "BANKRUPTCY! Reset to base stats!")
		end
	end)
	player.CharacterAdded:Connect(function(character)
		local ff = Instance.new("ForceField")
		ff.Visible = true
		ff.Parent = character
		Debris:AddItem(ff, 5)
	end)
end)

TeamSelectEvent.OnServerEvent:Connect(function(player, choice)
	if choice == "PRISON" then
		player.RiskMultiplier.Value = 2.0
		NotifyEvent:FireClient(player, "PRISON MODE: 2x Points, but dangerous!")
	elseif choice == "PARADISE" then
		player.RiskMultiplier.Value = 1.0
		NotifyEvent:FireClient(player, "PARADISE MODE: Safe and steady.")
	end
end)

task.spawn(function()
	while true do
		task.wait(10)
		for _, player in ipairs(Players:GetPlayers()) do
			local rr = player:FindFirstChild("RevenueRate")
			local ls = player:FindFirstChild("leaderstats")
			if rr and ls then
				local b = ls:FindFirstChild("Brainrots")
				if b and rr.Value > 0 then
					b.Value = b.Value + math.floor(rr.Value)
				end
			end
		end
	end
end)

-- Jailbreak Event Loop
local TweenService = game:GetService("TweenService")

task.spawn(function()
	while true do
		task.wait(math.random(40, 60)) -- Jailbreak event every 40-60 seconds

		local MapFolder = workspace:FindFirstChild("CatchABrainrot_ProceduralMap")
		local octagon = MapFolder and MapFolder:FindFirstChild("OctagonPrison")
		if not octagon then continue end

		-- 1. Broadcast global escape popup alert to HUD
		for _, player in ipairs(Players:GetPlayers()) do
			NotifyEvent:FireClient(player, "🚨 JAILBREAK! The brainrots have ESCAPED from the octagon prison! 🚨")
		end

		-- 2. Play Alarm Siren Sound
		local alarmSFX = Instance.new("Sound", workspace)
		alarmSFX.Name = "JailbreakAlarm"
		alarmSFX.SoundId = "rbxassetid://9114227181" -- Cinematic Alert/Siren
		alarmSFX.Looped = true
		alarmSFX.Volume = 0.6
		alarmSFX:Play()

		-- 3. Flash Alarm Lights
		local flashing = true
		task.spawn(function()
			while flashing do
				for _, child in ipairs(octagon:GetChildren()) do
					if child.Name:match("AlarmLight") then
						local light = child:FindFirstChildOfClass("PointLight")
						if child.Color == Color3.fromRGB(150, 0, 0) then
							child.Color = Color3.fromRGB(255, 30, 30)
							if light then light.Brightness = 12 end
						else
							child.Color = Color3.fromRGB(150, 0, 0)
							if light then light.Brightness = 0 end
						end
					end
				end
				task.wait(0.35)
			end
			-- Reset lights
			for _, child in ipairs(octagon:GetChildren()) do
				if child.Name:match("AlarmLight") then
					child.Color = Color3.fromRGB(150, 0, 0)
					local light = child:FindFirstChildOfClass("PointLight")
					if light then light.Brightness = 0 end
				end
			end
		end)

		-- 4. Open Prison Doors
		local doors = octagon:FindFirstChild("Doors")
		if doors then
			for _, door in ipairs(doors:GetChildren()) do
				door.CanCollide = false
				TweenService:Create(door, TweenInfo.new(0.6, Enum.EasingStyle.Sine), {
					Transparency = 0.92,
					Color = Color3.fromRGB(0, 255, 120)
				}):Play()
			end
		end

		-- 5. Signal Brainrot AI to scatter
		workspace:SetAttribute("JailbreakActive", true)

		-- Duration of jailbreak
		task.wait(15)

		-- 6. Stop flashing and clean up sound
		flashing = false
		alarmSFX:Stop()
		alarmSFX:Destroy()

		-- 7. Close Prison Doors
		if doors then
			for _, door in ipairs(doors:GetChildren()) do
				door.CanCollide = true
				TweenService:Create(door, TweenInfo.new(0.6, Enum.EasingStyle.Sine), {
					Transparency = 0.5,
					Color = Color3.fromRGB(255, 50, 50)
				}):Play()
			end
		end

		-- 8. Turn off scatter AI signal
		workspace:SetAttribute("JailbreakActive", false)

		-- 9. Notify players
		for _, player in ipairs(Players:GetPlayers()) do
			NotifyEvent:FireClient(player, "🔒 Jailbreak over. Prison doors are locked!")
		end
	end
end)
