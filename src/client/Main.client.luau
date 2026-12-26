--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Guests = require(script.Parent:WaitForChild("Guests"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Machines = require(script.Parent:WaitForChild("Machines"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

Hud.start(remotes:WaitForChild("Neueroeffnung") :: RemoteEvent);
(remotes:WaitForChild("Meldung") :: RemoteEvent).OnClientEvent:Connect(Hud.toast);
(remotes:WaitForChild("Eingesammelt") :: RemoteEvent).OnClientEvent:Connect(Hud.collected)
Guests.start()
Machines.start()

-- Leuchtspur zur nächsten bezahlbaren Kaufplatte
local beam = Instance.new("Beam")
beam.Color = ColorSequence.new(Color3.fromRGB(250, 200, 80))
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
local TOO_EXPENSIVE = Color3.fromRGB(150, 60, 80)

local function ownFolder(): Instance?
	return Workspace:FindFirstChild("Casino_" .. player.UserId)
end

local function cheapestPad(cash: number): Instance?
	local casino = ownFolder()
	local pads = casino and casino:FindFirstChild("Kaufplatten")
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

-- Knöpfe und Kaufplatten fremder Casinos ausblenden (der Server prüft trotzdem selbst)
local function hideForeign(casino: Instance)
	if not casino.Name:match("^Casino_") or casino.Name == "Casino_" .. player.UserId then
		return
	end
	local function hide(instance: Instance)
		if instance:IsA("ProximityPrompt") then
			instance.MaxActivationDistance = 0
		elseif instance:IsA("BasePart") and instance:FindFirstAncestor("Kaufplatten") then
			instance.Transparency = 1
		elseif instance:IsA("BillboardGui") and (instance.Name == "Preis" or instance.Name == "Kasse") then
			instance.Enabled = false
		end
	end
	casino.DescendantAdded:Connect(hide)
	for _, instance in casino:GetDescendants() do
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
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local plate = goal and goal:FindFirstChild("Platte") :: BasePart?
		if root and plate and cash >= (goal :: Instance):GetAttribute("Kosten") :: number then
			beam.Attachment0 = attachment(root, 0)
			beam.Attachment1 = attachment(plate, 1)
			beam.Enabled = true
		else
			beam.Enabled = false
		end
	end
	Hud.update(dt, goal)
	Guests.update(dt, (Workspace.CurrentCamera :: Camera).CFrame.Position)
	Machines.update(dt)
end)
