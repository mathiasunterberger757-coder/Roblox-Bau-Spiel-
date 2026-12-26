--!strict
-- Zeichnet die Gäste. Der Server kennt nur Wege, hier wird daraus eine laufende Figur.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuestPath = require(ReplicatedStorage:WaitForChild("Shared").GuestPath)

local Guests = {}

type View = {
	model: Model,
	parts: { BasePart },
	move: GuestPath.Move,
	phase: number,
	facing: Vector3,
	connection: RBXScriptConnection,
}

local views: { [Instance]: View } = {}

local SKIN = { Color3.fromRGB(240, 200, 168), Color3.fromRGB(206, 152, 112), Color3.fromRGB(140, 92, 64), Color3.fromRGB(94, 62, 46) }
local SHIRT = {
	Color3.fromRGB(230, 80, 90), Color3.fromRGB(70, 140, 220), Color3.fromRGB(90, 190, 120),
	Color3.fromRGB(245, 180, 70), Color3.fromRGB(160, 100, 210), Color3.fromRGB(240, 240, 240),
}
local HAIR = { Color3.fromRGB(50, 36, 30), Color3.fromRGB(150, 96, 50), Color3.fromRGB(226, 190, 110), Color3.fromRGB(30, 30, 36) }
local GOLD = Color3.fromRGB(250, 200, 80)
local DARK = Color3.fromRGB(44, 44, 60)

-- Größe, Versatz zur Körpermitte, Schwungrichtung, Drehpunkt-Höhe
local BODY = {
	{ size = Vector3.new(1.8, 2, 1), offset = Vector3.new(0, 3, 0), swing = 0, pivot = 0 },
	{ size = Vector3.new(1.3, 1.3, 1.3), offset = Vector3.new(0, 4.65, 0), swing = 0, pivot = 0 },
	{ size = Vector3.new(1.45, 0.5, 1.45), offset = Vector3.new(0, 5.4, 0.05), swing = 0, pivot = 0 },
	{ size = Vector3.new(0.8, 2, 0.9), offset = Vector3.new(-0.45, 1, 0), swing = 1, pivot = 1 },
	{ size = Vector3.new(0.8, 2, 0.9), offset = Vector3.new(0.45, 1, 0), swing = -1, pivot = 1 },
	{ size = Vector3.new(0.7, 1.9, 0.8), offset = Vector3.new(-1.3, 3, 0), swing = -1, pivot = 0.9 },
	{ size = Vector3.new(0.7, 1.9, 0.8), offset = Vector3.new(1.3, 3, 0), swing = 1, pivot = 0.9 },
}

local function build(look: number, vip: boolean): (Model, { BasePart })
	local model = Instance.new("Model")
	model.Name = "Gastfigur"
	local skin = SKIN[look * 7 % #SKIN + 1]
	local shirt = if vip then DARK else SHIRT[look * 5 % #SHIRT + 1]
	local colors = { shirt, skin, if vip then GOLD else HAIR[look * 3 % #HAIR + 1], DARK, DARK, shirt, shirt }
	local parts = {}
	for i, info in BODY do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Material = if vip and i == 3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Size = info.size
		part.Color = colors[i]
		part.Parent = model
		parts[i] = part
	end
	return model, parts
end

local function add(node: Instance)
	local way = node:GetAttribute("Weg")
	if views[node] or type(way) ~= "string" then
		return
	end
	local model, parts = build(node:GetAttribute("Aussehen") :: number? or 1, node:GetAttribute("Vip") == true)
	local view: View
	view = {
		model = model,
		parts = parts,
		move = GuestPath.decode(way),
		phase = 0,
		facing = Vector3.new(0, 0, -1),
		connection = node:GetAttributeChangedSignal("Weg"):Connect(function()
			view.move = GuestPath.decode(node:GetAttribute("Weg") :: string)
		end),
	}
	views[node] = view
	model.Parent = Workspace
end

local function remove(node: Instance)
	local view = views[node]
	if view then
		view.connection:Disconnect()
		view.model:Destroy()
		views[node] = nil
	end
end

function Guests.start()
	local function watchCasino(casino: Instance)
		if not casino:IsA("Folder") or not casino.Name:match("^Casino_") then
			return
		end
		local folder = casino:WaitForChild("Gaeste", 30)
		if not folder then
			return
		end
		folder.ChildAdded:Connect(add)
		folder.ChildRemoved:Connect(remove)
		casino.Destroying:Connect(function()
			for node in table.clone(views) do
				if node:IsDescendantOf(casino) then
					remove(node)
				end
			end
		end)
		for _, node in folder:GetChildren() do
			add(node)
		end
	end
	Workspace.ChildAdded:Connect(watchCasino)
	for _, child in Workspace:GetChildren() do
		task.spawn(watchCasino, child)
	end
end

function Guests.update(dt: number, cameraPosition: Vector3)
	local now = Workspace:GetServerTimeNow()
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for _, view in views do
		local position, target, walking = GuestPath.sample(view.move, now)
		if (position - cameraPosition).Magnitude < 260 then
			local direction = (target - position) * Vector3.new(1, 0, 1)
			if direction.Magnitude > 0.1 then
				view.facing = view.facing:Lerp(direction.Unit, math.min(1, dt * 10))
				if view.facing.Magnitude < 0.05 then
					view.facing = direction.Unit
				end
			end
			view.phase += dt * 9
			local swing = if walking then math.sin(view.phase) * 0.6 else 0
			local bob = if walking then math.abs(math.cos(view.phase)) * 0.15 else math.sin(view.phase * 0.3) * 0.04
			local root = CFrame.lookAt(position, position + view.facing) + Vector3.new(0, bob, 0)
			for i, info in BODY do
				local angle = swing * info.swing
				if not walking and i == 7 then
					angle = 0.9 + math.sin(view.phase * 0.6) * 0.25 -- Arm am Gerät
				end
				table.insert(parts, view.parts[i])
				table.insert(frames, root * CFrame.new(info.offset + Vector3.new(0, info.pivot, 0)) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, -info.pivot, 0))
			end
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

return Guests
