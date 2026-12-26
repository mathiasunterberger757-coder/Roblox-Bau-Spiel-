--!strict
-- Zeichnet die Gäste. Der Server kennt nur Wege, hier wird daraus eine laufende Figur.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Figure = require(Shared.Figure)
local GuestPath = require(Shared.GuestPath)
local Theme = require(Shared.Theme)

local NEAR, FAR = 110, 230 -- darüber seltener bewegen bzw. ausblenden

local Guests = {}

type View = {
	model: Model,
	rig: Figure.Rig,
	seat: number, -- 0 steht, 1 sitzt
	skipped: number,
	move: GuestPath.Move,
	phase: number,
	facing: Vector3,
	connection: RBXScriptConnection,
}

local views: { [Instance]: View } = {}

local SKIN = { Color3.fromRGB(240, 200, 168), Color3.fromRGB(206, 152, 112), Color3.fromRGB(140, 92, 64), Color3.fromRGB(94, 62, 46) }
local TOPS = {
	Color3.fromRGB(176, 40, 62), Color3.fromRGB(38, 84, 160), Color3.fromRGB(40, 128, 96),
	Color3.fromRGB(222, 170, 70), Color3.fromRGB(122, 66, 170), Color3.fromRGB(236, 232, 226), Color3.fromRGB(40, 40, 54),
}
local BOTTOMS = { Color3.fromRGB(36, 36, 48), Color3.fromRGB(52, 62, 92), Color3.fromRGB(92, 74, 60) }
local HAIR = { Color3.fromRGB(44, 30, 26), Color3.fromRGB(136, 84, 44), Color3.fromRGB(222, 184, 104), Color3.fromRGB(26, 24, 30), Color3.fromRGB(150, 56, 34) }

local function build(look: number, vip: boolean): (Model, Figure.Rig)
	local model = Instance.new("Model")
	model.Name = "Gastfigur"
	return model, Figure.build(model, {
		skin = SKIN[look * 7 % #SKIN + 1],
		top = if vip then Theme.night else TOPS[look * 5 % #TOPS + 1],
		bottom = if vip then Theme.night else BOTTOMS[look % #BOTTOMS + 1],
		hair = HAIR[look * 3 % #HAIR + 1],
		hairStyle = if vip then 4 elseif look % 5 == 0 then 5 else look % 3 + 1,
		suit = vip,
		glow = vip,
	})
end

local function add(node: Instance)
	local way = node:GetAttribute("Weg")
	if views[node] or type(way) ~= "string" then
		return
	end
	local model, rig = build(node:GetAttribute("Aussehen") :: number? or 1, node:GetAttribute("Vip") == true)
	local view: View
	view = {
		model = model,
		rig = rig,
		seat = 0,
		skipped = 0,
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
	local function watchArcade(arcade: Instance)
		if not arcade:IsA("Folder") or not arcade.Name:match("^Arcade_") then
			return
		end
		local folder = arcade:WaitForChild("Gaeste", 30)
		if not folder then
			return
		end
		folder.ChildAdded:Connect(add)
		folder.ChildRemoved:Connect(remove)
		arcade.Destroying:Connect(function()
			for node in table.clone(views) do
				if node:IsDescendantOf(arcade) then
					remove(node)
				end
			end
		end)
		for _, node in folder:GetChildren() do
			add(node)
		end
	end
	Workspace.ChildAdded:Connect(watchArcade)
	for _, child in Workspace:GetChildren() do
		task.spawn(watchArcade, child)
	end
end

function Guests.update(dt: number, cameraPosition: Vector3)
	local now = Workspace:GetServerTimeNow()
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for _, view in views do
		local position, target, walking = GuestPath.sample(view.move, now)
		local distance = (position - cameraPosition).Magnitude
		local visible = distance < FAR
		if visible ~= (view.model.Parent ~= nil) then
			view.model.Parent = if visible then Workspace else nil
		end
		view.skipped += dt
		if not visible or (distance > NEAR and view.skipped < 0.1) then
			continue
		end
		local step = view.skipped
		view.skipped = 0

		local direction = (target - position) * Vector3.new(1, 0, 1)
		if direction.Magnitude > 0.1 then
			view.facing = view.facing:Lerp(direction.Unit, math.min(1, step * 10))
			if view.facing.Magnitude < 0.05 then
				view.facing = direction.Unit
			end
		end
		local floating = walking and direction.Magnitude <= 0.1 -- schwebt im Lift
		view.phase += step * 10
		view.seat += ((if view.move.sit and not walking then 1 else 0) - view.seat) * math.min(1, step * 8)
		local seat = view.seat
		local angles: { number }
		local lift = 0
		if walking and not floating then
			local swing = math.sin(view.phase) * 0.65
			angles = { swing, -swing, -swing * 0.8, swing * 0.8 }
			lift = math.abs(math.cos(view.phase)) * 0.14
		elseif floating then
			angles = { 0.12, -0.12, 0.35, 0.35 }
		else
			local busy = math.sin(view.phase * 0.35)
			local groove = math.sin(view.phase * 0.7) * (1 - seat) -- im Stehen wippen
			angles = { seat * 1.45 + groove * 0.28, seat * 1.45 - groove * 0.28, 0.75 + busy * 0.12 + groove * 0.3, 1.05 + busy * 0.35 - groove * 0.3 }
			lift = seat * 0.75 + math.abs(groove) * 0.22 + math.sin(view.phase * 0.2) * 0.03
		end
		local root = CFrame.lookAt(position, position + view.facing) + Vector3.new(0, lift, 0)
		Figure.pose(view.rig, root, angles, frames)
		table.move(view.rig.parts, 1, #view.rig.parts, #parts + 1, parts)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

return Guests
