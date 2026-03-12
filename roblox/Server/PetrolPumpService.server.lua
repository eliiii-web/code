--[[
PetrolPumpService.server.lua
Place ce Script dans ServerScriptService.

Prérequis dans ReplicatedStorage :
1) Un RemoteEvent nommé "PlacePumpEvent"
2) Un RemoteEvent nommé "BuyPumpEvent"
3) Soit un template legacy "PumpTemplate"
   soit un dossier "PumpTemplates" avec des modèles nommés (Basic, Gold, Diamond...)

Prérequis dans Workspace :
1) Une Part de sol nommée "Ground"
2) Un NPC (Model ou Part) nommé "Sell"
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PLACE_EVENT_NAME = "PlacePumpEvent"
local BUY_EVENT_NAME = "BuyPumpEvent"
local LEGACY_TEMPLATE_NAME = "PumpTemplate"
local TEMPLATES_FOLDER_NAME = "PumpTemplates"
local GROUND_NAME = "Ground"
local SELL_NPC_NAME = "Sell"

local PUMP_MAX_DISTANCE = 120
local MIN_PUMP_SPACING = 14
local TICK_SECONDS = 1
local PETROL_SELL_PRICE = 2
local START_MONEY = 100

local PUMP_TYPES = {
    Basic = { price = 25, petrolPerTick = 1, templateName = "Basic" },
    Gold = { price = 150, petrolPerTick = 4, templateName = "Gold" },
    Diamond = { price = 500, petrolPerTick = 12, templateName = "Diamond" },
}

local placePumpEvent = ReplicatedStorage:WaitForChild(PLACE_EVENT_NAME)
local buyPumpEvent = ReplicatedStorage:WaitForChild(BUY_EVENT_NAME)
local ground = workspace:WaitForChild(GROUND_NAME)
local sellNpc = workspace:WaitForChild(SELL_NPC_NAME)

local templatesFolder = ReplicatedStorage:FindFirstChild(TEMPLATES_FOLDER_NAME)
local legacyTemplate = ReplicatedStorage:FindFirstChild(LEGACY_TEMPLATE_NAME)

local playerProductionPerTick = {}
local placedPumpPositions = {}

