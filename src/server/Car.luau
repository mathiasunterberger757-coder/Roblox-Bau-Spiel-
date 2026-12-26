--!strict
-- Fahrbare Autos. Geparkt ist ein Auto verankert, beim Einsteigen löst der Server es
-- und der Fahrer steuert es selbst (src/client/Cars.luau). Vorne ist -z.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local Car = {}

export type Car = { model: Model, root: Part, seat: VehicleSeat }

type Look = { paint: Color3, trim: Color3, seat: Color3, spoiler: boolean, modern: boolean, glow: Color3? }
local LOOKS: { [string]: Look } = {
	car = { paint = Color3.fromRGB(28, 82, 190), trim = Theme.black, seat = Color3.fromRGB(150, 96, 60), spoiler = false, modern = false },
	car2 = { paint = Color3.fromRGB(206, 28, 48), trim = Theme.black, seat = Theme.black, spoiler = true, modern = true },
	car3 = { paint = Theme.gold, trim = Theme.black, seat = Theme.white, spoiler = true, modern = true, glow = Theme.pink },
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

-- Sportliche Limousine mit langer Haube und Doppelgrill, vorne klassisch oder modern. Bewusst ohne Marke und Logo.
local function body(m: Model, cf: CFrame, look: Look)
	local paint = Kit.with(Kit.Metal, { Reflectance = 0.18 })
	local glass = { Material = Enum.Material.Glass, Color = Color3.fromRGB(40, 52, 70), Transparency = 0.45, Reflectance = 0.15 }
	local dark = look.paint:Lerp(Theme.black, 0.35)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	-- schräger Balken zwischen zwei Punkten, für Säulen und Kanten
	local function beam(a: Vector3, b: Vector3, thickness: number, color: Color3)
		local from, to = cf * a, cf * b
		Kit.box(m, CFrame.lookAt((from + to) / 2, to), Vector3.new(thickness, thickness, (to - from).Magnitude + thickness * 0.5), color, paint)
	end

	Kit.rounded(m, at(0, 1.05, 0), Vector3.new(6, 0.5, 15.2), 1.2, look.trim)
	Kit.rounded(m, at(0, 2.1, 0), Vector3.new(6, 1.7, 15), 1.2, look.paint, paint)
	-- Haube mit zwei Kanten und Kofferraum
	Kit.wedge(m, at(0, 3.13, -4.7), Vector3.new(5.2, 0.4, 4.6), look.paint, paint)
	for _, x in { -1.3, 1.3 } do
		Kit.wedge(m, at(x, 3.24, -4.7), Vector3.new(0.28, 0.42, 4.5), look.paint, paint)
	end
	Kit.box(m, at(0, 3.05, 5.9), Vector3.new(5.2, 0.3, 2.5), look.paint, paint)
	Kit.box(m, at(0, 3.26, 7.1) * CFrame.Angles(-0.15, 0, 0), Vector3.new(5, 0.16, 0.7), look.trim)

	-- Dachaufbau
	Kit.rounded(m, at(0, 5.35, 1.1), Vector3.new(4.7, 0.22, 3.6), 0.5, look.paint, paint)
	Kit.box(m, at(0, 5.44, 1), Vector3.new(3, 0.1, 2.4), Theme.black, { Reflectance = 0.15 })
	Kit.box(m, at(0, 4.2, -1.7) * CFrame.Angles(0.76, 0, 0), Vector3.new(4.6, 2.9, 0.1), Theme.black, glass)
	Kit.box(m, at(0, 4.2, 3.95) * CFrame.Angles(-0.78, 0, 0), Vector3.new(4.5, 2.95, 0.1), Theme.black, glass)
	Kit.wedge(m, at(0, 5.6, 2.6) * CFrame.Angles(0, 0, 0), Vector3.new(0.12, 0.45, 0.8), look.trim) -- Antenne
	for _, side in { -1, 1 } do
		local x = side * 2.4
		Kit.box(m, at(x, 4.15, 1.1), Vector3.new(0.1, 2.2, 3.5), Theme.black, glass)
		Kit.wedge(m, at(x, 4.15, -1.6), Vector3.new(0.1, 2.2, 1.9), Theme.black, glass)
		Kit.wedge(m, at(x, 4.15, 3.85) * CFrame.Angles(0, math.pi, 0), Vector3.new(0.1, 2.2, 2), Theme.black, glass)
		beam(Vector3.new(x, 3.05, -2.7), Vector3.new(x, 5.3, -0.6), 0.2, look.paint)
		beam(Vector3.new(x, 5.3, 2.8), Vector3.new(x, 3.05, 5), 0.34, look.paint)
		beam(Vector3.new(x, 5.3, -0.6), Vector3.new(x, 5.3, 2.8), 0.2, look.paint)
		Kit.box(m, at(side * 2.46, 4.15, 1.35), Vector3.new(0.1, 2.2, 0.22), Theme.black)
		Kit.box(m, at(side * 2.5, 3.08, 1.1), Vector3.new(0.14, 0.1, 7.4), Theme.silver, Kit.Metal)
		-- Tür, Griffe, Zierkante, Schweller, Spiegel
		Kit.box(m, at(side * 3.01, 2.68, 0.3), Vector3.new(0.05, 0.08, 9.6), dark, paint)
		for _, z in { -2.1, 1.35 } do
			Kit.box(m, at(side * 3.01, 2.2, z), Vector3.new(0.04, 1.4, 0.06), Theme.black)
			Kit.box(m, at(side * 3.04, 2.86, z + 2.5), Vector3.new(0.08, 0.13, 0.75), Theme.silver, Kit.Metal)
		end
		Kit.box(m, at(side * 3, 1.15, 0), Vector3.new(0.3, 0.3, 6.6), look.trim)
		Kit.box(m, at(side * 2.95, 3.35, -1.75), Vector3.new(0.85, 0.5, 0.45), look.paint, paint)
		-- Räder im dunklen Radkasten
		for _, z in { -4.7, 4.7 } do
			local turn = CFrame.Angles(0, math.pi / 2, 0)
			Kit.disc(m, at(side * 2.62, 1.5, z) * turn, 0.82, 3.3, Theme.black)
			Kit.disc(m, at(side * 2.65, 1.4, z) * turn, 1, 2.8, Color3.fromRGB(20, 20, 24))
			Kit.disc(m, at(side * 3.12, 1.4, z) * turn, 0.1, 2.1, Color3.fromRGB(58, 60, 70), Kit.Metal)
			Kit.disc(m, at(side * 3.2, 1.4, z) * turn, 0.1, 0.45, Theme.silver, Kit.Metal)
			for i = 0, 4 do -- Doppelspeichen
				for _, lean in { -0.13, 0.13 } do
					Kit.box(m, at(side * 3.19, 1.4, z) * CFrame.Angles(i * math.pi * 2 / 5 + lean, 0, 0) * CFrame.new(0, 0.55, 0), Vector3.new(0.08, 1, 0.13), Theme.silver, Kit.Metal)
				end
			end
		end
		local lamp = Kit.box(m, at(side * 1.82, 2.42, -7.7), Vector3.new(0.1, 0.1, 0.1), Theme.white, { Transparency = 1 })
		local light = Instance.new("SpotLight")
		light.Face = Enum.NormalId.Front
		light.Color = Theme.lamp
		light.Range = 45
		light.Angle = 55
		light.Brightness = 1.4
		light.Parent = lamp
		if look.modern then
			-- breiter dunkler Doppelgrill mit Querstreben, schmale Scheinwerfer mit Leuchtband
			Kit.rounded(m, at(side * 0.86, 1.95, -7.48), Vector3.new(1.6, 1.25, 0.24), 0.1, Color3.fromRGB(52, 54, 62), Kit.Metal)
			Kit.box(m, at(side * 0.86, 1.95, -7.58), Vector3.new(1.4, 1.05, 0.12), Theme.black)
			for i = -2, 2 do
				Kit.box(m, at(side * 0.86, 1.95 + i * 0.2, -7.65), Vector3.new(1.38, 0.06, 0.06), Color3.fromRGB(84, 88, 98), Kit.Metal)
			end
			local face = at(side * 2.25, 2.5, -7.26) * CFrame.Angles(0, side * -0.42, side * 0.12)
			Kit.box(m, face, Vector3.new(1.4, 0.46, 0.4), Theme.black)
			Kit.box(m, face * CFrame.new(0, -0.17, -0.2), Vector3.new(1.3, 0.09, 0.06), Theme.white, Kit.Neon)
			for _, along in { -0.32, 0.32 } do
				Kit.box(m, face * CFrame.new(along + 0.18, 0.02, -0.2) * CFrame.Angles(0, 0, -0.5), Vector3.new(0.08, 0.34, 0.06), Theme.white, Kit.Neon)
			end
			Kit.box(m, at(side * 2.35, 1.6, -7.2) * CFrame.Angles(0, side * -0.42, 0), Vector3.new(0.9, 0.6, 0.3), Theme.black) -- Lufteinlass
			Kit.box(m, at(side * 2.95, 0.95, 0), Vector3.new(0.5, 0.12, 7), look.trim) -- Schwellerkante
		else
			-- klassischer Doppelgrill mit senkrechten Streben, je zwei runde Leuchtringe
			Kit.box(m, at(side * 0.72, 2.2, -7.5), Vector3.new(1.3, 1.15, 0.16), Theme.silver, Kit.Metal)
			Kit.box(m, at(side * 0.72, 2.2, -7.56), Vector3.new(1.08, 0.94, 0.16), Theme.black)
			for i = -2, 2 do
				Kit.box(m, at(side * 0.72 + i * 0.2, 2.2, -7.64), Vector3.new(0.05, 0.92, 0.06), Theme.silver, Kit.Metal)
			end
			local turn = CFrame.Angles(0, side * -0.32, 0)
			Kit.box(m, at(side * 2.12, 2.42, -7.28) * turn, Vector3.new(1.4, 0.66, 0.4), Theme.black)
			for i, offset in { 1.82, 2.4 } do
				local ring = at(side * offset, 2.42, -7.56 + (i - 1) * 0.19) * turn
				Kit.disc(m, ring, 0.06, 0.56, Theme.white, Kit.Neon)
				Kit.disc(m, ring * CFrame.new(0, 0, -0.04), 0.06, 0.38, Theme.black)
				Kit.disc(m, ring * CFrame.new(0, 0, -0.08), 0.06, 0.2, Theme.white, Kit.Neon)
			end
		end
		-- L-förmige Rückleuchten, Doppelauspuff
		Kit.box(m, at(side * 1.85, 2.6, 7.46), Vector3.new(1.7, 0.24, 0.16), Color3.fromRGB(255, 50, 50), Kit.Neon)
		Kit.box(m, at(side * 2.35, 2.35, 7.4), Vector3.new(0.7, 0.3, 0.16), Color3.fromRGB(255, 50, 50), Kit.Neon)
		for _, offset in { 1.5, 2.05 } do
			Kit.disc(m, at(side * offset, 1.15, 7.6), 0.4, 0.46, Theme.silver, Kit.Metal)
			Kit.disc(m, at(side * offset, 1.15, 7.72), 0.2, 0.3, Theme.black)
		end
		Kit.box(m, at(side * 1.2, 3.6, 1.7), Vector3.new(1.6, 1.8, 0.4), look.seat, { Material = Enum.Material.Leather })
	end
	-- Lufteinlass, Kennzeichen, Heckblende
	Kit.box(m, at(0, 1.4, -7.5), Vector3.new(4.4, 0.4, 0.14), Theme.black)
	Kit.box(m, at(0, 0.9, -7.6), Vector3.new(4.8, 0.12, 0.5), look.trim)
	Kit.box(m, at(0, 1.3, 7.5), Vector3.new(5, 0.5, 0.14), Theme.black)
	local plate = Kit.box(m, at(0, 1.95, 7.52), Vector3.new(1.9, 0.48, 0.08), Theme.white)
	Kit.label(Kit.surface(plate, Enum.NormalId.Back, 60), "ARCADE", Theme.black)
	if look.spoiler then
		for _, x in { -1.7, 1.7 } do
			Kit.box(m, at(x, 3.6, 6.8), Vector3.new(0.2, 0.7, 0.6), look.trim)
		end
		Kit.box(m, at(0, 4, 6.9) * CFrame.Angles(-0.1, 0, 0), Vector3.new(5.4, 0.16, 1.1), look.trim)
	end
	if look.glow then
		local strip = Kit.box(m, at(0, 0.8, 0), Vector3.new(4.4, 0.12, 9), look.glow, Kit.Neon)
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
	anchor.CFrame = CFrame.new(0, 4, 0)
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
	local hidden = { Transparency = 1, CustomPhysicalProperties = slide, CollisionGroup = "Autos" } -- die Gruppe hält die Autosperre vor den Türen auf
	local root = Kit.box(m, cf * CFrame.new(0, 2, 0), Vector3.new(5.8, 1.2, 14.8), Theme.black, Kit.with(hidden, { Name = "Fahrwerk" }))
	-- reibungslose Kugeln statt Rädern: gleiten über Bordsteine
	for _, x in { -2.2, 2.2 } do
		for _, z in { -5.4, 5.4 } do
			Kit.ball(m, cf * CFrame.new(x, 1.1, z), 2.2, Theme.black, hidden)
		end
	end
	local driver = seat("VehicleSeat", m, cf * CFrame.new(-1.2, 1.5, 0.6), LOOKS[id].seat, "Fahrersitz") :: VehicleSeat
	driver.HeadsUpDisplay = false
	local passenger = seat("Seat", m, cf * CFrame.new(1.2, 1.5, 0.6), LOOKS[id].seat, "Beifahrersitz") :: Seat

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
