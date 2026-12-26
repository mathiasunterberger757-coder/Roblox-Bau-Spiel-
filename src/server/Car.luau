--!strict
-- Fahrbare Autos. Geparkt ist ein Auto verankert, beim Einsteigen löst der Server es
-- und der Fahrer steuert es selbst (src/client/Cars.luau). Vorne ist -z.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local Car = {}

export type Car = { model: Model, root: Part, seat: VehicleSeat }

type Look = { paint: Color3, trim: Color3, seat: Color3, spoiler: boolean, glow: Color3? }
local LEATHER = { Material = Enum.Material.Leather }
local LOOKS: { [string]: Look } = {
	car = { paint = Color3.fromRGB(64, 176, 214), trim = Theme.white, seat = Color3.fromRGB(150, 96, 60), spoiler = false },
	car2 = { paint = Color3.fromRGB(206, 28, 48), trim = Theme.black, seat = Theme.black, spoiler = true },
	car3 = { paint = Theme.gold, trim = Theme.black, seat = Theme.white, spoiler = true, glow = Theme.pink },
}

local function seat(class: string, m: Model, cf: CFrame, color: Color3, name: string): Seat | VehicleSeat
	local s = Instance.new(class) :: any
	s.Name = name
	s.Size = Vector3.new(1.9, 0.5, 1.9)
	s.CFrame = cf
	s.Color = color
	s.Material = Enum.Material.Leather
	s.CanTouch = false -- hinsetzen nur über den Knopf
	s.Parent = m
	return s
end

local function body(m: Model, cf: CFrame, look: Look)
	local paint = Kit.with(Kit.Metal, { Reflectance = 0.18 })
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	Kit.rounded(m, at(0, 1.35, 0), Vector3.new(5.6, 0.7, 13), 1, look.trim, Kit.Metal)
	Kit.rounded(m, at(0, 2, -4.1), Vector3.new(5.8, 0.9, 4.9), 1.2, look.paint, paint)
	Kit.wedge(m, at(0, 2.65, -3.9), Vector3.new(4.4, 0.45, 4), look.paint, paint)
	Kit.rounded(m, at(0, 2.15, 4.4), Vector3.new(5.8, 1.2, 4.2), 1.2, look.paint, paint)
	for _, side in { -1, 1 } do
		Kit.box(m, at(side * 2.65, 2.15, 0.4), Vector3.new(0.5, 1.2, 5.4), look.paint, paint) -- Tür
		Kit.box(m, at(side * 2.93, 2.2, -0.6), Vector3.new(0.08, 0.14, 0.8), Theme.silver, Kit.Metal)
		Kit.box(m, at(side * 2.95, 1.5, 0), Vector3.new(0.1, 0.16, 8), Theme.gold, Kit.Metal)
		Kit.box(m, at(side * 3.1, 3.1, -1.8), Vector3.new(0.7, 0.45, 0.35), look.paint, paint) -- Spiegel
		for _, z in { -4.2, 4.2 } do
			local turn = CFrame.Angles(0, math.pi / 2, 0)
			Kit.disc(m, at(side * 2.6, 1.1, z) * turn, 1, 2.5, Color3.fromRGB(20, 20, 24))
			Kit.disc(m, at(side * 3.05, 1.1, z) * turn, 0.14, 1.7, Theme.silver, Kit.Metal)
			Kit.disc(m, at(side * 3.12, 1.1, z) * turn, 0.1, 0.5, look.paint, Kit.Metal)
			for i = 0, 4 do -- Speichen
				Kit.box(m, at(side * 3.12, 1.1, z) * CFrame.Angles(i * math.pi * 2 / 5, 0, 0) * CFrame.new(0, 0.42, 0), Vector3.new(0.08, 0.8, 0.2), Theme.black, Kit.Metal)
			end
		end
		local front = Kit.ball(m, at(side * 1.9, 2.05, -6.2), 0.95, Theme.warm, Kit.Neon)
		local beam = Instance.new("SpotLight")
		beam.Face = Enum.NormalId.Front
		beam.Color = Theme.lamp
		beam.Range = 45
		beam.Angle = 55
		beam.Brightness = 1.4
		beam.Parent = front
		Kit.box(m, at(side * 1.8, 2.3, 6.5), Vector3.new(1.4, 0.35, 0.15), Color3.fromRGB(255, 50, 50), Kit.Neon)
		Kit.disc(m, at(side * 1.3, 1.2, 6.5), 0.3, 0.55, Theme.silver, Kit.Metal) -- Auspuff
		Kit.box(m, at(side * 1.2, 3.3, 1.75) * CFrame.Angles(0.15, 0, 0), Vector3.new(1.8, 2.1, 0.45), look.seat, LEATHER)
	end
	Kit.box(m, at(0, 1.9, -6.35), Vector3.new(2.6, 0.45, 0.2), Theme.black, Kit.Metal)
	Kit.box(m, at(0, 1.6, 0.4), Vector3.new(4.8, 0.3, 5), look.seat, LEATHER)
	Kit.box(m, at(0, 2.5, -1.7), Vector3.new(4.8, 0.7, 0.7), look.trim)
	Kit.disc(m, at(-1.2, 2.9, -1.15) * CFrame.Angles(-0.4, 0, 0), 0.14, 1.2, Theme.black)
	Kit.box(m, at(0, 3.35, -1.95) * CFrame.Angles(0.5, 0, 0), Vector3.new(4.9, 1.6, 0.12), Color3.fromRGB(170, 215, 240), { Material = Enum.Material.Glass, Transparency = 0.55 })
	Kit.box(m, at(0, 4.05, -1.55), Vector3.new(5, 0.14, 0.2), Theme.silver, Kit.Metal)
	if look.spoiler then
		for _, x in { -1.9, 1.9 } do
			Kit.box(m, at(x, 3.2, 5.7), Vector3.new(0.25, 1.1, 0.7), look.trim)
		end
		Kit.box(m, at(0, 3.8, 5.8) * CFrame.Angles(-0.1, 0, 0), Vector3.new(5.6, 0.2, 1.3), look.paint, paint)
		for _, x in { -0.7, 0.7 } do
			Kit.box(m, at(x, 2.68, 4.4), Vector3.new(0.6, 0.18, 4), look.trim)
		end
	end
	if look.glow then
		local strip = Kit.box(m, at(0, 0.95, 0), Vector3.new(4.4, 0.12, 9), look.glow, Kit.Neon)
		Kit.light(strip, look.glow, 12, 1.2)
	end