local function getOrCreateLeaderstats(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    local money = leaderstats:FindFirstChild("Money")
    if not money then
        money = Instance.new("IntValue")
        money.Name = "Money"
        money.Value = START_MONEY
        money.Parent = leaderstats
    end

    return money
end

local function getOrCreateStatsFolder(player)
    local stats = player:FindFirstChild("Stats")
    if not stats then
        stats = Instance.new("Folder")
        stats.Name = "Stats"
        stats.Parent = player
    end

    local petrol = stats:FindFirstChild("Petrol")
    if not petrol then
        petrol = Instance.new("IntValue")
        petrol.Name = "Petrol"
        petrol.Value = 0
        petrol.Parent = stats
    end

    return stats, petrol
end

local function getOrCreateInventoryFolder(player)
    local stats = getOrCreateStatsFolder(player)
    local inventory = stats:FindFirstChild("PumpInventory")
    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "PumpInventory"
        inventory.Parent = stats
    end

    for pumpTypeId, _ in pairs(PUMP_TYPES) do
        local item = inventory:FindFirstChild(pumpTypeId)
        if not item then
            item = Instance.new("IntValue")
            item.Name = pumpTypeId
            item.Value = 0
            item.Parent = inventory
        end
    end

    return inventory
end

local function isInsideGround(hitPosition)
    local localPos = ground.CFrame:PointToObjectSpace(hitPosition)
    local halfSize = ground.Size * 0.5

    return math.abs(localPos.X) <= halfSize.X
        and math.abs(localPos.Z) <= halfSize.Z
        and math.abs(localPos.Y) <= (halfSize.Y + 5)
end

local function isTooCloseToAnotherPump(position)
    for _, existingPos in ipairs(placedPumpPositions) do
        local dx = existingPos.X - position.X
        local dz = existingPos.Z - position.Z
        local flatDistance = math.sqrt((dx * dx) + (dz * dz))
        if flatDistance < MIN_PUMP_SPACING then
            return true
        end
    end

    return false
end

local function getGroundTopY()
    return ground.Position.Y + (ground.Size.Y * 0.5)
end

local function resolveTemplateForType(pumpTypeId)
    local definition = PUMP_TYPES[pumpTypeId]
    if not definition then
        return nil
    end

    if templatesFolder then
        local byName = templatesFolder:FindFirstChild(definition.templateName)
        if byName then
            return byName
        end
    end

    -- Fallback: si aucun template spécifique n'existe,
    -- on autorise tout de même le type avec PumpTemplate.
    return legacyTemplate
end

local function placePumpAtPosition(template, requestedPosition)
    local pumpClone = template:Clone()
    local targetPosition = Vector3.new(requestedPosition.X, getGroundTopY(), requestedPosition.Z)

    if pumpClone:IsA("Model") then
        if not pumpClone.PrimaryPart then
            local anyPart = pumpClone:FindFirstChildWhichIsA("BasePart", true)
            if anyPart then
                pumpClone.PrimaryPart = anyPart
            else
                return nil
            end
        end

        local pivot = pumpClone:GetPivot()
        local boundsCFrame, boundsSize = pumpClone:GetBoundingBox()
        local modelBottomY = boundsCFrame.Position.Y - (boundsSize.Y * 0.5)
        local bottomOffsetFromPivot = pivot.Position.Y - modelBottomY
        pumpClone:PivotTo(CFrame.new(targetPosition + Vector3.new(0, bottomOffsetFromPivot, 0)))
    elseif pumpClone:IsA("BasePart") then
        pumpClone.CFrame = CFrame.new(targetPosition + Vector3.new(0, pumpClone.Size.Y * 0.5, 0))
    else
        return nil
    end

    pumpClone.Parent = workspace
    return pumpClone
end

local function getHumanoidRootPart(player)
    return player.Character and player.Character:FindFirstChild("HumanoidRootPart") or nil
end

local function startProductionLoop()
    task.spawn(function()
        while true do
            for _, player in ipairs(Players:GetPlayers()) do
                local production = playerProductionPerTick[player.UserId] or 0
                if production > 0 then
                    local _, petrol = getOrCreateStatsFolder(player)
                    petrol.Value += production
                end
            end

            task.wait(TICK_SECONDS)
        end
    end)
end

local function getSellPromptParent()
    if sellNpc:IsA("BasePart") then
        return sellNpc
    end

    if sellNpc:IsA("Model") then
        return sellNpc.PrimaryPart or sellNpc:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function setupSellPrompt()
    local promptParent = getSellPromptParent()
    if not promptParent then
        warn("Sell NPC n'a pas de BasePart pour attacher un ProximityPrompt")
        return
    end

    local prompt = promptParent:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then
        prompt = Instance.new("ProximityPrompt")
        prompt.Name = "SellPetrolPrompt"
        prompt.ActionText = "Vendre le pétrole"
        prompt.ObjectText = "Sell"
        prompt.KeyboardKeyCode = Enum.KeyCode.E
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 10
        prompt.RequiresLineOfSight = false
        prompt.Parent = promptParent
    end

    prompt.Triggered:Connect(function(player)
        local _, petrol = getOrCreateStatsFolder(player)
        local money = getOrCreateLeaderstats(player)
        if petrol.Value <= 0 then
            return
        end

        local sold = petrol.Value
        petrol.Value = 0
        money.Value += sold * PETROL_SELL_PRICE
    end)
end

local function getInventoryItem(player, pumpTypeId)
    local inventory = getOrCreateInventoryFolder(player)
    return inventory:FindFirstChild(pumpTypeId)
end

Players.PlayerAdded:Connect(function(player)
    getOrCreateStatsFolder(player)
    getOrCreateLeaderstats(player)
    getOrCreateInventoryFolder(player)
    playerProductionPerTick[player.UserId] = playerProductionPerTick[player.UserId] or 0
end)

Players.PlayerRemoving:Connect(function(player)
    playerProductionPerTick[player.UserId] = nil
end)

buyPumpEvent.OnServerEvent:Connect(function(player, requestedPumpType)
    if typeof(requestedPumpType) ~= "string" then
        return
    end

    local definition = PUMP_TYPES[requestedPumpType]
    if not definition then
        return
    end

    local money = getOrCreateLeaderstats(player)
    if money.Value < definition.price then
        return
    end

    local inventoryItem = getInventoryItem(player, requestedPumpType)
    if not inventoryItem then
        return
    end

    money.Value -= definition.price
    inventoryItem.Value += 1
end)

placePumpEvent.OnServerEvent:Connect(function(player, requestedPosition, requestedPumpType)
    if typeof(requestedPosition) ~= "Vector3" then
        return
    end

    local pumpTypeId = typeof(requestedPumpType) == "string" and requestedPumpType or "Basic"
    local definition = PUMP_TYPES[pumpTypeId]
    if not definition then
        return
    end

    local template = resolveTemplateForType(pumpTypeId)
    if not template then
        return
    end

    local root = getHumanoidRootPart(player)
    if not root then
        return
    end

    if (root.Position - requestedPosition).Magnitude > PUMP_MAX_DISTANCE then
        return
    end

    if not isInsideGround(requestedPosition) then
        return
    end

    if isTooCloseToAnotherPump(requestedPosition) then
        return
    end

    local inventoryItem = getInventoryItem(player, pumpTypeId)
    if not inventoryItem or inventoryItem.Value <= 0 then
        return
    end

    local pump = placePumpAtPosition(template, requestedPosition)
    if not pump then
        return
    end

    inventoryItem.Value -= 1
    pump:SetAttribute("OwnerUserId", player.UserId)
    pump:SetAttribute("PumpType", pumpTypeId)

    table.insert(placedPumpPositions, Vector3.new(requestedPosition.X, getGroundTopY(), requestedPosition.Z))
    playerProductionPerTick[player.UserId] = (playerProductionPerTick[player.UserId] or 0) + definition.petrolPerTick
end)

for _, player in ipairs(Players:GetPlayers()) do
    getOrCreateStatsFolder(player)
    getOrCreateLeaderstats(player)
    getOrCreateInventoryFolder(player)
    playerProductionPerTick[player.UserId] = playerProductionPerTick[player.UserId] or 0
end

setupSellPrompt()
startProductionLoop()
