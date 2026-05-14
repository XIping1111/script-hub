--// Rayfield Loader (Stripped to requested features)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

--------------------------------------------------
-- CONFIGURATION (kept)
--------------------------------------------------
local Config = {}

Config.Weapons = {
    Light = {
        {Name = "M9",          Price = 300,     AmmoPrice = 100},
        {Name = "Uzi",         Price = 25000,   AmmoPrice = 2500},
        {Name = "Glock 18c",   Price = 1100000, AmmoPrice = 3500},
    },
    Medium = {
        {Name = "Model 870",    Price = 20000,   AmmoPrice = 2000},
        {Name = "UMP 45",       Price = 40000,   AmmoPrice = 3000},
        {Name = "Aug A1",       Price = 450000,  AmmoPrice = 5000},
        {Name = "Benelli M1014",Price = 550000,  AmmoPrice = 6000},
        {Name = "SPAS-12",      Price = 2000000, AmmoPrice = 8000},
        {Name = "Kriss Vector", Price = 3600000, AmmoPrice = 8000},
    },
    Heavy = {
        {Name = "AK-47",        Price = 800000,  AmmoPrice = 6000},
        {Name = "M4A1",         Price = 1600000, AmmoPrice = 8000},
        {Name = "AWM",          Price = 2500000, AmmoPrice = 8000},
    },
    Explosives = {
        {Name = "C4",           Price = 50000,   AmmoPrice = 1000},
        {Name = "M67",          Price = 80000,   AmmoPrice = 1000},
        {Name = "RPG-7",        Price = 1250000, AmmoPrice = 10000},
    }
}

Config.Valuables = {
    Diamond   = {Value = 50000, Color = Color3.fromRGB(0, 0, 255)},
    Amethyst  = {Value = 30000, Color = Color3.fromRGB(128, 0, 128)},
    Emerald   = {Value = 25000, Color = Color3.fromRGB(0, 255, 0)},
    Ruby      = {Value = 10000, Color = Color3.fromRGB(255, 0, 0)},
    Sapphire  = {Value = 2500,  Color = Color3.fromRGB(180, 0, 255)},
    Gold      = {Value = 400,   Color = Color3.fromRGB(255, 215, 0)},
    Silver    = {Value = 250,   Color = Color3.fromRGB(192, 192, 192)},
}

Config.Vehicles = {
    "Cruiser","Nomad","Blade","Ranger","Contender","Beam","CrownLine",
    "Stallion 450","G-Cruiser","Gemstone","Vanguard","Zoro","Pulse 477",
    "Razor","Zorvello","Spectre",
}

Config.ATMs = {
    ["Green ATM"]   = {Color = Color3.fromRGB(80, 80, 80)},
    ["Blue ATM"]    = {Color = Color3.fromRGB(80, 80, 80)},
    ["Purple ATM"]  = {Color = Color3.fromRGB(80, 0, 80)},
    ["Red ATM"]     = {Color = Color3.fromRGB(80, 0, 0)},
    ["Gold ATM"]    = {Color = Color3.fromRGB(200, 180, 0)},
    ["Diamond ATM"] = {Color = Color3.fromRGB(0, 0, 120)},
    ["Void ATM"]    = {Color = Color3.fromRGB(255, 255, 255)},
}

Config.Vaults = {
    ["Basic Vault"]    = {Color = Color3.fromRGB(200, 200, 200)},
    ["Silver Vault"]   = {Color = Color3.fromRGB(200, 200, 200)},
    ["Gold Vault"]     = {Color = Color3.fromRGB(255, 230, 100)},
    ["Sapphire Vault"] = {Color = Color3.fromRGB(120, 180, 255)},
    ["Ruby Vault"]     = {Color = Color3.fromRGB(255, 120, 120)},
    ["Emerald Vault"]  = {Color = Color3.fromRGB(120, 255, 120)},
    ["Amethyst Vault"] = {Color = Color3.fromRGB(200, 120, 255)},
    ["Diamond Vault"]  = {Color = Color3.fromRGB(150, 200, 255)},
}

--------------------------------------------------
-- SERVICES & VARIABLES (kept)
--------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESPEnabled = false
local ESPConnections = {}
local ESPObjects = {}
local VehicleESPObjects = {}
local ATMESPObjects = {}
local VaultESPObjects = {}

local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50

