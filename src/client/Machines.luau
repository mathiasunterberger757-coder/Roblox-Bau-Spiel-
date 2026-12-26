--!strict
-- Bewegung an Geräten, an denen gerade Gäste sitzen, und Lauflichter.
-- Reine Dekoration ohne Ergebnis: keine Gewinne und nichts, was Spieler bedienen können.
local Workspace = game:GetService("Workspace")

local Machines = {}

type Machine = {
	symbols: { TextLabel },
	bulbs: { BasePart },
	wheel: { [BasePart]: CFrame },
	center: CFrame?,
	axis: Vector3,
	position: Vector3,
	angle: number,
	near: boolean,
}

local machines: { [Instance]: Machine } = {}
local SYMBOLS = { "🍒", "🔔", "🍋", "💎", "⭐", "🍇", "🍀" }
local BRIGHT, DIM = Color3.fromRGB(255, 226, 160), Color3.fromRGB(120, 74, 36)
local RANGE = 190
local tick = 0
local clock = 0

local function add(instance: Instance)
	if not instance:IsA("Model") or machines[instance] then
		return
	end
	local machine: Machine = { symbols = {}, bulbs = {}, wheel = {}, center = nil, axis = Vector3.yAxis, position = Vector3.zero, angle = 0, near = false }
	local spinning: { BasePart } = {}
	local first: BasePart? = nil
	for _, item in instance:GetDescendants() do
		if item:IsA("TextLabel") and item.Name == "Symbol" then
			table.insert(machine.symbols, item)
		elseif item:IsA("BasePart") then
			first = first or item
			if item.Name == "Birne" then
				table.insert(machine.bulbs, item)
			elseif item.Name == "Rad" then
				table.insert(spinning, item)
			elseif item.Name == "RadMitte" then
				machine.center = CFrame.new(item.CFrame.Position)
			end
		end
	end
	if not first or (#machine.symbols == 0 and #machine.bulbs == 0 and #spinning == 0) then
		return
	end
	machine.position = first.CFrame.Position
	local center = machine.center
	if center then
		for _, part in spinning do
			machine.wheel[part] = center:ToObjectSpace(part.CFrame)
		end
		local anchor = instance:FindFirstChild("Anker")
		if instance:GetAttribute("Art") == "wheel" and anchor and anchor:IsA("BasePart") then
			machine.axis = anchor.CFrame.LookVector
		end
	end
	machines[instance] = machine
end

function Machines.start()
	local function watch(casino: Instance)
		if casino:IsA("Folder") and casino.Name:match("^Casino_") then
			-- kurz warten, bis alle Teile des Modells angekommen sind
			casino.ChildAdded:Connect(function(child)
				task.wait(0.5)
				if child.Parent then
					add(child)
				end
			end)
			task.wait(0.5)
			for _, child in casino:GetChildren() do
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
			machine.near = (machine.position - cameraPosition).Magnitude < RANGE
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
			if busy then
				for i, label in machine.symbols do
					label.Text = SYMBOLS[(tick * (i + 1) + i * 3) % #SYMBOLS + 1]
				end
			end
		end
		local center = machine.center
		if busy and center then
			machine.angle += dt * 2.2
			local spin = center * CFrame.fromAxisAngle(machine.axis, machine.angle)
			for part, offset in machine.wheel do
				part.CFrame = spin * offset
			end
		end
	end
end

return Machines
