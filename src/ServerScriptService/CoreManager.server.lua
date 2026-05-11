local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local EventsFolder = Instance.new("Folder")
EventsFolder.Name = "Events"
EventsFolder.Parent = ReplicatedStorage

local function makeEvent(name)
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = EventsFolder
	return e
end

local TeamSelectEvent = makeEvent("TeamSelectEvent")
local BrainrotCollectedEvent = makeEvent("BrainrotCollectedEvent")
local ToolEquipEvent = makeEvent("ToolEquipEvent")
local JailbreakEvent = makeEvent("JailbreakEvent")
local StealEvent = makeEvent("StealEvent")
local NotifyEvent = makeEvent("NotifyEvent")

local PrisonTeam = Instance.new("Team")
PrisonTeam.Name = "Prison (High Risk)"
PrisonTeam.TeamColor = BrickColor.new("Really red")
PrisonTeam.AutoAssignable = false
PrisonTeam.Parent = Teams

local ParadiseTeam = Instance.new("Team")
ParadiseTeam.Name = "Paradise (Low Risk)"
ParadiseTeam.TeamColor = BrickColor.new("Toothpaste")
ParadiseTeam.AutoAssignable = false
ParadiseTeam.Parent = Teams

local LobbyTeam = Instance.new("Team")
LobbyTeam.Name = "Lobby"
LobbyTeam.TeamColor = BrickColor.new("White")
LobbyTeam.AutoAssignable = true
LobbyTeam.Parent = Teams

TeamSelectEvent.OnServerEvent:Connect(function(player, selectedTeamName)
	if selectedTeamName == "Prison" then player.Team = PrisonTeam
	elseif selectedTeamName == "Paradise" then player.Team = ParadiseTeam end
	player:LoadCharacter()
end)

ToolEquipEvent.OnServerEvent:Connect(function(player, toolName)
	local tv = player:FindFirstChild("EquippedTool")
	if tv then tv.Value = toolName end
end)

StealEvent.OnServerEvent:Connect(function(attacker, victimName)
	local victim = Players:FindFirstChild(victimName)
	if not victim or attacker.Team == victim.Team then return end
	local aStats, vStats = attacker:FindFirstChild("leaderstats"), victim:FindFirstChild("leaderstats")
	if not aStats or not vStats then return end
	local aB, vB = aStats:FindFirstChild("Brainrots"), vStats:FindFirstChild("Brainrots")
	if not aB or not vB then return end
	local stealAmt = math.min(math.floor(vB.Value * 0.05), 50)
	if stealAmt <= 0 then return end
	vB.Value = vB.Value - stealAmt
	aB.Value = aB.Value + stealAmt
	NotifyEvent:FireClient(attacker, "Stole " .. stealAmt .. " from " .. victim.Name .. "!")
	NotifyEvent:FireClient(victim, attacker.Name .. " stole " .. stealAmt .. " from you!")
end)

Players.PlayerAdded:Connect(function(player)
	player.Team = LobbyTeam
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
	local et = Instance.new("StringValue")
	et.Name = "EquippedTool"
	et.Value = "Net"
	et.Parent = player
	local rr = Instance.new("NumberValue")
	rr.Name = "RevenueRate"
	rr.Value = 0
	rr.Parent = player
	b.Changed:Connect(function(newVal)
		if newVal <= -100 then
			b.Value = 0
			rm.Value = 1.0
			player.Team = LobbyTeam
			player:LoadCharacter()
			NotifyEvent:FireClient(player, "BANKRUPTCY! Sent back to Lobby!")
		end
	end)
	player.CharacterAdded:Connect(function(character)
		local ff = Instance.new("ForceField")
		ff.Visible = true
		ff.Parent = character
		if player.Team == PrisonTeam then
			rm.Value = 2.5
			ff.Visible = false
			Debris:AddItem(ff, 0)
		elseif player.Team == ParadiseTeam then
			rm.Value = 1.0
			Debris:AddItem(ff, 10)
		else
			rm.Value = 1.0
			Debris:AddItem(ff, 5)
		end
	end)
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

task.spawn(function()
	task.wait(60)
	while true do
		task.wait(math.random(90, 150))
		local prisonPlayers = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Team == PrisonTeam then table.insert(prisonPlayers, p) end
		end
		if #prisonPlayers > 0 then
			for _, p in ipairs(Players:GetPlayers()) do
				NotifyEvent:FireClient(p, "JAILBREAK! Prison players lose 10%!")
				JailbreakEvent:FireClient(p)
			end
			task.wait(3)
			for _, pr in ipairs(prisonPlayers) do
				local ls = pr:FindFirstChild("leaderstats")
				if ls then
					local b = ls:FindFirstChild("Brainrots")
					if b then
						local loss = math.floor(b.Value * 0.1)
						b.Value = b.Value - loss
						NotifyEvent:FireClient(pr, "Lost " .. loss .. " in jailbreak!")
					end
				end
			end
		end
	end
end)
