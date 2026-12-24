-- ============================================================
-- PARTNER HUB | Rayfield Mobile Edition (Delta Android Verified)
-- Loadstring:
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/fredirickbargamento2010/My-script-hub/main/main.lua"))()
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local PhysicsService = game:GetService("PhysicsService")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- 1. AUTOMATIC ANTI-LAG (No UI, runs on execute)
-- ============================================================
task.spawn(function()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.Brightness = 2
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = false
            end
        end
    end)
end)

-- ============================================================
-- 2. RAYFIELD LOADER
-- ============================================================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Partner Hub",
    LoadingTitle = "Partner Hub",
    LoadingSubtitle = "Mobile Edition",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "PartnerHub",
        FileName = "Config"
    },
    KeySystem = false
})

-- ============================================================
-- STATE TABLE
-- ============================================================
local State = {
    Speed = 16,
    JumpPower = 50,
    InfJump = false,
    AntiAFK = false,
    Fullbright = false,
    AirWalk = false,
    AirWalkY = nil,
    Noclip = false,
    Fly = false,
    FlySpeed = 50,
    Gravity = 196,
    FOV = 70,
    ESP = false,
    HideSeekMode = false,
    TPFollow = false,
    TPTarget = nil,
    TPTargetIndex = 1,
    Aimbot = false,
    AimRange = 500,
    Hitbox = false,
    HitboxSize = 10,
    HitboxPlayersOnly = true,
    GodMode = false,
    AntiTouch = false
}

-- ============================================================
-- HELPERS
-- ============================================================
local function getChar()
    return LocalPlayer.Character
end

local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getCamera()
    return Workspace.CurrentCamera
end

local function addSection(tab, title)
    if tab.CreateSection then
        tab:CreateSection(title)
    elseif tab.CreateDivider then
        tab:CreateDivider()
    end
end

-- ============================================================
-- FLY OBJECTS (BodyVelocity + BodyGyro)
-- ============================================================
local flyBV = nil
local flyBG = nil

local function stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
end

local function startFly()
    local root = getRoot()
    if not root then return end
    stopFly()
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 1000
    flyBG.D = 50
    flyBG.Parent = root
end

-- ============================================================
-- CHARACTER RESPAWN RESET
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function()
    State.AirWalkY = nil
    stopFly()
    if State.Fly then
        task.wait(0.2)
        startFly()
    end
end)

-- ============================================================
-- MAIN HEARTBEAT LOOP (Movement, GodMode, AirWalk, Noclip, Fly, TP)
-- ============================================================
RunService.Heartbeat:Connect(function(dt)
    local char = getChar()
    local hum = getHum()
    local root = getRoot()

    -- Speed & Jump
    if hum then
        hum.WalkSpeed = State.Speed
        hum.UseJumpPower = true
        hum.JumpPower = State.JumpPower

        -- God Mode real client-side
        if State.GodMode then
            if hum.MaxHealth < 1e12 then hum.MaxHealth = 1e12 end
            if hum.Health < 1e12 then hum.Health = 1e12 end
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            end)
        else
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            end)
        end
    end

    if root and char then
        -- Air Walk Lock
        if State.AirWalk then
            if not State.AirWalkY then
                State.AirWalkY = root.Position.Y
            end
            root.CFrame = CFrame.new(root.Position.X, State.AirWalkY, root.Position.Z)
                * CFrame.Angles(0, math.rad(root.Orientation.Y), 0)
            if hum then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                end)
            end
        else
            State.AirWalkY = nil
            if hum then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                end)
            end
        end

        -- Noclip (restore CanCollide when off)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if State.Noclip then
                    part.CanCollide = false
                else
                    part.CanCollide = true
                end
            end
        end

        -- Fly velocity update
        if State.Fly and flyBV and flyBG then
            local moveDir = hum and hum.MoveDirection or Vector3.zero
            local up = UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0
            local down = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and -1 or 0
            local vel = moveDir * State.FlySpeed + Vector3.new(0, (up + down) * State.FlySpeed, 0)
            flyBV.Velocity = vel
            flyBG.CFrame = getCamera().CFrame
        elseif not State.Fly and flyBV then
            stopFly()
        end

        -- TP Behind Selected Player
        if State.TPFollow and State.TPTarget and State.TPTarget.Character then
            local tRoot = State.TPTarget.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then
                root.Velocity = Vector3.zero
                root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2.5)
            end
        end
    end

    -- Gravity & FOV
    Workspace.Gravity = State.Gravity
    local cam = getCamera()
    if cam then cam.FieldOfView = State.FOV end