--------------------------------------------------
-- MAIN WINDOW (kept)
--------------------------------------------------
local Window = Rayfield:CreateWindow({
    Name = "Wanted Hub",
    LoadingTitle = "Xeno Executor",
    LoadingSubtitle = "Rayfield UI",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "WantedHubConfigs",
        FileName = "MainConfig"
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = false
    },
    KeySystem = false,
    KeySettings = {
        Title = "Wanted Hub",
        Subtitle = "Key System",
        Note = "",
        FileName = "WantedHubKey",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = "YourKeyHere"
    }
})

--------------------------------------------------
-- PANIC NUKE (kept)
--------------------------------------------------
local function DisconnectAll()
    for key, conn in pairs(ESPConnections) do
        if conn then
            pcall(function() conn:Disconnect() end)
            ESPConnections[key] = nil
        end
    end
end

local function safeDestroy(obj)
    if obj and obj.Destroy then
        pcall(function() obj:Destroy() end)
    end
end

local function DestroyTaggedObjects()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BillboardGui") then
            if obj.Name == "ValuableESP"
            or obj.Name == "ATMESP"
            or obj.Name == "VaultESP"
            or obj.Name == "VehicleESP"
            or obj.Name == "ESPBox"
            or obj.Name == "WeaponLabel"
            or obj.Name == "BountyLabel" then
                safeDestroy(obj)
            end
        elseif obj:IsA("Highlight") then
            safeDestroy(obj)
        elseif obj:IsA("Beam") and obj.Name == "BodyLineBeam" then
            safeDestroy(obj)
        elseif obj:IsA("Attachment") and (obj.Name == "BodyLineAttachment" or obj.Name == "BodyLineRoot") then
            safeDestroy(obj)
        elseif obj:IsA("Part") and obj.Name:match("^Tracer_") then
            safeDestroy(obj)
        end
    end
end

local function ResetPlayer()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = DEFAULT_WALKSPEED
        char.Humanoid.JumpPower = DEFAULT_JUMPPOWER
    end
end

local function PanicNuke()
    ESPEnabled = false
    DisconnectAll()
    DestroyTaggedObjects()

    -- clear stored references
    for k in pairs(ESPObjects) do ESPObjects[k] = nil end
    for k in pairs(VehicleESPObjects) do VehicleESPObjects[k] = nil end
    for k in pairs(ATMESPObjects) do ATMESPObjects[k] = nil end
    for k in pairs(VaultESPObjects) do VaultESPObjects[k] = nil end

    ResetPlayer()

    -- destroy Rayfield window if possible
    if Window and typeof(Window) == "table" and Window.Destroy then
        pcall(function() Window:Destroy() end)
    end

    -- remove panic GUI if present
    local sg = game:GetService("CoreGui"):FindFirstChild("WantedPanicGui")
    if sg then safeDestroy(sg) end
end