end

local function prompt(parent: Instance, name: string, action: string, title: string): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = action
	p.ObjectText = title
	p.HoldDuration = 0.2
	p.MaxActivationDistance = 11
	p.RequiresLineOfSight = false
	local anchor = Instance.new("Attachment") -- über dem Sitz, damit das Schild gut zu sehen ist
	anchor.CFrame = CFrame.new(0, 2.5, 0)
	anchor.Parent = parent
	p.Parent = anchor
	return p
end

-- Entscheidet, ob ein Spieler sich setzen kann, und tut es
local function sitDown(player: Player, target: Seat | VehicleSeat): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or humanoid.Sit or target.Occupant then
		return false
	end
	target:Sit(humanoid)
	return true
end

-- `cf`: Mitte des Autos auf dem Boden
function Car.build(id: string, owner: Player, cf: CFrame): Car
	local info = Config.Cars[id]
	local m = Kit.model("Auto")
	body(m, cf, LOOKS[id])
	for _, part in m:GetDescendants() do
		if part:IsA("BasePart") then
			part.Massless = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end
	end

	local slide = PhysicalProperties.new(1, 0, 0, 100, 1)
	local hidden = { Transparency = 1, CustomPhysicalProperties = slide }
	local root = Kit.box(m, cf * CFrame.new(0, 2, 0), Vector3.new(5.6, 1.2, 12.6), Theme.black, Kit.with(hidden, { Name = "Fahrwerk" }))
	-- reibungslose Kugeln statt Rädern: gleiten über Bordsteine
	for _, x in { -2.2, 2.2 } do
		for _, z in { -4.6, 4.6 } do
			Kit.ball(m, cf * CFrame.new(x, 1.1, z), 2.2, Theme.black, hidden)
		end
	end
	local driver = seat("VehicleSeat", m, cf * CFrame.new(-1.2, 2, 0.6), LOOKS[id].seat, "Fahrersitz") :: VehicleSeat
	driver.HeadsUpDisplay = false
	local passenger = seat("Seat", m, cf * CFrame.new(1.2, 2, 0.6), LOOKS[id].seat, "Beifahrersitz") :: Seat

	for _, part in m:GetDescendants() do
		if part:IsA("BasePart") and part ~= root then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
		end
	end

	local center = Instance.new("Attachment")
	center.Name = "Mitte"
	center.Parent = root
	local drive = Instance.new("LinearVelocity")
	drive.Name = "Antrieb"
	drive.Attachment0 = center
	drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	drive.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	drive.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	drive.MaxForce = 60000
	drive.Parent = root
	local steer = Instance.new("AlignOrientation")
	steer.Name = "Lenkung"
	steer.Mode = Enum.OrientationAlignmentMode.OneAttachment
	steer.Attachment0 = center
	steer.MaxTorque = 1e7
	steer.Responsiveness = 60
	steer.CFrame = cf.Rotation
	steer.Parent = root

	local enter = prompt(driver, "Einsteigen", "Einsteigen", info.name)
	enter.Triggered:Connect(function(player)
		if player == owner and root.Anchored then
			local _, yaw = root.CFrame:ToOrientation()
			steer.CFrame = CFrame.Angles(0, yaw, 0)
			root.Anchored = false
			if not sitDown(player, driver) then
				root.Anchored = true
			end
		end
	end)
	local ride = prompt(passenger, "Mitfahren", "Mitfahren", info.name)
	ride.Triggered:Connect(function(player)
		if player ~= owner then
			sitDown(player, passenger)
		end
	end)
	driver:GetPropertyChangedSignal("Occupant"):Connect(function()
		enter.Enabled = driver.Occupant == nil
		if not driver.Occupant then
			root.Anchored = true -- ausgestiegen: Auto bleibt genau hier stehen
		end
	end)
	passenger:GetPropertyChangedSignal("Occupant"):Connect(function()
		ride.Enabled = passenger.Occupant == nil
	end)
	m:SetAttribute("Tempo", info.speed)
	m.PrimaryPart = root
	return { model = m, root = root, seat = driver }
end

return Car
