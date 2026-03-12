--[[
PetrolGui.client.lua
Place ce LocalScript dans StarterPlayerScripts.

GUI:
- Affiche Petrol / Money
- Boutique de pompes (Basic, Gold, Diamond)
- Bouton Acheter + affichage stock
- Sélection du type pour le prochain placement
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BUY_EVENT_NAME = "BuyPumpEvent"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local buyPumpEvent = ReplicatedStorage:WaitForChild(BUY_EVENT_NAME)

local PUMP_OFFERS = {
    { id = "Basic", label = "Pompe Basic", price = 25 },
    { id = "Gold", label = "Pompe Or", price = 150 },
    { id = "Diamond", label = "Pompe Diamant", price = 500 },
}

if not player:GetAttribute("SelectedPumpType") then
    player:SetAttribute("SelectedPumpType", "Basic")
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ResourceGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(320, 320)
panel.Position = UDim2.fromOffset(20, 20)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
panel.BackgroundTransparency = 0.2
panel.BorderSizePixel = 0
panel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = panel

local petrolLabel = Instance.new("TextLabel")
petrolLabel.Size = UDim2.new(1, -20, 0, 30)
petrolLabel.Position = UDim2.fromOffset(10, 10)
petrolLabel.BackgroundTransparency = 1
petrolLabel.TextXAlignment = Enum.TextXAlignment.Left
petrolLabel.Font = Enum.Font.GothamBold
petrolLabel.TextSize = 20
petrolLabel.TextColor3 = Color3.fromRGB(255, 210, 80)
petrolLabel.Text = "Petrol: 0"
petrolLabel.Parent = panel

local moneyLabel = Instance.new("TextLabel")
moneyLabel.Size = UDim2.new(1, -20, 0, 26)
moneyLabel.Position = UDim2.fromOffset(10, 42)
moneyLabel.BackgroundTransparency = 1
moneyLabel.TextXAlignment = Enum.TextXAlignment.Left
moneyLabel.Font = Enum.Font.Gotham
moneyLabel.TextSize = 18
moneyLabel.TextColor3 = Color3.fromRGB(180, 255, 120)
moneyLabel.Text = "Money: 0$"
moneyLabel.Parent = panel

local selectedLabel = Instance.new("TextLabel")
selectedLabel.Size = UDim2.new(1, -20, 0, 24)
selectedLabel.Position = UDim2.fromOffset(10, 68)
selectedLabel.BackgroundTransparency = 1
selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
selectedLabel.Font = Enum.Font.Gotham
selectedLabel.TextSize = 15
selectedLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
selectedLabel.Text = "Sélection: Basic"
selectedLabel.Parent = panel

local helpLabel = Instance.new("TextLabel")
helpLabel.Size = UDim2.new(1, -20, 0, 20)
helpLabel.Position = UDim2.fromOffset(10, 92)
helpLabel.BackgroundTransparency = 1
helpLabel.TextXAlignment = Enum.TextXAlignment.Left
helpLabel.Font = Enum.Font.Gotham
helpLabel.TextSize = 12
helpLabel.TextColor3 = Color3.fromRGB(170, 170, 170)
helpLabel.Text = "Acheter -> stock ; ensuite clique au sol pour poser"
helpLabel.Parent = panel

local buttonContainer = Instance.new("Frame")
buttonContainer.Size = UDim2.new(1, -20, 0, 190)
buttonContainer.Position = UDim2.fromOffset(10, 122)
buttonContainer.BackgroundTransparency = 1
buttonContainer.Parent = panel

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
layout.VerticalAlignment = Enum.VerticalAlignment.Top
layout.Parent = buttonContainer

local stats = player:WaitForChild("Stats")
local petrol = stats:WaitForChild("Petrol")
local inventory = stats:WaitForChild("PumpInventory")
local leaderstats = player:WaitForChild("leaderstats")
local money = leaderstats:WaitForChild("Money")

local rows = {}

local function setSelectedPumpType(pumpTypeId)
    player:SetAttribute("SelectedPumpType", pumpTypeId)
    selectedLabel.Text = string.format("Sélection: %s", pumpTypeId)
end

for _, offer in ipairs(PUMP_OFFERS) do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 54)
    row.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
    row.BorderSizePixel = 0
    row.Parent = buttonContainer

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 6)
    rowCorner.Parent = row

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.58, 0, 1, 0)
    title.Position = UDim2.fromOffset(8, 0)
    title.BackgroundTransparency = 1
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.Gotham
    title.TextSize = 14
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Text = string.format("%s - %d$", offer.label, offer.price)
    title.Parent = row

    local buyButton = Instance.new("TextButton")
    buyButton.Size = UDim2.fromOffset(72, 32)
    buyButton.Position = UDim2.new(1, -150, 0.5, -16)
    buyButton.BackgroundColor3 = Color3.fromRGB(56, 110, 56)
    buyButton.TextColor3 = Color3.new(1, 1, 1)
    buyButton.Font = Enum.Font.GothamBold
    buyButton.TextSize = 13
    buyButton.Text = "Acheter"
    buyButton.Parent = row

    local buyCorner = Instance.new("UICorner")
    buyCorner.CornerRadius = UDim.new(0, 6)
    buyCorner.Parent = buyButton

    local selectButton = Instance.new("TextButton")
    selectButton.Size = UDim2.fromOffset(62, 32)
    selectButton.Position = UDim2.new(1, -74, 0.5, -16)
    selectButton.BackgroundColor3 = Color3.fromRGB(65, 65, 130)
    selectButton.TextColor3 = Color3.new(1, 1, 1)
    selectButton.Font = Enum.Font.GothamBold
    selectButton.TextSize = 13
    selectButton.Text = "Choisir"
    selectButton.Parent = row

    local selectCorner = Instance.new("UICorner")
    selectCorner.CornerRadius = UDim.new(0, 6)
    selectCorner.Parent = selectButton

    local stockValue = inventory:WaitForChild(offer.id)
    local stockLabel = Instance.new("TextLabel")
    stockLabel.Size = UDim2.fromOffset(90, 16)
    stockLabel.Position = UDim2.new(1, -98, 0, 2)
    stockLabel.BackgroundTransparency = 1
    stockLabel.TextXAlignment = Enum.TextXAlignment.Right
    stockLabel.Font = Enum.Font.Gotham
    stockLabel.TextSize = 11
    stockLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
    stockLabel.Text = "Stock: 0"
    stockLabel.Parent = row

    rows[offer.id] = { stock = stockLabel, stockValue = stockValue }

    buyButton.MouseButton1Click:Connect(function()
        buyPumpEvent:FireServer(offer.id)
    end)

    selectButton.MouseButton1Click:Connect(function()
        setSelectedPumpType(offer.id)
    end)

    stockValue:GetPropertyChangedSignal("Value"):Connect(function()
        stockLabel.Text = string.format("Stock: %d", stockValue.Value)
    end)
    stockLabel.Text = string.format("Stock: %d", stockValue.Value)
end

local function refreshResources()
    petrolLabel.Text = string.format("Petrol: %d", petrol.Value)
    moneyLabel.Text = string.format("Money: %d$", money.Value)
end

petrol:GetPropertyChangedSignal("Value"):Connect(refreshResources)
money:GetPropertyChangedSignal("Value"):Connect(refreshResources)

setSelectedPumpType(player:GetAttribute("SelectedPumpType") or "Basic")
refreshResources()
