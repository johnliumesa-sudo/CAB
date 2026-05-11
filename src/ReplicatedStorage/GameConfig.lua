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
    {name = "Net",        range = 15, cooldown = 1},
    {name = "Lasso",      range = 30, cooldown = 2},
    {name = "FishingRod", range = 25, cooldown = 1.5},
    {name = "Glove",      range = 10, cooldown = 0.8},
}

return Config
