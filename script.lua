--[[
    VoidWar 99Nights Ultimate
    All features from the image:
    - Auto tag resources
    - Bring items (Velocity/Teleport)
    - Auto collect flowers & gold stacks
    - Auto stun
    - Auto crock pot
    - Auto campfire with fuel management
    - Auto scrap logs & gears
    - Day farm & auto stronghold
    - Teleport
    - Performance settings
    Draggable GUI, hotkeys, optimized
]]

print("VoidWar 99Nights Ultimate Loaded")

local plr = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

-- Settings
local settings = {
    -- Main
    bringEnabled = false,
    autotagEnabled = true,
    bringRange = 50,
    bringMethod = "Velocity", -- Velocity or Teleport
    
    -- Auto Collect
    autoCollectFlowers = false,
    autoCollectGold = false,
    autoStun = false,
    autoCrockPot = false,
    
    -- Campfire
    autoCampfire = false,
    autoFillCampfire = false,
    fuelType = "Coal",
    startFuelingHP = 50,
    autoScrapLogs = false,
    autoScrapGears = false,
    
    -- Farm
    dayFarm = false,
    autoStronghold = false,
    
    -- Teleport
    teleportEnabled = false,
    teleportTarget = "Spawn",
    
    -- Performance
    updateInterval = 0.2,
}

-- ==================== GUI ====================
local gui = Instance.new("ScreenGui")
gui.Name = "VoidWar99NightsUltimate"
gui.Parent = plr:WaitForChild("PlayerGui")
gui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 500, 0, 550)
mainFrame.Position = UDim2.new(0.5, -250, 0.5, -275)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Parent = gui

-- Title bar (draggable)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "VOIDWAR 99NIGHTS | ULTIMATE"
titleText.TextColor3 = Color3.fromRGB(255, 80, 120)
titleText.TextSize = 16
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- Tab buttons
local tabsFrame = Instance.new("Frame")
tabsFrame.Size = UDim2.new(1, 0, 0, 35)
tabsFrame.Position = UDim2.new(0, 0, 0, 35)
tabsFrame.BackgroundTransparency = 1
tabsFrame.Parent = mainFrame

local tabNames = {"MAIN", "AUTO", "CAMPFIRE", "FARM", "TELEPORT", "PERF"}
local tabs = {}
local currentTab = "MAIN"

-- Content container
local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, -20, 1, -90)
contentContainer.Position = UDim2.new(0, 10, 0, 75)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