end)

-- ============================================================
-- INFINITE JUMP
-- ============================================================
UserInputService.JumpRequest:Connect(function()
    if State.InfJump then
        local hum = getHum()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ============================================================
-- ANTI-AFK
-- ============================================================
task.spawn(function()
    while task.wait(60) do
        if State.AntiAFK then
            pcall(function()
                game:GetService("VirtualUser"):CaptureController()
            end)
        end
    end
end)

-- ============================================================
-- FULLBRIGHT
-- ============================================================
RunService.Heartbeat:Connect(function()
    if State.Fullbright then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    end
end)

-- ============================================================
-- ESP PLAYER (Red Border + Name + Hide & Seek)
-- ============================================================
local ESPObjects = {}

local function clearAllESP()
    for plr, objs in pairs(ESPObjects) do
        for _, obj in pairs(objs) do
            if obj and obj.Parent then obj:Destroy() end
        end
    end
    ESPObjects = {}
end

local function getESPColor(plr)
    if State.HideSeekMode then
        local role = plr:GetAttribute("Role") or plr:GetAttribute("Team") or ""
        local teamName = plr.Team and plr.Team.Name or ""
        local combined = string.lower(tostring(role) .. " " .. tostring(teamName) .. " " .. string.lower(plr.Name))
        if string.find(combined, "hider") or string.find(combined, "hide") then
            return Color3.fromRGB(0, 120, 255) -- Blue for Hider
        end
        return Color3.fromRGB(255, 0, 0) -- Red for Seeker/Default
    end
    return Color3.fromRGB(255, 0, 0)
end

RunService.Heartbeat:Connect(function()
    if not State.ESP then
        if next(ESPObjects) ~= nil then clearAllESP() end
        return
    end

    -- Clean up disconnected players
    for plr, objs in pairs(ESPObjects) do
        if not plr.Parent or not plr.Character then
            for _, obj in pairs(objs) do
                if obj and obj.Parent then obj:Destroy() end
            end
            ESPObjects[plr] = nil
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local head = char:FindFirstChild("Head")
            local color = getESPColor(plr)

            if not ESPObjects[plr] then
                local hl = Instance.new("Highlight")
                hl.Name = "PartnerESP"
                hl.FillTransparency = 1
                hl.OutlineSize = 3
                hl.OutlineColor = color
                hl.Parent = char

                local bg = Instance.new("BillboardGui")
                bg.Name = "PartnerESPName"
                bg.Size = UDim2.new(0, 120, 0, 28)
                bg.StudsOffset = Vector3.new(0, 2.5, 0)
                bg.AlwaysOnTop = true
                bg.Parent = head or char

                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundTransparency = 1
                label.Text = plr.Name
                label.TextColor3 = color
                label.TextStrokeTransparency = 0
                label.TextScaled = true
                label.Font = Enum.Font.GothamBold
                label.Parent = bg

                ESPObjects[plr] = {hl, bg, label}
            else
                local hl = ESPObjects[plr][1]
                local label = ESPObjects[plr][3]
                if hl and hl.Parent then hl.OutlineColor = color end
                if label and label.Parent then
                    label.Text = plr.Name
                    label.TextColor3 = color
                end
            end
        end
    end
end)

-- ============================================================
-- AIMBOT (Head Lock + Visibility + Enemy Only + Sticky Lock)
-- ============================================================
local lockedTarget = nil

local function isTeammate(plr)
    if plr == LocalPlayer then return true end
    if LocalPlayer.Team ~= nil and plr.Team == LocalPlayer.Team then
        return true
    end
    return false
end

local function isHeadVisible(targetChar)
    local cam = getCamera()
    if not cam then return false end
    local head = targetChar:FindFirstChild("Head")
    if not head then return false end
    local origin = cam.CFrame.Position
    local dir = head.Position - origin
    local ray = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances = {LocalPlayer.Character, cam}
    local result = Workspace:Raycast(origin, dir, ray)
    if result then
        return result.Instance:IsDescendantOf(targetChar)
    end
    return true
end

local function getClosestVisibleEnemy()
    local cam = getCamera()
    if not cam then return nil end
    local closest, bestDist = nil, State.AimRange
    for _, plr in ipairs(Players:GetPlayers()) do
        if not isTeammate(plr) and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            local head = plr.Character:FindFirstChild("Head")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if root and head and hum and hum.Health > 0 then
                local d = (root.Position - cam.CFrame.Position).Magnitude
                if d <= bestDist and isHeadVisible(plr.Character) then
                    closest = plr
                    bestDist = d
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    local cam = getCamera()
    if not cam then return end

    if not State.Aimbot then
        lockedTarget = nil
        return
    end

    -- Validate locked target
    if lockedTarget then
        local char = lockedTarget.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum or hum.Health <= 0 or isTeammate(lockedTarget) then
            lockedTarget = nil
        end
    end

    -- Acquire new target only if none locked
    if not lockedTarget then
        lockedTarget = getClosestVisibleEnemy()
    end

    -- Aim only if locked target is visible
    if lockedTarget and lockedTarget.Character then
        local head = lockedTarget.Character:FindFirstChild("Head")
        if head and isHeadVisible(lockedTarget.Character) then
            cam.CFrame = CFrame.new(cam.CFrame.Position, head.Position)
        end
    end
end)