-- Sidebar panic button (always visible)
do
    local CoreGui = game:GetService("CoreGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "WantedPanicGui"
    gui.ResetOnSpawn = false
    gui.Parent = CoreGui

    local button = Instance.new("TextButton")
    button.Name = "PanicButton"
    button.Size = UDim2.new(0, 80, 0, 28)
    button.Position = UDim2.new(1, -90, 0, 10)
    button.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    button.BorderSizePixel = 0
    button.Text = "PANIC"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.SourceSansBold
    button.TextSize = 14
    button.Parent = gui

    button.MouseButton1Click:Connect(PanicNuke)
end

--------------------------------------------------
-- ESP FUNCTIONS (kept)
--------------------------------------------------
local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        if obj then pcall(function() obj:Destroy() end) end
    end
    ESPObjects = {}
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    if not player.Character then return end
    if ESPObjects[player.UserId] then return end

    local ok, highlight = pcall(function()
        local h = Instance.new("Highlight")
        h.FillTransparency = 0.5
        h.OutlineTransparency = 0
        h.FillColor = Color3.fromRGB(255, 0, 0)
        h.Parent = player.Character
        return h
    end)

    if ok and highlight then
        ESPObjects[player.UserId] = highlight
    end
end

local function UpdateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if not ESPObjects[player.UserId] then
                CreateESP(player)
            end
        end
    end
end

-- Valuables / ATM / Vault / Vehicle creation functions
local function CreateValuableESP(obj, valuableName)
    local config = Config.Valuables[valuableName]
    if not config then return end
    if obj:FindFirstChild("ValuableESP") then return end

    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "ValuableESP"
    billboardGui.Adornee = obj
    billboardGui.Size = UDim2.new(0, 80, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, 2, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = obj

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = config.Color
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 9
    textLabel.Text = valuableName .. "\n$" .. config.Value
    textLabel.Parent = billboardGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = config.Color
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = config.Color
    highlight.OutlineTransparency = 0
    highlight.Parent = obj
end

local function UpdateValuableESP()
    for valuableName in pairs(Config.Valuables) do
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name == valuableName and not obj:FindFirstChild("ValuableESP") then
                CreateValuableESP(obj, valuableName)
            end
        end
    end
end

local function CreateATMESP(obj, atmName)
    local config = Config.ATMs[atmName]
    if not config then return end
    if obj:FindFirstChild("ATMESP") then return end

    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "ATMESP"
    billboardGui.Adornee = obj
    billboardGui.Size = UDim2.new(0, 80, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, 3, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = obj

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "DistanceLabel"
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = config.Color
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 9
    textLabel.Text = atmName .. "\n[0m]"
    textLabel.Parent = billboardGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = config.Color
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = config.Color
    highlight.OutlineTransparency = 0
    highlight.Parent = obj

    ATMESPObjects[obj] = billboardGui
end

local function CreateVaultESP(obj, vaultName)
    local config = Config.Vaults[vaultName]
    if not config then return end
    if obj:FindFirstChild("VaultESP") then return end

    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "VaultESP"
    billboardGui.Adornee = obj
    billboardGui.Size = UDim2.new(0, 80, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, 4, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = obj

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "DistanceLabel"
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = config.Color
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 9
    textLabel.Text = vaultName .. "\n[0m]"
    textLabel.Parent = billboardGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = config.Color
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = config.Color
    highlight.OutlineTransparency = 0
    highlight.Parent = obj

    VaultESPObjects[obj] = billboardGui
end

local function CreateVehicleESP(model, vehicleName)
    if VehicleESPObjects[model] then return end
    local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not primary then return end

    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "VehicleESP"
    billboardGui.Adornee = primary
    billboardGui.Size = UDim2.new(0, 80, 0, 30)
    billboardGui.StudsOffset = Vector3.new(0, 3, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = primary

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "DistanceLabel"
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 9
    textLabel.Text = vehicleName .. "\n[0m]"
    textLabel.Parent = billboardGui

    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(0, 200, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(0, 200, 255)
    highlight.OutlineTransparency = 0
    highlight.Parent = model

    VehicleESPObjects[model] = billboardGui
end

local function UpdateDistances()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local function updateMap(map)
        for obj, gui in pairs(map) do
            if obj and gui and gui:FindFirstChild("DistanceLabel") then
                local pos = obj.Position or (obj.PrimaryPart and obj.PrimaryPart.Position)
                if pos then
                    local dist = (hrp.Position - pos).Magnitude
                    gui.DistanceLabel.Text = gui.DistanceLabel.Text:gsub("%[.-m%]", "[" .. math.floor(dist) .. "m]")
                end
            end
        end
    end

    updateMap(ATMESPObjects)
    updateMap(VaultESPObjects)

    for model, gui in pairs(VehicleESPObjects) do
        local pos = (model.PrimaryPart and model.PrimaryPart.Position) or (model:IsA("BasePart") and model.Position)
        if pos and gui and gui:FindFirstChild("DistanceLabel") then
            local dist = (hrp.Position - pos).Magnitude
            gui.DistanceLabel.Text = gui.DistanceLabel.Text:gsub("%[.-m%]", "[" .. math.floor(dist) .. "m]")
        end
    end
end

--------------------------------------------------
-- ESP / VISUALS TAB (kept)
--------------------------------------------------
local EspTab = Window:CreateTab("ESP / Visuals", 4483362458)
EspTab:CreateSection("ESP Master")

EspTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "ESP_Master",
    Callback = function(Value)
        ESPEnabled = Value
        if Value then
            UpdateESP()
            if not ESPConnections.PlayerAdded then
                ESPConnections.PlayerAdded = Players.PlayerAdded:Connect(function(player)
                    ESPConnections["CharAdded_" .. player.UserId] =
                        player.CharacterAdded:Connect(function()
                            task.wait(0.5)
                            if ESPEnabled then CreateESP(player) end
                        end)
                end)
            end
            if not ESPConnections.Heartbeat then
                ESPConnections.Heartbeat = RunService.Heartbeat:Connect(UpdateESP)
            end
        else
            ClearESP()
            if ESPConnections.PlayerAdded then pcall(function() ESPConnections.PlayerAdded:Disconnect() end) ESPConnections.PlayerAdded = nil end
            if ESPConnections.Heartbeat then pcall(function() ESPConnections.Heartbeat:Disconnect() end) ESPConnections.Heartbeat = nil end
        end
    end,
})

--------------------------------------------------
-- BOX ESP SECTION (kept)
--------------------------------------------------
EspTab:CreateSection("Box ESP")

EspTab:CreateToggle({
    Name = "Player Boxes",
    CurrentValue = false,
    Flag = "ESP_Boxes",
    Callback = function(Value)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = player.Character.HumanoidRootPart
                local box = hrp:FindFirstChild("ESPBox")
                if Value and not box then
                    local billboardGui = Instance.new("BillboardGui")
                    billboardGui.Name = "ESPBox"
                    billboardGui.Adornee = hrp
                    billboardGui.Size = UDim2.new(4, 0, 5, 0)
                    billboardGui.AlwaysOnTop = true
                    billboardGui.Parent = hrp

                    local frame = Instance.new("Frame")
                    frame.Size = UDim2.new(1, 0, 1, 0)
                    frame.BackgroundTransparency = 0.7
                    frame.BorderSizePixel = 2
                    frame.BorderColor3 = Color3.fromRGB(255, 0, 0)
                    frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                    frame.Parent = billboardGui
                elseif not Value and box then
                    pcall(function() box:Destroy() end)
                end
            end
        end
    end,
})

--------------------------------------------------
-- VALUABLES ESP SECTION (kept)
--------------------------------------------------
EspTab:CreateSection("Valuables ESP")

EspTab:CreateToggle({
    Name = "Show Valuables (Diamonds, Gold, etc.)",
    CurrentValue = false,
    Flag = "ESP_Valuables",
    Callback = function(Value)
        if Value then
            UpdateValuableESP()
            if ESPConnections.ValuableUpdate then pcall(function() ESPConnections.ValuableUpdate:Disconnect() end) ESPConnections.ValuableUpdate = nil end
            ESPConnections.ValuableUpdate = RunService.Heartbeat:Connect(UpdateValuableESP)
        else
            if ESPConnections.ValuableUpdate then pcall(function() ESPConnections.ValuableUpdate:Disconnect() end) ESPConnections.ValuableUpdate = nil end
            for _, obj in ipairs(workspace:GetDescendants()) do
                local gui = obj:FindFirstChild("ValuableESP")
                if gui then pcall(function() gui:Destroy() end) end
                local hl = obj:FindFirstChildOfClass("Highlight")
                if hl and Config.Valuables[obj.Name] then pcall(function() hl:Destroy() end) end
            end
        end
    end,
})

--------------------------------------------------
-- ATMS ESP SECTION (kept)
--------------------------------------------------
EspTab:CreateSection("ATM ESP")

EspTab:CreateToggle({
    Name = "Show ATMs (with distance)",
    CurrentValue = false,
    Flag = "ESP_ATMs",
    Callback = function(Value)
        if Value then
            for atmName in pairs(Config.ATMs) do
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj.Name == atmName then
                        local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if primary then CreateATMESP(primary, atmName) end
                    end
                end
            end
        else
            for obj, gui in pairs(ATMESPObjects) do
                if gui then pcall(function() gui:Destroy() end) end
            end
            ATMESPObjects = {}
        end
    end,
})

--------------------------------------------------
-- VAULTS ESP SECTION (kept)
--------------------------------------------------
EspTab:CreateSection("Vault ESP")

EspTab:CreateToggle({
    Name = "Show Vaults (with distance)",
    CurrentValue = false,
    Flag = "ESP_Vaults",
    Callback = function(Value)
        if Value then
            for vaultName in pairs(Config.Vaults) do
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj.Name == vaultName then
                        local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if primary then CreateVaultESP(primary, vaultName) end
                    end
                end
            end
        else
            for obj, gui in pairs(VaultESPObjects) do
                if gui then pcall(function() gui:Destroy() end) end
            end
            VaultESPObjects = {}
        end
    end,
})

--------------------------------------------------
-- VEHICLE ESP SECTION (kept)
--------------------------------------------------
EspTab:CreateSection("Vehicle ESP")

EspTab:CreateToggle({
    Name = "Show Vehicles (with distance)",
    CurrentValue = false,
    Flag = "ESP_Vehicles",
    Callback = function(Value)
        if Value then
            for _, model in ipairs(workspace:GetDescendants()) do
                if model:IsA("Model") then
                    for _, vName in ipairs(Config.Vehicles) do
                        if model.Name == vName then CreateVehicleESP(model, vName) end
                    end
                end
            end
        else
            for model, gui in pairs(VehicleESPObjects) do
                if gui then pcall(function() gui:Destroy() end) end
            end
            VehicleESPObjects = {}
        end
    end,
})

--------------------------------------------------
-- ENVIRONMENT VISUALS (kept)
--------------------------------------------------
EspTab:CreateSection("Environment Visuals")

local AreaLabel = EspTab:CreateLabel("Current Area: Unknown")
local InsideLabel = EspTab:CreateLabel("Inside / Outside: Unknown")

EspTab:CreateToggle({
    Name = "Area Overlay",
    CurrentValue = false,
    Flag = "ESP_AreaOverlay",
    Callback = function(Value)
        if Value then
            if ESPConnections.AreaUpdate then pcall(function() ESPConnections.AreaUpdate:Disconnect() end) ESPConnections.AreaUpdate = nil end
            ESPConnections.AreaUpdate = RunService.Heartbeat:Connect(function()
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local pos = char.HumanoidRootPart.Position
                    local region = workspace:FindFirstChild("Regions")
                    if region then
                        local found = false
                        for _, area in ipairs(region:GetChildren()) do
                            if area:IsA("Part") then
                                local distance = (pos - area.Position).Magnitude
                                if distance < math.max(area.Size.X, area.Size.Y, area.Size.Z) then
                                    AreaLabel:Set("Current Area: " .. area.Name)
                                    found = true
                                    break
                                end
                            end
                        end
                        if not found then AreaLabel:Set("Current Area: Unknown") end
                    else
                        AreaLabel:Set("Current Area: Unknown")
                    end

                    local ray = Ray.new(pos, Vector3.new(0, 1000, 0))
                    local hit = workspace:FindPartOnRay(ray, char)
                    InsideLabel:Set("Inside / Outside: " .. (hit and "Inside" or "Outside"))
                end
            end)
        else
            if ESPConnections.AreaUpdate then pcall(function() ESPConnections.AreaUpdate:Disconnect() end) ESPConnections.AreaUpdate = nil end
            AreaLabel:Set("Current Area: Unknown")
            InsideLabel:Set("Inside / Outside: Unknown")
        end
    end,
})

--------------------------------------------------
-- DISTANCE UPDATER (kept)
--------------------------------------------------
if ESPConnections.DistanceUpdate then pcall(function() ESPConnections.DistanceUpdate:Disconnect() end) ESPConnections.DistanceUpdate = nil end
ESPConnections.DistanceUpdate = RunService.Heartbeat:Connect(UpdateDistances)

--------------------------------------------------
-- WEAPONS TAB (kept)
--------------------------------------------------
local WeaponsTab = Window:CreateTab("Weapons", 4483362458)

local function handleWeaponButton(weapon)
    local storage = ReplicatedStorage:FindFirstChild("Weapons")
    if storage then
        local gun = storage:FindFirstChild(weapon.Name, true)
        if gun then
            local clone = gun:Clone()
            clone.Parent = LocalPlayer.Backpack
            Rayfield:Notify({
                Title = "Weapon Spawned",
                Content = "Equipped " .. weapon.Name,
                Duration = 3,
                Image = 4483362458
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = weapon.Name .. " not found in ReplicatedStorage",
                Duration = 3,
                Image = 4483362458
            })
        end
    else
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        if remotes and remotes:FindFirstChild("BuyWeapon") then
            remotes.BuyWeapon:FireServer(weapon.Name)
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "No Weapons folder or BuyWeapon remote found",
                Duration = 3,
                Image = 4483362458
            })
        end
    end
end

WeaponsTab:CreateSection("Light Weapons")
for _, weapon in ipairs(Config.Weapons.Light) do
    WeaponsTab:CreateButton({
        Name = weapon.Name .. " ($" .. weapon.Price .. ")",
        Callback = function() handleWeaponButton(weapon) end,
    })
end

WeaponsTab:CreateSection("Medium Weapons")
for _, weapon in ipairs(Config.Weapons.Medium) do
    WeaponsTab:CreateButton({
        Name = weapon.Name .. " ($" .. weapon.Price .. ")",
        Callback = function() handleWeaponButton(weapon) end,
    })
end

WeaponsTab:CreateSection("Heavy Weapons")
for _, weapon in ipairs(Config.Weapons.Heavy) do
    WeaponsTab:CreateButton({
        Name = weapon.Name .. " ($" .. weapon.Price .. ")",
        Callback = function() handleWeaponButton(weapon) end,
    })
end

WeaponsTab:CreateSection("Explosives")
for _, weapon in ipairs(Config.Weapons.Explosives) do
    WeaponsTab:CreateButton({
        Name = weapon.Name .. " ($" .. weapon.Price .. ")",
        Callback = function() handleWeaponButton(weapon) end,
    })
end

--------------------------------------------------
-- End of stripped loader
--------------------------------------------------
