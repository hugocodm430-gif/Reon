--[[
    Velo - Infinite Stamina (Delta Script)
    Toggle: On = Hindi mababawasan ang energy kapag nag-sprint
            Off = Normal (mababawasan ang energy)
    Author: (ikaw)
]]

-- ========== CONFIG ==========
local CONFIG = {
    LoopDelay = 0.1,        -- seconds bawat check
    StaminaValue = 999999,  -- value na ise-set kapag On
}
-- ============================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local enabled = false
local connections = {}
local isSprinting = false

-- Hanapin ang stamina/energy attribute/Value sa character
local function findStamina(character)
    if not character then return nil end

    -- 1) Common value objects sa loob ng character
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("ValueBase") then
            local n = obj.Name:lower()
            if n:find("stamina") or n:find("energy") or n:find("endurance") then
                return obj
            end
        end
    end

    -- 2) Attribute sa character
    for _, attr in pairs(character:GetAttributes()) do
        if type(attr) == "number" then
            -- hindi natin alam exact name, skip muna
        end
    end

    -- 3) Common attribute names
    for _, name in ipairs({"Stamina", "Energy", "Endurance", "StaminaValue", "EnergyValue"}) do
        local ok, val = pcall(function()
            return character:GetAttribute(name)
        end)
        if ok and type(val) == "number" then
            return name -- ibabalik natin bilang attribute name (special)
        end
    end

    return nil
end

local staminaTarget = nil
local staminaIsAttribute = false
local staminaAttrName = nil

local function refreshStamina()
    local char = LocalPlayer.Character
    if not char then return end
    staminaTarget = nil
    staminaIsAttribute = false
    staminaAttrName = nil

    local result = findStamina(char)
    if typeof(result) == "Instance" then
        staminaTarget = result
    elseif type(result) == "string" then
        staminaIsAttribute = true
        staminaAttrName = result
    end
end

local function setStaminaUnlimited()
    if not enabled then return end
    local char = LocalPlayer.Character
    if not char then return end

    if staminaIsAttribute and staminaAttrName then
        pcall(function()
            char:SetAttribute(staminaAttrName, CONFIG.StaminaValue)
        end)
    elseif staminaTarget and staminaTarget.Parent then
        pcall(function()
            staminaTarget.Value = CONFIG.StaminaValue
        end)
    end
end

-- ===== Detect sprint (para malaman kung tumatakbo) =====
-- Note: depende sa game, pero general check
local function hookSprint(character)
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local conn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        isSprinting = humanoid.WalkSpeed > 16
    end)
    table.insert(connections, conn)

    local conn2 = humanoid.Running:Connect(function(speed)
        isSprinting = speed > 16
    end)
    table.insert(connections, conn2)
end

-- ===== Setup pag spawn =====
local function onCharacterAdded(character)
    -- clear old connections
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    connections = {}

    task.wait(1) -- hintayin mag-load
    refreshStamina()
    hookSprint(character)

    if enabled then
        setStaminaUnlimited()
    end
end

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

-- ===== Loop =====
task.spawn(function()
    while task.wait(CONFIG.LoopDelay) do
        if enabled then
            if staminaTarget == nil and staminaAttrName == nil then
                refreshStamina()
            end
            setStaminaUnlimited()
        end
    end
end)

-- ============================================
-- UI: On / Off Toggle Box
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VeloInfStaminaUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Name = "ToggleFrame"
Frame.Size = UDim2.new(0, 180, 0, 70)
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
ToggleBtn.Position = UDim2.new(0, 10, 0, 34)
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