-- ============================================================
-- HITBOX EXPANDER (Saves original size)
-- ============================================================
local originalSizes = {}

RunService.Heartbeat:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                if not originalSizes[root] then
                    originalSizes[root] = root.Size
                end
                if State.Hitbox and (not State.HitboxPlayersOnly or plr.Character:FindFirstChildOfClass("Humanoid")) then
                    root.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                    root.Transparency = 0.5
                    root.CanCollide = false
                else
                    root.Size = originalSizes[root]
                    root.Transparency = 1
                end
            end
        end
    end
end)

-- ============================================================
-- ANTI-TOUCH (Players Only, No Noclip)
-- ============================================================
pcall(function()
    PhysicsService:RegisterCollisionGroup("PartnerLocal")
    PhysicsService:RegisterCollisionGroup("PartnerOthers")
    PhysicsService:CollisionGroupSetCollidable("PartnerLocal", "PartnerOthers", false)
end)

local function applyAntiTouchGroups()
    local char = getChar()
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function()
                    p.CollisionGroup = State.AntiTouch and "PartnerLocal" or "Default"
                    p.CanTouch = not State.AntiTouch
                    p.CanCollide = not State.Noclip -- world collision intact unless noclip
                end)
            end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, p in ipairs(plr.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    pcall(function()
                        p.CollisionGroup = State.AntiTouch and "PartnerOthers" or "Default"
                    end)
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if State.AntiTouch then
        applyAntiTouchGroups()
    end
end)

-- ============================================================
-- REAL GOD MODE HOOK
-- ============================================================
pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if State.GodMode then
            if method == "TakeDamage" or method == "Kill" or method == "BreakJoints" then
                if typeof(self) == "Instance" and self:IsA("Humanoid") and self.Parent == LocalPlayer.Character then
                    return
                end
            end
        end
        return oldNamecall(self, ...)
    end)
end)

-- ============================================================
-- TP LOCATION SAVED POINTS
-- ============================================================
local SavedPoints = {Point1 = nil, Point2 = nil}

-- ============================================================
-- RAYFIELD UI
-- ============================================================

-- MAIN TAB
local MainTab = Window:CreateTab({ Name = "Main", Icon = "home" })
addSection(MainTab, "Movement")

MainTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "Speed",
    Callback = function(v) State.Speed = v end
})

MainTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 500},
    Increment = 5,
    Suffix = "Power",
    CurrentValue = 50,
    Flag = "Jump",
    Callback = function(v) State.JumpPower = v end
})

MainTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(v) State.InfJump = v end
})

MainTab:CreateToggle({
    Name = "Air Walk (Lock Altitude)",
    CurrentValue = false,
    Flag = "AirWalk",
    Callback = function(v) State.AirWalk = v end
})

MainTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(v) State.Noclip = v end
})

MainTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(v)
        State.Fly = v
        if v then startFly() else stopFly() end
    end
})

MainTab:CreateSlider({
    Name = "Fly Speed",
    Range = {20, 200},
    Increment = 5,
    Suffix = "Speed",
    CurrentValue = 50,
    Flag = "FlySpeed",
    Callback = function(v) State.FlySpeed = v end
})

MainTab:CreateSlider({
    Name = "Gravity",
    Range = {50, 300},
    Increment = 5,
    Suffix = "G",
    CurrentValue = 196,
    Flag = "Gravity",
    Callback = function(v) State.Gravity = v end
})

MainTab:CreateSlider({
    Name = "FOV",
    Range = {70, 120},
    Increment = 1,
    Suffix = "FOV",
    CurrentValue = 70,
    Flag = "FOV",
    Callback = function(v) State.FOV = v end
})

MainTab:CreateToggle({
    Name = "Anti-AFK",
    CurrentValue = false,
    Flag = "AntiAFK",
    Callback = function(v) State.AntiAFK = v end
})

MainTab:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Flag = "Fullbright",
    Callback = function(v) State.Fullbright = v end
})

-- VISUALS TAB
local VisualTab = Window:CreateTab({ Name = "Visuals", Icon = "eye" })
addSection(VisualTab, "ESP")

VisualTab:CreateToggle({
    Name = "ESP Player (Red Border + Name)",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(v)
        State.ESP = v
        if not v then clearAllESP() end
    end
})

VisualTab:CreateToggle({
    Name = "Hide & Seek Mode (Seeker Red / Hider Blue)",
    CurrentValue = false,
    Flag = "HideSeek",
    Callback = function(v) State.HideSeekMode = v end
})

-- TELEPORT TAB
local TPTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin" })

addSection(TPTab, "TP To Player")

local PlayerDropdown
PlayerDropdown = TPTab:CreateDropdown({
    Name = "Choose Player",
    Options = {"None"},
    CurrentOption = {"None"},
    Flag = "TPPlayer",
    Callback = function(opt)
        local chosen = type(opt) == "table" and opt[1] or opt
        if chosen and chosen ~= "None" then
            State.TPTarget = Players:FindFirstChild(chosen)
        else
            State.TPTarget = nil
        end
    end
})

TPTab:CreateButton({
    Name = "Previous Player",
    Callback = function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p) end
        end
        if #list == 0 then return end
        State.TPTargetIndex = State.TPTargetIndex - 1
        if State.TPTargetIndex < 1 then State.TPTargetIndex = #list end
        State.TPTarget = list[State.TPTargetIndex]
    end
})

TPTab:CreateButton({
    Name = "Next Player",
    Callback = function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p) end
        end
        if #list == 0 then return end
        State.TPTargetIndex = State.TPTargetIndex + 1
        if State.TPTargetIndex > #list then State.TPTargetIndex = 1 end
        State.TPTarget = list[State.TPTargetIndex]
    end
})

TPTab:CreateToggle({
    Name = "TP Behind Selected Player (On/Off)",
    CurrentValue = false,
    Flag = "TPFollow",
    Callback = function(v) State.TPFollow = v end
})

addSection(TPTab, "TP Location (2 Set / 2 Spawn)")

TPTab:CreateButton({
    Name = "Set Point 1",
    Callback = function()
        local r = getRoot()
        if r then SavedPoints.Point1 = r.CFrame end
    end
})

TPTab:CreateButton({
    Name = "Set Point 2",
    Callback = function()
        local r = getRoot()
        if r then SavedPoints.Point2 = r.CFrame end
    end
})

TPTab:CreateButton({
    Name = "Teleport to Point 1 (Spawn 1)",
    Callback = function()
        local r = getRoot()
        if r and SavedPoints.Point1 then r.CFrame = SavedPoints.Point1 end
    end
})

