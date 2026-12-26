--!strict
-- Bewegung an Geräten, an denen gerade Gäste stehen. Reine Dekoration ohne Ergebnis:
-- Es gibt keine Gewinne, kein Zufall und nichts, was Spieler bedienen können.
local Workspace = game:GetService("Workspace")

local Machines = {}

type Machine = { model: Model, reels: { BasePart }, wheel: { [BasePart]: CFrame }, center: BasePart?, flat: boolean, angle: number }

local machines: { [Instance]: Machine } = {}
local COLORS = {
	Color3.fromRGB(240, 190, 70), Color3.fromRGB(255, 70, 170), Color3.fromRGB(70, 220, 255),
	Color3.fromRGB(70, 220, 120), Color3.fromRGB(255, 120, 70),
}
local clock = 0
local lastFlash = 0

local function add(instance: Instance)
	if not instance:IsA("Model") or instance.Name ~= "Geraet" or machines[instance] then
		return
	end
	local machine: Machine = { model = instance, reels = {}, wheel = {}, center = nil, flat = instance:GetAttribute("Art") == "roulette", angle = 0 }
	for _, part in instance:GetChildren() do
		if part:IsA("BasePart") then
			if part.Name == "Walze" then
				table.insert(machine.reels, part)
			elseif part.Name == "RadMitte" then
				machine.center = part
			end
		end
	end
	local center = machine.center
	if center then
		for _, part in instance:GetChildren() do
			if part:IsA("BasePart") and part.Name == "Rad" then
				machine.wheel[part] = CFrame.new(center.CFrame.Position):ToObjectSpace(part.CFrame)
			end
		end
	end
	if #machine.reels > 0 or center then
		machines[instance] = machine
	end
end

function Machines.start()
	local function watch(casino: Instance)
		if casino:IsA("Folder") and casino.Name:match("^Casino_") then
			-- eine Runde warten, bis alle Teile des Modells angekommen sind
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

function Machines.update(dt: number)
	clock += dt
	local flash = clock - lastFlash > 0.12
	if flash then
		lastFlash = clock
	end
	for instance, machine in machines do
		if not instance.Parent then
			machines[instance] = nil
			continue
		end
		if (instance:GetAttribute("Belegt") :: number? or 0) <= 0 then
			continue
		end
		if flash then
			for i, reel in machine.reels do
				reel.Color = COLORS[(math.floor(clock / 0.12) + i * 2) % #COLORS + 1]
			end
		end
		local center = machine.center
		if center then
			machine.angle += dt * 2.5
			-- Roulette dreht um die Hochachse, das Glücksrad um seine Blickrichtung
			local axis = if machine.flat then Vector3.yAxis else (instance:FindFirstChild("Anker") :: BasePart).CFrame.LookVector
			local spin = CFrame.new(center.CFrame.Position) * CFrame.fromAxisAngle(axis, machine.angle)
			for part, offset in machine.wheel do
				part.CFrame = spin * offset
			end
		end
	end
end

return Machines
