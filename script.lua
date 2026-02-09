-- ===============================
-- NEXUS FLICK AIMBOT + ESP
-- ===============================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ===== RAYFIELD =====
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Nexus",
    LoadingTitle = "Nexus Hub",
    LoadingSubtitle = "Flick + ESP",
    KeySystem = false,
})

-- ===== PLAYER TAB =====
local PlayerTab = Window:CreateTab("Player", 4483362458)
PlayerTab:CreateSection("Flick Aimbot")

-- ===== AIM SETTINGS =====
local AimbotEnabled = false
local HoldToAim = true
local FOV = 250
local Smoothness = 0.15
local TargetPart = "Head"
local RightMouseDown = false

-- ===== ESP SETTINGS =====
local ESPEnabled = false
local ESPColor = Color3.fromRGB(255, 0, 0)
local ESPObjects = {}

-- ===== INPUT =====
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightMouseDown = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightMouseDown = false
    end
end)

-- ===== UI =====
PlayerTab:CreateToggle({
    Name = "Enable Flick Aimbot",
    Callback = function(v)
        AimbotEnabled = v
    end
})

PlayerTab:CreateToggle({
    Name = "Aim Only While Scoping",
    CurrentValue = true,
    Callback = function(v)
        HoldToAim = v
    end
})

PlayerTab:CreateSlider({
    Name = "FOV Radius",
    Range = {50, 400},
    Increment = 10,
    CurrentValue = 250,
    Callback = function(v)
        FOV = v
    end
})

PlayerTab:CreateSlider({
    Name = "Smoothness",
    Range = {0.05, 0.5},
    Increment = 0.05,
    CurrentValue = 0.15,
    Callback = function(v)
        Smoothness = v
    end
})

-- ===== ESP UI =====
PlayerTab:CreateSection("ESP / Wallhack")

PlayerTab:CreateToggle({
    Name = "Enable ESP (Red)",
    Callback = function(v)
        ESPEnabled = v
        for _,h in pairs(ESPObjects) do
            h.Enabled = v
        end
    end
})

-- ===== FUNCTIONS =====
local function isAlive(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function getClosestTarget()
    local closest = nil
    local shortest = FOV
    local center = Vector2.new(
        Camera.ViewportSize.X / 2,
        Camera.ViewportSize.Y / 2
    )

    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and isAlive(plr) then
            local char = plr.Character
            local part = char and char:FindFirstChild(TargetPart)
            if part then
                local pos, visible = Camera:WorldToViewportPoint(part.Position)
                if visible then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortest then
                        shortest = dist
                        closest = part
                    end
                end
            end
        end
    end

    return closest
end

-- ===== ESP HANDLER =====
local function addESP(plr)
    if plr == LocalPlayer then return end

    local function onChar(char)
        if ESPObjects[plr] then
            ESPObjects[plr]:Destroy()
        end

        local h = Instance.new("Highlight")
        h.FillColor = ESPColor
        h.OutlineColor = ESPColor
        h.FillTransparency = 0.6
        h.OutlineTransparency = 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = char
        h.Enabled = ESPEnabled
        h.Parent = char

        ESPObjects[plr] = h
    end

    if plr.Character then
        onChar(plr.Character)
    end

    plr.CharacterAdded:Connect(onChar)
end

for _,plr in ipairs(Players:GetPlayers()) do
    addESP(plr)
end

Players.PlayerAdded:Connect(addESP)

-- ===== AIM LOOP =====
RunService.RenderStepped:Connect(function()
    if not AimbotEnabled then return end
    if HoldToAim and not RightMouseDown then return end

    local target = getClosestTarget()
    if not target then return end

    local camPos = Camera.CFrame.Position
    local newLook = (target.Position - camPos).Unit
    local smoothLook = Camera.CFrame.LookVector:Lerp(newLook, Smoothness)

    Camera.CFrame = CFrame.new(camPos, camPos + smoothLook)
end)

-- ===== NOTIFY =====
Rayfield:Notify({
    Title = "Nexus Loaded",
    Content = "Flick Aimbot + Red ESP Ready",
    Duration = 5
})