TPTab:CreateButton({
    Name = "Teleport to Point 2 (Spawn 2)",
    Callback = function()
        local r = getRoot()
        if r and SavedPoints.Point2 then r.CFrame = SavedPoints.Point2 end
    end
})

-- COMBAT TAB
local CombatTab = Window:CreateTab({ Name = "Combat", Icon = "crosshair" })
addSection(CombatTab, "Aimbot")

CombatTab:CreateToggle({
    Name = "Aimbot (Head Lock / Enemy Only)",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(v)
        State.Aimbot = v
        if not v then lockedTarget = nil end
    end
})

CombatTab:CreateSlider({
    Name = "Aimbot Range",
    Range = {100, 1000},
    Increment = 50,
    Suffix = "Studs",
    CurrentValue = 500,
    Flag = "AimRange",
    Callback = function(v) State.AimRange = v end
})

addSection(CombatTab, "Hitbox")

CombatTab:CreateToggle({
    Name = "Hitbox Expander",
    CurrentValue = false,
    Flag = "Hitbox",
    Callback = function(v) State.Hitbox = v end
})

CombatTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {5, 30},
    Increment = 1,
    Suffix = "Size",
    CurrentValue = 10,
    Flag = "HitboxSize",
    Callback = function(v) State.HitboxSize = v end
})

CombatTab:CreateToggle({
    Name = "Hitbox Players Only",
    CurrentValue = true,
    Flag = "HitboxPlayersOnly",
    Callback = function(v) State.HitboxPlayersOnly = v end
})

-- PROTECTION TAB
local ProtectTab = Window:CreateTab({ Name = "Protection", Icon = "shield" })

ProtectTab:CreateToggle({
    Name = "Real God Mode",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(v) State.GodMode = v end
})

ProtectTab:CreateToggle({
    Name = "Anti-Touch (Players Only / No Noclip)",
    CurrentValue = false,
    Flag = "AntiTouch",
    Callback = function(v) State.AntiTouch = v end
})

-- KEYBINDS TAB
local KeybindTab = Window:CreateTab({ Name = "Keybinds", Icon = "keyboard" })

KeybindTab:CreateKeybind({
    Name = "Toggle Aimbot",
    CurrentKeybind = "Q",
    HoldToInteract = false,
    Flag = "KeyAimbot",
    Callback = function()
        State.Aimbot = not State.Aimbot
        if not State.Aimbot then lockedTarget = nil end
        pcall(function() Rayfield:Set("Aimbot", State.Aimbot) end)
    end
})

KeybindTab:CreateKeybind({
    Name = "Toggle ESP",
    CurrentKeybind = "E",
    HoldToInteract = false,
    Flag = "KeyESP",
    Callback = function()
        State.ESP = not State.ESP
        if not State.ESP then clearAllESP() end
        pcall(function() Rayfield:Set("ESP", State.ESP) end)
    end
})

KeybindTab:CreateKeybind({
    Name = "Toggle Air Walk",
    CurrentKeybind = "R",
    HoldToInteract = false,
    Flag = "KeyAirWalk",
    Callback = function()
        State.AirWalk = not State.AirWalk
        pcall(function() Rayfield:Set("AirWalk", State.AirWalk) end)
    end
})

-- SETTINGS TAB
local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })

SettingsTab:CreateDropdown({
    Name = "UI Theme",
    Options = {"Default", "Dark", "Light", "Amethyst"},
    CurrentOption = {"Default"},
    Flag = "Theme",
    Callback = function(opt)
        local val = type(opt) == "table" and opt[1] or opt
        pcall(function() Rayfield:SetTheme(val) end)
    end
})

-- ============================================================
-- DROPDOWN AUTO-REFRESH
-- ============================================================
task.spawn(function()
    while task.wait(3) do
        local names = {"None"}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(names, p.Name) end
        end
        pcall(function()
            if PlayerDropdown and PlayerDropdown.Refresh then
                PlayerDropdown:Refresh(names, true)
            end
        end)
    end
end)

-- ============================================================
-- LOAD CONFIG
-- ============================================================
pcall(function()
    Rayfield:LoadConfiguration()
end)
