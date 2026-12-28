-- Unlimited Energy Script (Delta / Velo)
-- May maliit na box na may ON/OFF toggle

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local unlimitedEnabled = true -- default ON

-- ===== GUI (maliit na box na may ON/OFF) =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UnlimitedEnergyGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 130, 0, 45)
Frame.Position = UDim2.new(0, 20, 0, 100)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 20)
Title.Position = UDim2.new(0, 0, 0, 2)
Title.BackgroundTransparency = 1
Title.Text = "Unlimited Energy"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 70, 0, 20)
ToggleBtn.Position = UDim2.new(0.5, -35, 0, 22)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "ON"
ToggleBtn.TextScaled = true
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Parent = Frame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 6)
BtnCorner.Parent = ToggleBtn

-- ===== Toggle logic =====
local function updateBtn()
    if unlimitedEnabled then
        ToggleBtn.Text = "ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    else
        ToggleBtn.Text = "OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
    end
end

updateBtn()

ToggleBtn.MouseButton1Click:Connect(function()
    unlimitedEnabled = not unlimitedEnabled
    updateBtn()
end)

-- ===== Energy refill logic =====
-- Susubukan i-set ang energy attributes/values sa 100 (max) kada frame kapag ON
-- Karaniwang energy bar sa mga laro: attribute "Energy", Value object "Energy", o Stamina

local function refillEnergy()
    local char = LocalPlayer.Character
    if not char then return end

    -- 1) Attribute sa character ("Energy", "Stamina", "energy")
    for _, attr in ipairs({"Energy", "energy", "Stamina", "stamina", "EnergyValue"}) do
        if char:GetAttribute(attr) ~= nil then
            pcall(function()
                char:SetAttribute(attr, 100)
            end)
        end
    end

    -- 2) Value object sa character (IntValue/NumberValue na pangalan Energy/Stamina)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("ValueBase") then
            local n = obj.Name:lower()
            if n:find("energy") or n:find("stamina") then
                pcall(function()
                    obj.Value = 100
                end)
            end
        end
    end

    -- 3) Attribute sa LocalPlayer ("Energy")
    if LocalPlayer:GetAttribute("Energy") ~= nil then
        pcall(function()
            LocalPlayer:SetAttribute("Energy", 100)
        end)
    end

    -- 4) Attribute/Value sa PlayerGui (kung doon naka-store)
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, obj in ipairs(pGui:GetDescendants()) do
            if obj:IsA("ValueBase") then
                local n = obj.Name:lower()
                if n:find("energy") or n:find("stamina") then
                    pcall(function()
                        obj.Value = 100
                    end)
                end
            end
            for _, attr in ipairs({"Energy", "energy", "Stamina", "stamina"}) do
                if obj:GetAttribute(attr) ~= nil then
                    pcall(function()
                        obj:SetAttribute(attr, 100)
                    end)
                end
            end
        end
    end
end

-- ===== Main loop =====
RunService.RenderStepped:Connect(function()
    if unlimitedEnabled then
        refillEnergy()
    end
end)

print("[Unlimited Energy] Loaded! Toggle button sa itaas-kaliwa (draggable).")
