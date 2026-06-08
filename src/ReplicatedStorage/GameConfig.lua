-- GameConfig.lua
local GameConfig = {}

GameConfig.RARITIES = {
	{ name = "Common", points = 10, speed = 15, color = Color3.fromRGB(200, 200, 200), spawnChance = 60 },
	{ name = "Uncommon", points = 25, speed = 20, color = Color3.fromRGB(100, 255, 100), spawnChance = 25 },
	{ name = "Rare", points = 75, speed = 25, color = Color3.fromRGB(100, 100, 255), spawnChance = 10 },
	{ name = "Epic", points = 200, speed = 30, color = Color3.fromRGB(255, 100, 255), spawnChance = 4 },
	{ name = "Legendary", points = 1000, speed = 40, color = Color3.fromRGB(255, 200, 0), spawnChance = 1 }
}

-- Full list of 40 tools with tiered progression
GameConfig.TOOLS = {
	{ tier = 1, name = "Cardboard Box", cost = 0, power = 1.0, category = "Net", meshId = "rbxassetid://125345718" },
	{ tier = 2, name = "Plastic Net", cost = 100, power = 1.2, category = "Net", meshId = "rbxassetid://116643241" },
	{ tier = 3, name = "Iron Bucket", cost = 300, power = 1.5, category = "Net", meshId = "rbxassetid://135102521" },
	{ tier = 4, name = "Skibidi Vacuum", cost = 750, power = 2.0, category = "Vacuum", meshId = "rbxassetid://6664141182" },
	{ tier = 5, name = "Slap Glove", cost = 1500, power = 2.5, category = "Glove", meshId = "rbxassetid://4801067184" },
	{ tier = 6, name = "Emerald Dagger", cost = 3000, power = 3.0, category = "Trap", meshId = "rbxassetid://02877bb6" },
	{ tier = 7, name = "Diamond Cage", cost = 6000, power = 4.0, category = "Net", meshId = "rbxassetid://125345718" },
	{ tier = 8, name = "Hyper Laser", cost = 12000, power = 5.0, category = "Gauntlet", meshId = "rbxassetid://130113370" },
	{ tier = 9, name = "Dark Matter Bow", cost = 25000, power = 7.0, category = "Trap", meshId = "rbxassetid://7f18f321" },
	{ tier = 10, name = "Golden Glove", cost = 50000, power = 10.0, category = "Glove", meshId = "rbxassetid://4801067184" },
	{ tier = 11, name = "Infinity Gauntlet", cost = 100000, power = 15.0, category = "Gauntlet", meshId = "rbxassetid://4801067184" },
	{ tier = 12, name = "Plasma Harpoon", cost = 200000, power = 20.0, category = "Vacuum", meshId = "rbxassetid://4801067184" },
	{ tier = 13, name = "Quantum Net", cost = 400000, power = 30.0, category = "Net", meshId = "rbxassetid://116643241" },
	{ tier = 14, name = "Nebula Vacuum", cost = 800000, power = 45.0, category = "Vacuum", meshId = "rbxassetid://6664141182" },
	{ tier = 15, name = "Magnet Glove", cost = 1500000, power = 60.0, category = "Glove", meshId = "rbxassetid://4801067184" },
	{ tier = 16, name = "Chronos Trap", cost = 3000000, power = 80.0, category = "Trap", meshId = "rbxassetid://125345718" },
	{ tier = 17, name = "Void Ripper", cost = 6000000, power = 110.0, category = "Gauntlet", meshId = "rbxassetid://02877bb6" },
	{ tier = 18, name = "Cosmic Gauntlet", cost = 12000000, power = 150.0, category = "Gauntlet", meshId = "rbxassetid://4801067184" },
	{ tier = 19, name = "Singularity Beam", cost = 25000000, power = 200.0, category = "Gauntlet", meshId = "rbxassetid://130113370" },
	{ tier = 20, name = "Omega Transmuter", cost = 50000000, power = 300.0, category = "Gauntlet", meshId = "rbxassetid://730237790" }
}

-- Populate remaining tiers programmatically for the config up to 40
local categories = {"Net", "Vacuum", "Trap", "Gauntlet", "Glove"}
for i = 21, 40 do
	local cat = categories[(i % #categories) + 1]
	table.insert(GameConfig.TOOLS, {
		tier = i,
		name = "Ascended Tool Tier " .. i,
		cost = math.floor(50000000 * math.pow(1.6, i-20)),
		power = 300 + (i-20) * 100,
		category = cat,
		meshId = "rbxassetid://4801067184"
	})
end

GameConfig.FOOD = {
	{ name = "Skibidi Juice", price = 500, multiplier = 2, desc = "2x Multiplier on points generated!", color = Color3.fromRGB(255, 100, 100) },
	{ name = "Fanum Cookie", price = 2000, multiplier = 5, desc = "5x Multiplier on points generated!", color = Color3.fromRGB(150, 100, 50) },
	{ name = "Sigma Soda", price = 8000, multiplier = 8, desc = "8x Multiplier on points generated!", color = Color3.fromRGB(50, 200, 100) },
	{ name = "Mewing Mint", price = 25000, multiplier = 12, desc = "12x Multiplier on points generated!", color = Color3.fromRGB(100, 255, 255) },
	{ name = "Rizz Energy", price = 100000, multiplier = 20, desc = "20x Multiplier on points generated!", color = Color3.fromRGB(255, 215, 0) },
	{ name = "Alpha Burger", price = 500000, multiplier = 50, desc = "50x Multiplier on points generated!", color = Color3.fromRGB(255, 100, 255) }
}

return GameConfig
