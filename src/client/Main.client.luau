--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cars = require(script.Parent:WaitForChild("Cars"))
local Guests = require(script.Parent:WaitForChild("Guests"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Machines = require(script.Parent:WaitForChild("Machines"))
local Music = require(script.Parent:WaitForChild("Music"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

Hud.start(
	remotes:WaitForChild("Neueroeffnung") :: RemoteEvent,
	remotes:WaitForChild("Tagesbonus") :: RemoteEvent,
	remotes:WaitForChild("AutoHolen") :: RemoteEvent
);
(remotes:WaitForChild("Meldung") :: RemoteEvent).OnClientEvent:Connect(Hud.toast);
(remotes:WaitForChild("Eingesammelt") :: RemoteEvent).OnClientEvent:Connect(Hud.collected)
Music.start()
Guests.start()
Machines.start()

-- Leuchtspur zur nächsten bezahlbaren Kaufplatte
local beam = Instance.new("Beam")
beam.Color = ColorSequence.new(Color3.fromRGB(64, 214, 255))
beam.LightEmission = 1
beam.Width0 = 0.6
beam.Width1 = 1.4
beam.FaceCamera = true
beam.Transparency = NumberSequence.new(0.3)
beam.Enabled = false
beam.Parent = Workspace

local function attachment(part: BasePart, height: number): Attachment
	local existing = part:FindFirstChild("Wegweiser")
	if existing then
		return existing :: Attachment
	end
	local a = Instance.new("Attachment")
	a.Name = "Wegweiser"
	a.Parent = part
	a.CFrame = part.CFrame:ToObjectSpace(CFrame.new(part.CFrame.Position + Vector3.new(0, height, 0)))
	return a
end

local AFFORD = Color3.fromRGB(70, 220, 120)
local TOO_EXPENSIVE = Color3.fromRGB(190, 50, 80)

local function ownFolder(): Instance?
	return Workspace:FindFirstChild("Arcade_" .. player.UserId)
end

local function cheapestPad(cash: number): Instance?
	local arcade = ownFolder()
	local pads = arcade and arcade:FindFirstChild("Kaufplatten")
	local best: Instance? = nil
	local bestPrice = math.huge
	if pads then
		for _, pad in pads:GetChildren() do
			local price = pad:GetAttribute("Kosten") :: number?
			local plate = pad:FindFirstChild("Platte") :: BasePart?
			if price and plate then
				plate.Color = if cash >= price then AFFORD else TOO_EXPENSIVE
				if price < bestPrice then
					best, bestPrice = pad, price
				end
			end
		end
	end
	return best
end

-- Preisschild an den eigenen Geräten: grün, sobald das Geld für die Verbesserung reicht
local PILL_READY = Color3.fromRGB(28, 140, 78)
local PILL_WAIT = Color3.fromRGB(14, 14, 38)

local function paintUpgrades(cash: number)
	local arcade = ownFolder()
	if not arcade then
		return
	end
	for _, machine in arcade:GetChildren() do
		local anchor = machine:FindFirstChild("Anker")
		local gui = anchor and anchor:FindFirstChild("Kasse")
		local pill = gui and gui:FindFirstChild("Preisschild") :: Frame?
		if pill then
			local cost = machine:GetAttribute("VerbessernKosten") :: number?
			pill.BackgroundColor3 = if cost and cash >= cost then PILL_READY else PILL_WAIT
		end
	end
end

-- Knöpfe und Kaufplatten fremder Arcades ausblenden (der Server prüft trotzdem selbst)
local function hideForeign(arcade: Instance)
	if not arcade.Name:match("^Arcade_") then
		return
	end
	local own = arcade.Name == "Arcade_" .. player.UserId
	local function hide(instance: Instance)
		if own then
			if instance.Name == "Mitfahren" then -- im eigenen Auto sitzt man am Steuer
				(instance :: ProximityPrompt).MaxActivationDistance = 0
			end
		elseif instance:IsA("ProximityPrompt") and instance.Name ~= "Mitfahren" then
			instance.MaxActivationDistance = 0
		elseif instance:IsA("BasePart") and (instance:FindFirstAncestor("Kaufplatten") or instance:FindFirstAncestor("Vorschau") or instance:FindFirstAncestor("Fahrziel")) then
			instance.Transparency = 1
		elseif instance:IsA("BillboardGui") and (instance.Name == "Preis" or instance.Name == "Kasse" or instance.Name == "Fahrschild") then
			instance.Enabled = false
		end
	end
	arcade.DescendantAdded:Connect(hide)
	for _, instance in arcade:GetDescendants() do
		hide(instance)
	end
end
Workspace.ChildAdded:Connect(hideForeign)
for _, child in Workspace:GetChildren() do
	hideForeign(child)
end

local goal: Instance? = nil
local sinceSearch = 1

RunService.RenderStepped:Connect(function(dt)
	local cash = player:GetAttribute("Geld") :: number? or 0
	sinceSearch += dt
	if sinceSearch > 0.2 or (goal and not goal.Parent) then
		sinceSearch = 0
		goal = cheapestPad(cash)
		paintUpgrades(cash)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local plate = goal and goal:FindFirstChild("Platte") :: BasePart?
		local affordable = goal ~= nil and cash >= goal:GetAttribute("Kosten") :: number
		if goal and not affordable then -- genug Geld liegt schon an der Kasse: Spur dorthin
			local waiting = player:GetAttribute("Kasse") :: number? or 0
			local arcade = ownFolder()
			local desk = arcade and arcade:FindFirstChild("cashier")
			local spot = desk and desk:FindFirstChild("Abholkreis") :: BasePart?
			if spot and cash + waiting >= goal:GetAttribute("Kosten") :: number then
				plate, affordable = spot, true
			end
		end
		if Cars.driving() then -- im Auto zeigt die Spur zum Fahrziel
			local arcade = ownFolder()
			local marker = arcade and arcade:FindFirstChild("Fahrziel")
			plate = marker and marker:FindFirstChild("Ziel") :: BasePart?
			affordable = plate ~= nil
		end
		if root and plate and affordable then
			beam.Attachment0 = attachment(root, 0)
			beam.Attachment1 = attachment(plate, 1)
			beam.Enabled = true
		else
			beam.Enabled = false
		end
	end
	Cars.update(dt)
	Hud.update(dt, goal)
	Guests.update(dt, (Workspace.CurrentCamera :: Camera).CFrame.Position)
	Machines.update(dt, (Workspace.CurrentCamera :: Camera).CFrame.Position)
end)
