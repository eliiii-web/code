--[[
PumpPlacement.client.lua
Place ce LocalScript dans StarterPlayerScripts.

Fonctions:
- Affiche un rond de prévisualisation vert sur Ground avant placement
- Clique gauche pour placer la pompe sélectionnée

Le type sélectionné vient de l'attribut LocalPlayer: "SelectedPumpType" (défaut: Basic).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local PLACE_EVENT_NAME = "PlacePumpEvent"
local GROUND_NAME = "Ground"

local PREVIEW_DIAMETER = 8
local PREVIEW_THICKNESS = 0.15

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local placePumpEvent = ReplicatedStorage:WaitForChild(PLACE_EVENT_NAME)
local ground = workspace:WaitForChild(GROUND_NAME)

local preview = Instance.new("Part")
preview.Name = "PumpPlacementPreview"
preview.Shape = Enum.PartType.Cylinder
preview.Size = Vector3.new(PREVIEW_THICKNESS, PREVIEW_DIAMETER, PREVIEW_DIAMETER)
preview.Anchored = true
preview.CanCollide = false
preview.CanTouch = false
preview.CanQuery = false
preview.Material = Enum.Material.Neon
preview.Color = Color3.fromRGB(80, 255, 80)
preview.Transparency = 0.35
preview.CastShadow = false
preview.Parent = workspace

local function getSelectedPumpType()
    local selected = player:GetAttribute("SelectedPumpType")
    if typeof(selected) ~= "string" or selected == "" then
        return "Basic"
    end

    return selected
end

RunService.RenderStepped:Connect(function()
    local target = mouse.Target
    local hit = mouse.Hit

    if target == ground then
        preview.Transparency = 0.35
        preview.CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
    else
        preview.Transparency = 1
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    local target = mouse.Target
    if target ~= ground then
        return
    end

    placePumpEvent:FireServer(mouse.Hit.Position, getSelectedPumpType())
end)
