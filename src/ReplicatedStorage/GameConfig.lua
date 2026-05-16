local Config = {}

Config.RARITY = {
    {name = "Common",    color = Color3.fromRGB(200,200,200), weight = 60, points = 10,  speed = 12},
    {name = "Uncommon",  color = Color3.fromRGB(50,205,50),   weight = 25, points = 25,  speed = 16},
    {name = "Rare",      color = Color3.fromRGB(30,144,255),  weight = 10, points = 50,  speed = 22},
    {name = "Epic",      color = Color3.fromRGB(148,0,211),   weight = 4,  points = 100, speed = 28},
    {name = "Legendary", color = Color3.fromRGB(255,215,0),   weight = 1,  points = 500, speed = 35},
}

Config.TYPES = {
    {name = "Normal",  emoji = "Brain", tools = {"Net", "Lasso", "FishingRod"}, effect = "None"},
    {name = "Water",   emoji = "Water", tools = {"FishingRod", "Net"},          effect = "Splash"},
    {name = "Flying",  emoji = "Wing",  tools = {"Lasso"},                      effect = "Feathers"},
    {name = "Shadow",  emoji = "Ghost", tools = {"Net"},                        effect = "Smoke"},
    {name = "Golden",  emoji = "Star",  tools = {"Net", "Lasso", "FishingRod"}, effect = "Sparkle"},
}

Config.TOOLS = {
    {name = "Starter Net",       range = 10, cooldown = 1.5, price = 0, tier = 1, category = "Net"},
    {name = "Basic Lasso",       range = 12, cooldown = 1.4, price = 50, tier = 1, category = "Lasso"},
    {name = "Rusty FishingRod",  range = 15, cooldown = 1.3, price = 150, tier = 1, category = "FishingRod"},
    {name = "Leather Glove",     range = 8,  cooldown = 1.0, price = 300, tier = 2, category = "Glove"},
    {name = "Sturdy Net",        range = 14, cooldown = 1.2, price = 600, tier = 2, category = "Net"},
    {name = "Cowboy Lasso",      range = 16, cooldown = 1.1, price = 1000, tier = 2, category = "Lasso"},
    {name = "Fiberglass Rod",    range = 18, cooldown = 1.0, price = 1500, tier = 2, category = "FishingRod"},
    {name = "Boxing Glove",      range = 10, cooldown = 0.8, price = 2500, tier = 3, category = "Glove"},
    {name = "Pro Net",           range = 16, cooldown = 0.9, price = 4000, tier = 3, category = "Net"},
    {name = "Ranger Lasso",      range = 20, cooldown = 0.9, price = 6000, tier = 3, category = "Lasso"},
    {name = "Carbon Rod",        range = 24, cooldown = 0.8, price = 9000, tier = 3, category = "FishingRod"},
    {name = "Iron Gauntlet",     range = 12, cooldown = 0.6, price = 12000, tier = 4, category = "Glove"},
    {name = "Titanium Net",      range = 20, cooldown = 0.7, price = 16000, tier = 4, category = "Net"},
    {name = "Neon Lasso",        range = 25, cooldown = 0.7, price = 22000, tier = 4, category = "Lasso"},
    {name = "Plasma Rod",        range = 30, cooldown = 0.6, price = 30000, tier = 4, category = "FishingRod"},
    {name = "Power Glove",       range = 15, cooldown = 0.4, price = 40000, tier = 5, category = "Glove"},
    {name = "Quantum Net",       range = 25, cooldown = 0.4, price = 55000, tier = 5, category = "Net"},
    {name = "Dragon Lasso",      range = 32, cooldown = 0.4, price = 75000, tier = 5, category = "Lasso"},
    {name = "Celestial Rod",     range = 40, cooldown = 0.3, price = 100000, tier = 5, category = "FishingRod"},
    {name = "Infinity Gauntlet", range = 50, cooldown = 0.1, price = 250000, tier = 6, category = "Glove"},
}

return Config
