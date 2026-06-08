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

-- Jailbreak loop removed
