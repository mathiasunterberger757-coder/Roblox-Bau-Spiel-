--!strict
-- Bewegung an Geräten, an denen gerade Gäste spielen, und Lauflichter.
local Workspace = game:GetService("Workspace")

local Machines = {}

type Machine = {
	sprites: { { label: TextLabel, home: UDim2, reach: number, pace: number } },
	tiles: { [BasePart]: Color3 },
	puck: BasePart?,
	puckHome: CFrame,
	bulbs: { BasePart },
	wheel: { [BasePart]: CFrame },
	center: CFrame?,
	position: Vector3,
	angle: number,
	near: boolean,
	outline: Highlight?,
}

local machines: { [Instance]: Machine } = {}
local BRIGHT, DIM = Color3.fromRGB(255, 226, 160), Color3.fromRGB(120, 74, 36)
local TILE_OFF = Color3.fromRGB(46, 44, 70)
local RANGE = 190
local OUTLINE_RANGE = 75 -- Roblox zeichnet nur eine begrenzte Zahl Konturen
local tick = 0
local clock = 0

local function add(instance: Instance)
	if not instance:IsA("Model") or machines[instance] then
		return
	end
	local machine: Machine = { sprites = {}, tiles = {}, puck = nil, puckHome = CFrame.identity, bulbs = {}, wheel = {}, center = nil, position = Vector3.zero, angle = 0, near = false }
	local spinning: { BasePart } = {}
	local first: BasePart? = nil
	for _, item in instance:GetDescendants() do
		if item:IsA("TextLabel") and item.Name == "Figur" then
			table.insert(machine.sprites, { label = item, home = item.Position, reach = item:GetAttribute("Weite") :: number? or 0.1, pace = item:GetAttribute("Tempo") :: number? or 2 })
		elseif item:IsA("BasePart") then
			first = first or item
			if item.Name == "Birne" then
				table.insert(machine.bulbs, item)
			elseif item.Name == "Kachel" then
				machine.tiles[item] = item.Color
			elseif item.Name == "Puck" then
				machine.puck, machine.puckHome = item, item.CFrame
			elseif item.Name == "Rad" then
				table.insert(spinning, item)
			elseif item.Name == "RadMitte" then
				machine.center = CFrame.new(item.CFrame.Position)
			end
		end
	end
	if not first or (#machine.sprites == 0 and not machine.puck and #machine.bulbs == 0 and #spinning == 0) then
		return
	end
	machine.position = first.CFrame.Position
	local center = machine.center
	if center then
		for _, part in spinning do
			machine.wheel[part] = center:ToObjectSpace(part.CFrame)
		end
	end
	if instance:GetAttribute("Art") then
		-- dünne dunkle Kontur, damit sich die Geräte klar abheben
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = Color3.fromRGB(8, 8, 26)
		outline.OutlineTransparency = 0.1
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Enabled = false
		outline.Parent = instance
		machine.outline = outline
	end
	machines[instance] = machine
end

function Machines.start()
	local function watch(arcade: Instance)
		if arcade:IsA("Folder") and arcade.Name:match("^Arcade_") then
			-- kurz warten, bis alle Teile des Modells angekommen sind
			arcade.ChildAdded:Connect(function(child)
				task.wait(0.5)
				if child.Parent then
					add(child)
				end
			end)
			task.wait(0.5)
			for _, child in arcade:GetChildren() do
				add(child)
			end
		end
	end
	Workspace.ChildAdded:Connect(watch)
	for _, child in Workspace:GetChildren() do
		task.spawn(watch, child)
	end
end

function Machines.update(dt: number, cameraPosition: Vector3)
	clock += dt
	local flash = clock > 0.14
	if flash then
		clock = 0
		tick += 1
	end
	for instance, machine in machines do
		if not instance.Parent then
			machines[instance] = nil
			continue
		end
		if flash then
			local distance = (machine.position - cameraPosition).Magnitude
			machine.near = distance < RANGE
			local outline = machine.outline
			if outline then
				outline.Enabled = distance < OUTLINE_RANGE
			end
		end
		if not machine.near then
			continue
		end
		local busy = (instance:GetAttribute("Belegt") :: number? or 0) > 0
		if flash then
			if tick % 2 == 0 then
				for i, bulb in machine.bulbs do
					bulb.Color = if (i + tick / 2) % 3 == 0 then DIM else BRIGHT
				end
			end
			if tick % 3 == 0 then
				local lit = 0
				for part, color in machine.tiles do
					lit += 1
					part.Color = if not busy or (lit + tick) % 4 < 2 then color else TILE_OFF
				end
			end
		end
		if busy then
			machine.angle += dt
			local t = machine.angle
			for i, sprite in machine.sprites do
				local home = sprite.home
				sprite.label.Position = UDim2.fromScale(home.X.Scale + math.sin(t * sprite.pace + i) * sprite.reach, home.Y.Scale + math.sin(t * sprite.pace * 1.7 + i * 2) * 0.05)
			end
			local puck = machine.puck
			if puck then
				-- Dreieckswelle: der Puck prallt an den Banden ab
				local x = math.abs((t * 0.9) % 2 - 1) * 2 - 1
				local z = math.abs((t * 1.37) % 2 - 1) * 2 - 1
				puck.CFrame = machine.puckHome * CFrame.new(0, x * 5 + 1.2, z * 2.1 - 0.3) -- der liegende Zylinder ist gedreht, y zeigt längs
			end
		end
		local center = machine.center
		if busy and center then
			local spin = center * CFrame.Angles(0, machine.angle * 1.4, 0)
			for part, offset in machine.wheel do
				part.CFrame = spin * offset
			end
		end
	end
end

return Machines
