--[[
    Velo - Infinite Stamina (Delta Script) v2
    FIXED: smarter detection + debug output
]]

local CONFIG = {
    LoopDelay = 0.1,
    StaminaValue = 999999,
    SprintSpeedThreshold = 17, -- WalkSpeed na itinuturing na "sprint"
    Debug = true,              -- i-off (= false) kapag gumana na
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local enabled = false
local staminaTarget = nil       -- ValueBase instance
local staminaAttrName = nil     -- attribute name sa character/humanoid
local staminaAttrOwner = nil    -- kung saan nakalagay (Humanoid o Character)
local debugShown = {}

local function log(...)
    if CONFIG.Debug then
        print("[VeloInfStamina]", ...)
    end
end

-- ============ DETECTION ============
local function scanForStamina(character)
    local found = { values = {}, attrs = {} }

    -- 1) ValueBase sa character
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("ValueBase") then
            local n = obj.Name:lower()
            if n:find("stamina") or n:find("energy") or n:find("endurance") or n:find("sprint") then
                table.insert(found.values, obj)
            end
        end
    end

    -- 2) Attributes sa character
    for attrName, val in pairs(character:GetAttributes()) do
        if type(val) == "number" then
            local n = attrName:lower()
            if n:find("stamina") or n:find("energy") or n:find("endurance") or n:find("sprint") then
                found.attrs[attrName] = character
            end
        end
    end

    -- 3) Attributes sa Humanoid
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        for attrName, val in pairs(humanoid:GetAttributes()) do
            if type(val) == "number" then
                local n = attrName:lower()
                if n:find("stamina") or n:find("energy") or n:find("endurance") or n:find("sprint") then
                    found.attrs[attrName] = humanoid
                end
            end
        end
    end

    return found
end

local function refreshStamina()
    local char = LocalPlayer.Character
    if not char then return end

    staminaTarget = nil
    staminaAttrName = nil
    staminaAttrOwner = nil

    local found = scanForStamina(char)

    if #found.values > 0 then
        staminaTarget = found.values[1]
        log("Found ValueBase:", staminaTarget:GetFullName(), "current =", staminaTarget.Value)
    end

    for name, owner in pairs(found.attrs) do
        staminaAttrName = name
        staminaAttrOwner = owner
        log("Found Attribute:", name, "on", owner.Name, "current =", owner:GetAttribute(name))
        break
    end

    if not staminaTarget and not staminaAttrName then
        log("⚠️ Walang stamina/energy na nahanap! Ipapasa ang debug scan...")
        debugScan(char)
    end
end

-- I-print lahat ng numeric values/attributes para makita mo ano ang meron
function debugScan(char)
    if not CONFIG.Debug then return end
    print("======= VELO DEBUG SCAN =======")
    print("--- ValueBase sa character ---")
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("ValueBase") then
            print("  ", obj:GetFullName(), "=", obj.Value)
        end
    end
    print("--- Attributes sa character ---")
    for name, val in pairs(char:GetAttributes()) do
        print("  ", name, "=", val)
    end
    local h = char:FindFirstChildOfClass("Humanoid")
    if h then
        print("--- Attributes sa Humanoid ---")
        for name, val in pairs(h:GetAttributes()) do
            print("  ", name, "=", val)
        end
    end
    print("--- Values sa ReplicatedStorage (may stamina/energy/sprint) ---")
    for _, obj in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if obj:IsA("ValueBase") then
            local n = obj.Name:lower()
            if n:find("stamina") or n:find("energy") or n:find("sprint") then
                print("  RS:", obj:GetFullName(), "=", obj.Value)
            end
        end
    end
    print("===============================")
end

-- ============ SET STAMINA ============
local function setStaminaUnlimited()
    if not enabled then return end

    if staminaTarget and staminaTarget.Parent then
        pcall(function()
            staminaTarget.Value = CONFIG.StaminaValue
        end)
    end

    if staminaAttrName and staminaAttrOwner then
        pcall(function()
            staminaAttrOwner:SetAttribute(staminaAttrName, CONFIG.StaminaValue)
        end)
    end
end

-- ============ SPRINT STATE ============
local isSprinting = false
local humanoidConn = nil

local function hookHumanoid(character)
    if humanoidConn then
        humanoidConn:Disconnect()
        humanoidConn = nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    -- Track ang sprint (gamit WalkSpeed)
    humanoidConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        isSprinting = humanoid.WalkSpeed >= CONFIG.SprintSpeedThreshold
    end)
end

-- ============ CHARACTER SPAWN ============
local function onCharacterAdded(character)
    task.wait(1.5) -- hintayin mag-load ang values
    refreshStamina()
    hookHumanoid(character)
    if enabled then
        setStaminaUnlimited()
    end
end

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

-- ============ LOOP ============
task.spawn(function()
    while task.wait(CONFIG.LoopDelay) do
        if enabled then
            -- Kapag nawala (hal. respawn), refresh
            if (staminaTarget and not staminaTarget.Parent) or
               (staminaAttrName and (not staminaAttrOwner or not staminaAttrOwner.Parent)) then
                refreshStamina()
            end
            setStaminaUnlimited()
        end
    end
end)

-- ============ UI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VeloInfStaminaUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 80)
Frame.Position = UDim2.new(0, 20, 0, 20)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 28)
Title.Position = UDim2.new(0, 0, 0, 4)
Title.BackgroundTransparency = 1
Title.Text = "Velo - Infinite Energy"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -20, 0, 30)
ToggleBtn.Position = UDim2.new(0, 10, 0, 40)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "OFF"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextScaled = true
ToggleBtn.Parent = Frame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = ToggleBtn

ToggleBtn.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        ToggleBtn.Text = "ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 90)
        refreshStamina()
        setStaminaUnlimited()
    else
        ToggleBtn.Text = "OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)