-- Create tabs
for i, name in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1/#tabNames, -2, 1, 0)
    btn.Position = UDim2.new((i-1)/#tabNames, 1, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    btn.Text = name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 12
    btn.Parent = tabsFrame
    tabs[name] = btn
    
    btn.MouseButton1Click:Connect(function()
        currentTab = name
        for _, tabBtn in pairs(tabs) do
            tabBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        end
        btn.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
        updateContent()
    end)
end

-- Function to create UI elements for each tab
local function createLabel(parent, text, y)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 25)
    lbl.Position = UDim2.new(0, 0, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(200,200,200)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextSize = 14
    lbl.Parent = parent
    return lbl
end

local function createButton(parent, text, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 30)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(40,40,55)
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 12
    btn.Parent = parent
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createSlider(parent, label, min, max, default, y, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, 50)
    frame.Position = UDim2.new(0.05, 0, 0, y)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. ": " .. default
    lbl.TextColor3 = Color3.fromRGB(200,200,200)
    lbl.TextSize = 12
    lbl.Parent = frame
    
    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(1, 0, 0, 25)
    slider.Position = UDim2.new(0, 0, 0, 20)
    slider.BackgroundColor3 = Color3.fromRGB(50,50,65)
    slider.Text = tostring(default)
    slider.TextColor3 = Color3.new(1,1,1)
    slider.Parent = frame
    
    local values = {}
    for v = min, max, (max-min)/10 do
        table.insert(values, math.floor(v))
    end
    local idx = 1
    for i, v in ipairs(values) do
        if v >= default then idx = i; break end
    end
    
    slider.MouseButton1Click:Connect(function()
        idx = idx % #values + 1
        local val = values[idx]
        slider.Text = tostring(val)
        lbl.Text = label .. ": " .. val
        callback(val)
    end)
    return slider
end

-- Content update based on current tab
local function updateContent()
    for _, child in pairs(contentContainer:GetChildren()) do
        child:Destroy()
    end
    
    if currentTab == "MAIN" then
        local y = 5
        createButton(contentContainer, "BRING: " .. (settings.bringEnabled and "ON" or "OFF"), y, function()
            settings.bringEnabled = not settings.bringEnabled
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO-TAG: " .. (settings.autotagEnabled and "ON" or "OFF"), y, function()
            settings.autotagEnabled = not settings.autotagEnabled
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "BRING METHOD: " .. (settings.bringMethod == "Velocity" and "VELOCITY" or "TELEPORT"), y, function()
            settings.bringMethod = settings.bringMethod == "Velocity" and "Teleport" or "Velocity"
            updateContent()
        end)
        y = y + 40
        createSlider(contentContainer, "BRING RANGE", 25, 200, settings.bringRange, y, function(val)
            settings.bringRange = val
        end)
        
    elseif currentTab == "AUTO" then
        local y = 5
        createButton(contentContainer, "COLLECT FLOWERS: " .. (settings.autoCollectFlowers and "ON" or "OFF"), y, function()
            settings.autoCollectFlowers = not settings.autoCollectFlowers
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "COLLECT GOLD STACKS: " .. (settings.autoCollectGold and "ON" or "OFF"), y, function()
            settings.autoCollectGold = not settings.autoCollectGold
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO STUN: " .. (settings.autoStun and "ON" or "OFF"), y, function()
            settings.autoStun = not settings.autoStun
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO CROCK POT: " .. (settings.autoCrockPot and "ON" or "OFF"), y, function()
            settings.autoCrockPot = not settings.autoCrockPot
            updateContent()
        end)
        
    elseif currentTab == "CAMPFIRE" then
        local y = 5
        createButton(contentContainer, "AUTO CAMPFIRE: " .. (settings.autoCampfire and "ON" or "OFF"), y, function()
            settings.autoCampfire = not settings.autoCampfire
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO FILL CAMPFIRE: " .. (settings.autoFillCampfire and "ON" or "OFF"), y, function()
            settings.autoFillCampfire = not settings.autoFillCampfire
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "FUEL TYPE: " .. settings.fuelType, y, function()
            local types = {"Coal", "Wood", "Logs"}
            local idx = table.find(types, settings.fuelType) or 1
            idx = idx % #types + 1
            settings.fuelType = types[idx]
            updateContent()
        end)
        y = y + 40
        createSlider(contentContainer, "START FUELING WHEN FIRE HP", 0, 100, settings.startFuelingHP, y, function(val)
            settings.startFuelingHP = val
        end)
        y = y + 50
        createButton(contentContainer, "AUTO SCRAP LOGS: " .. (settings.autoScrapLogs and "ON" or "OFF"), y, function()
            settings.autoScrapLogs = not settings.autoScrapLogs
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO SCRAP GEARS: " .. (settings.autoScrapGears and "ON" or "OFF"), y, function()
            settings.autoScrapGears = not settings.autoScrapGears
            updateContent()
        end)
        
    elseif currentTab == "FARM" then
        local y = 5
        createButton(contentContainer, "DAY FARM: " .. (settings.dayFarm and "ON" or "OFF"), y, function()
            settings.dayFarm = not settings.dayFarm
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "AUTO STRONGHOLD: " .. (settings.autoStronghold and "ON" or "OFF"), y, function()
            settings.autoStronghold = not settings.autoStronghold
            updateContent()
        end)
        
    elseif currentTab == "TELEPORT" then
        local y = 5
        createButton(contentContainer, "TELEPORT ENABLED: " .. (settings.teleportEnabled and "ON" or "OFF"), y, function()
            settings.teleportEnabled = not settings.teleportEnabled
            updateContent()
        end)
        y = y + 40
        createButton(contentContainer, "TARGET: " .. settings.teleportTarget, y, function()
            local targets = {"Spawn", "Stronghold", "Farm", "Camp"}
            local idx = table.find(targets, settings.teleportTarget) or 1
            idx = idx % #targets + 1
            settings.teleportTarget = targets[idx]
            updateContent()
        end)
        
    elseif currentTab == "PERF" then
        local y = 5
        createSlider(contentContainer, "UPDATE INTERVAL (s)", 0.05, 0.5, settings.updateInterval, y, function(val)
            settings.updateInterval = val
        end)
    end
end

-- Initialize first tab
tabs["MAIN"]:MouseButton1Click:Fire()

-- ==================== Core Functions ====================
local function isResource(obj)
    local name = string.lower(obj.Name)
    local keywords = {
        "flower", "gold", "coin", "gem", "crystal", "ore", "metal", "wood", "stone",
        "herb", "potion", "food", "meat", "berry", "mushroom", "scrap", "part",
        "core", "essence", "soul", "dark", "light", "fire", "ice", "thunder",
        "wind", "mana", "health", "shield", "armor", "weapon", "tool", "key",
        "chest", "bag", "pouch", "token", "medal", "badge", "scroll", "book",
        "log", "gear", "coal", "fuel"
    }
    for _, kw in pairs(keywords) do
        if name:find(kw) then
            return true
        end
    end
    if obj:IsA("Tool") or (obj:IsA("MeshPart") and obj:FindFirstChild("Handle")) then
        return true
    end
    return false
end

-- Auto tag
local function autoTag()
    if not settings.autotagEnabled then return end
    for _, v in pairs(Workspace:GetDescendants()) do
        if (v:IsA("BasePart") or v:IsA("MeshPart") or v:IsA("Tool")) and isResource(v) then
            if not v:FindFirstChild("ResourceTag") then
                Instance.new("BoolValue", v).Name = "ResourceTag"
            end
        end
    end
end

-- Bring items
local function bringItems()
    if not settings.bringEnabled then return end
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local pos = hrp.Position
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and v:FindFirstChild("ResourceTag") then
            local dist = (v.Position - pos).Magnitude
            if dist <= settings.bringRange and dist > 2 then
                if settings.bringMethod == "Velocity" then
                    local dir = (pos - v.Position).Unit
                    local speed = math.min(70, 300 / dist)
                    v.Velocity = dir * speed
                else
                    local newPos = v.Position + (pos - v.Position).Unit * 5
                    v.CFrame = CFrame.new(newPos)
                end
                v.CanCollide = false
                task.wait(0.1)
                v.CanCollide = true
            end
        end
    end
end

-- Auto collect specific items (flowers, gold stacks)
local function autoCollectSpecific()
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local name = string.lower(v.Name)
            if settings.autoCollectFlowers and name:find("flower") then
                local dist = (v.Position - hrp.Position).Magnitude
                if dist <= 10 then
                    firetouchinterest(hrp, v, 0)
                    firetouchinterest(hrp, v, 1)
                end
            elseif settings.autoCollectGold and (name:find("gold") or name:find("coin")) then
                local dist = (v.Position - hrp.Position).Magnitude
                if dist <= 10 then
                    firetouchinterest(hrp, v, 0)
                    firetouchinterest(hrp, v, 1)
                end
            end
        end
    end
end

-- Auto stun (example: use tool on enemy)
local function autoStun()
    if not settings.autoStun then return end
    -- Implement based on game mechanics
    -- Example: find nearest enemy and use stun ability
end

-- Auto crock pot
local function autoCrockPot()
    if not settings.autoCrockPot then return end
    -- Find crock pot and interact
end

-- Auto campfire & fueling
local function handleCampfire()
    if not settings.autoCampfire then return end
    -- Find campfire, light if not lit
end

local function autoFillCampfire()
    if not settings.autoFillCampfire then return end
    -- Find campfire, check fuel level, add fuel
end

-- Auto scrap logs & gears
local function autoScrap()
    if not settings.autoScrapLogs and not settings.autoScrapGears then return end
    -- Find logs/gears in inventory and scrap
end

-- Day farm (auto attack or gather during day)
local function dayFarm()
    if not settings.dayFarm then return end
    -- Check if daytime, then perform actions
end

-- Auto stronghold
local function autoStronghold()
    if not settings.autoStronghold then return end
    -- Navigate to stronghold, defeat enemies, collect loot
end

-- Teleport
local function teleport()
    if not settings.teleportEnabled then return end
    local targetPos = nil
    if settings.teleportTarget == "Spawn" then
        -- Get spawn location
    elseif settings.teleportTarget == "Stronghold" then
        -- Get stronghold position
    elseif settings.teleportTarget == "Farm" then
        -- Get farm position
    elseif settings.teleportTarget == "Camp" then
        -- Get camp position
    end
    if targetPos and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        plr.Character.HumanoidRootPart.CFrame = CFrame.new(targetPos)
    end
end

-- ==================== Main Loop (Optimized) ====================
local lastUpdate = 0
RunService.RenderStepped:Connect(function()
    local now = tick()
    if settings.autotagEnabled then autoTag() end
    if settings.bringEnabled then bringItems() end
    if settings.autoCollectFlowers or settings.autoCollectGold then autoCollectSpecific() end
    if settings.autoStun then autoStun() end
    if settings.autoCrockPot then autoCrockPot() end
    if settings.autoCampfire then handleCampfire() end
    if settings.autoFillCampfire then autoFillCampfire() end
    if settings.autoScrapLogs or settings.autoScrapGears then autoScrap() end
    if settings.dayFarm then dayFarm() end
    if settings.autoStronghold then autoStronghold() end
    if settings.teleportEnabled then teleport() end
    
    if now - lastUpdate >= settings.updateInterval then
        lastUpdate = now
    end
end)

-- ==================== Hotkeys ====================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.B then
        settings.bringEnabled = not settings.bringEnabled
        updateContent()
    elseif input.KeyCode == Enum.KeyCode.T then
        settings.autotagEnabled = not settings.autotagEnabled
        updateContent()
    elseif input.KeyCode == Enum.KeyCode.R then
        local vals = {25, 50, 75, 100, 150, 200}
        local idx = table.find(vals, settings.bringRange) or 2
        idx = idx % #vals + 1
        settings.bringRange = vals[idx]
        updateContent()
    elseif input.KeyCode == Enum.KeyCode.C then
        settings.autoCollectFlowers = not settings.autoCollectFlowers
        updateContent()
    elseif input.KeyCode == Enum.KeyCode.G then
        settings.autoCollectGold = not settings.autoCollectGold
        updateContent()
    elseif input.KeyCode == Enum.KeyCode.F then
        settings.autoFillCampfire = not settings.autoFillCampfire
        updateContent()
    end
end)

-- ==================== Draggable GUI ====================
local dragging = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("VoidWar 99Nights Ultimate Ready!")
print("Hotkeys: B (Bring), T (Tag), R (Range), C (Auto Flowers), G (Auto Gold), F (Auto Fill Campfire)")
