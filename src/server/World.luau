--!strict
-- Straße, Stadt im Hintergrund, Grundstücke
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Figure = require(Shared.Figure)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local World = {}

-- Laternen halten Autos nicht auf
local PASS = Kit.with(Kit.Metal, { CanCollide = false })

local function streetLamp(parent: Instance, cf: CFrame)
	Kit.cylinder(parent, cf * CFrame.new(0, 0.6, 0), 1.2, 1.6, Theme.black, PASS)
	Kit.cylinder(parent, cf * CFrame.new(0, 7, 0), 14, 0.5, Theme.black, PASS)
	Kit.box(parent, cf * CFrame.new(0, 13.6, 0), Vector3.new(5, 0.35, 0.35), Theme.gold, PASS)
	for _, x in { -2.3, 2.3 } do
		local bulb = Kit.ball(parent, cf * CFrame.new(x, 12.7, 0), 1.4, Theme.warm, Kit.Neon)
		if x > 0 then
			Kit.light(bulb, Theme.lamp, 40, 1.1)
		end
	end
end

local function tower(parent: Instance, cf: CFrame, width: number, height: number, tint: Color3, seed: number)
	Kit.box(parent, cf * CFrame.new(0, height / 2, 0), Vector3.new(width, height, 24), tint, { Material = Enum.Material.Concrete, CastShadow = false })
	Kit.box(parent, cf * CFrame.new(0, height + 1.5, 0), Vector3.new(width - 6, 3, 18), tint, { CastShadow = false })
	-- erleuchtete Fensterreihen
	for row = 1, math.floor(height / 9) - 1 do
		for column = 0, 2 do
			if (row * 7 + column * 5 + seed * 3) % 4 ~= 0 then
				local x = (column - 1) * width / 3.2
				Kit.box(parent, cf * CFrame.new(x, row * 9, 12.1), Vector3.new(width / 4.4, 3, 0.3), if (row + column + seed) % 3 == 0 then Color3.fromRGB(150, 190, 255) else Theme.warm, Kit.Neon)
			end
		end
	end
end

-- Bushaltestelle mit wartenden Gästen, dahinter ein Wendekreis
local function streetEnd(parent: Instance, side: number)
	local stop = CFrame.new(Config.stopPosition(side)) * CFrame.new(0, 0, -15.5)
	Kit.box(parent, stop * CFrame.new(0, 4.6, -1.6), Vector3.new(12, 9, 0.2), Color3.fromRGB(150, 210, 240), { Material = Enum.Material.Glass, Transparency = 0.6 })
	Kit.rounded(parent, stop * CFrame.new(0, 9.3, 0), Vector3.new(13.5, 0.5, 5), 0.8, Theme.plum, Kit.Metal)
	Kit.box(parent, stop * CFrame.new(0, 9.3, 2.5), Vector3.new(12, 0.3, 0.2), Theme.goldLight, Kit.Neon)
	for _, x in { -5.8, 5.8 } do
		Kit.cylinder(parent, stop * CFrame.new(x, 4.6, -1.6), 9.2, 0.35, Theme.gold, Kit.Metal)
	end
	Kit.box(parent, stop * CFrame.new(0, 1.5, -0.8), Vector3.new(8, 0.3, 1.5), Theme.wood, Kit.Wood)
	Kit.neonText(Kit.surface(Kit.box(parent, stop * CFrame.new(0, 11, 0), Vector3.new(9, 2.2, 0.4), Theme.night), Enum.NormalId.Back, 25), "ARCADE-SHUTTLE")
	for i, x in { -3.6, 0.4, 3.4 } do
		local tops = { Theme.red, Theme.white, Color3.fromRGB(38, 110, 220) }
		Figure.static(Kit.model("Wartender", parent), stop * CFrame.new(x, 0, 1.2) * CFrame.Angles(0, math.pi + (i - 2) * 0.3, 0), { skin = Color3.fromRGB(232 - i * 26, 186 - i * 24, 150 - i * 22), top = tops[i], bottom = Theme.black, hair = Color3.fromRGB(60, 36, 24), hairStyle = i, suit = i == 2 })
	end

	local circle = CFrame.new(side * (Config.streetLength() / 2 + 22), 0, 0)
	Kit.cylinder(parent, circle * CFrame.new(0, -0.46, 0), 0.4, 74, Color3.fromRGB(74, 72, 86), { Material = Enum.Material.Asphalt })
	Kit.cylinder(parent, circle * CFrame.new(0, 0.1, 0), 1.2, 26, Theme.marble, Kit.Marble)
	Kit.cylinder(parent, circle * CFrame.new(0, 0.6, 0), 0.6, 24, Theme.leaf, { Material = Enum.Material.Grass })
	Kit.cylinder(parent, circle * CFrame.new(0, 2.4, 0), 4, 7, Theme.marbleDark, Kit.Marble)
	Kit.cylinder(parent, circle * CFrame.new(0, 4.5, 0), 0.4, 7.6, Theme.gold, Kit.Metal)
	-- riesiger Joystick als Wahrzeichen
	Kit.rounded(parent, circle * CFrame.new(0, 5.6, 0), Vector3.new(10, 2, 10), 1.6, Theme.plum, Kit.Metal)
	Kit.rounded(parent, circle * CFrame.new(0, 4.9, 0), Vector3.new(10.3, 0.4, 10.3), 1.7, Theme.cyan, Kit.Neon)
	Kit.cylinder(parent, circle * CFrame.new(0, 6.8, 0), 0.8, 4.6, Theme.black, Kit.Metal)
	local stick = circle * CFrame.new(0, 6.8, 0) * CFrame.Angles(0.16, 0, -0.14)
	Kit.cylinder(parent, stick * CFrame.new(0, 3.2, 0), 6.4, 1.2, Theme.silver, Kit.Metal)
	Kit.ball(parent, stick * CFrame.new(0, 7.6, 0), 4.6, Theme.red, { Reflectance = 0.15 })
	for i, color in { Theme.pink, Theme.goldLight, Theme.green, Theme.cyan } do
		Kit.cylinder(parent, circle * CFrame.Angles(0, i * math.pi / 2 + math.pi / 4, 0) * CFrame.new(0, 6.8, 4.4), 0.7, 1.8, color, Kit.Neon)
	end
	Kit.light(Kit.ball(parent, circle * CFrame.new(0, 19, 0), 1, Theme.warm, Kit.Neon), Theme.lamp, 50, 1.2)
	for i = 0, 3 do
		Kit.palm(parent, circle * CFrame.Angles(0, i * math.pi / 2 + 0.7, 0) * CFrame.new(0, 0, 9), 13 + i)
	end
end

function World.build(plotXs: { number }): Model
	local world = Kit.model("Welt")
	local length = Config.streetLength()
	local half = Config.StreetOffset

	Kit.box(world, CFrame.new(0, -1.5, 0), Vector3.new(length + 400, 2, 700), Color3.fromRGB(58, 96, 62), { Material = Enum.Material.Grass, Name = "Wiese" })
	Kit.box(world, CFrame.new(0, -0.45, 0), Vector3.new(length, 0.4, 24), Color3.fromRGB(74, 72, 86), { Material = Enum.Material.Asphalt, Name = "Strasse" })
	for x = -length / 2 + 6, length / 2 - 6, 12 do
		Kit.box(world, CFrame.new(x, -0.23, 0), Vector3.new(5, 0.06, 0.4), Theme.goldLight)
	end
	for _, side in { -1, 1 } do
		streetEnd(world, side)
		-- unsichtbarer Rand, damit niemand mit dem Auto von der Karte fällt
		local edge = { Transparency = 1, CanQuery = false, Name = "Rand" }
		Kit.box(world, CFrame.new(side * (length / 2 + 120), 40, 0), Vector3.new(4, 100, 420), Theme.black, edge)
		Kit.box(world, CFrame.new(0, 40, side * 190), Vector3.new(length + 260, 100, 4), Theme.black, edge)
		local z = side * (half - Config.SidewalkZ)
		Kit.box(world, CFrame.new(0, -0.35, z), Vector3.new(length, 0.7, 6), Theme.stone, { Material = Enum.Material.Pavement, Name = "Gehweg" })
		Kit.box(world, CFrame.new(0, -0.3, z - side * 3.1), Vector3.new(length, 0.8, 0.5), Theme.marble, { Material = Enum.Material.Concrete })
		for i = 0, #plotXs do
			-- Grenze zwischen zwei Grundstücken, die wegen der Garage nicht symmetrisch sind
			local x = plotXs[1] + i * Config.PlotSpacing + (if side == 1 then -63 else -45)
			streetLamp(world, CFrame.new(x, 0, side * (half - 28)))
			if i > 0 then
				streetLamp(world, CFrame.new(plotXs[i] - side * 35, 0, side * (half - 28)))
			end
			for _, z2 in { 34, 62, 92 } do
				Kit.palm(world, CFrame.new(x, -0.5, side * z2) * CFrame.Angles(0, i * 1.7 + z2, 0), 15 + (i + z2) % 4)
			end
			Kit.rounded(world, CFrame.new(x, 0.6, side * 78), Vector3.new(5, 2.4, 22), 1, Theme.leaf, { Material = Enum.Material.Grass, CanCollide = false })
		end
		-- Skyline hinter den Grundstücken
		for i = 0, 11 do
			local x = -length / 2 - 40 + i * (length + 80) / 11
			local height = 60 + (i * 37 + (side + 1) * 23) % 70
			local tint = Color3.fromRGB(38 + i % 3 * 8, 34 + i % 2 * 6, 62 + i % 4 * 6)
			tower(world, CFrame.new(x, -1, side * 215) * CFrame.Angles(0, if side == 1 then math.pi else 0, 0), 34, height, tint, i)
		end
	end
	return world
end

function World.plot(cf: CFrame, index: number): (Model, SpawnLocation)
	local base = Kit.model("Grundstueck" .. index)
	Kit.box(base, cf * CFrame.new(9, -0.3, -20), Vector3.new(92, 0.5, 100), Color3.fromRGB(84, 78, 98), { Material = Enum.Material.Pavement, Name = "Boden" })
	Kit.box(base, cf * CFrame.new(0, -0.02, 15), Vector3.new(9, 0.12, 30), Theme.red, Kit.with(Kit.Fabric, { Name = "Teppich", CanCollide = false }))
	for _, x in { -4.7, 4.7 } do
		Kit.box(base, cf * CFrame.new(x, 0, 15), Vector3.new(0.4, 0.14, 30), Theme.gold, Kit.with(Kit.Metal, { CanCollide = false }))
	end
	-- Einfahrt zur Garage
	Kit.box(base, cf * CFrame.new(Config.GarageX, -0.1, 16.5), Vector3.new(15, 0.3, 39), Color3.fromRGB(110, 106, 122), { Material = Enum.Material.Cobblestone, Name = "Einfahrt" })
	for _, x in { -7.7, 7.7 } do
		Kit.box(base, cf * CFrame.new(Config.GarageX + x, -0.05, 14), Vector3.new(0.4, 0.3, 32), Theme.gold, Kit.Metal)
	end
	for _, x in { -36.5, 54.5 } do -- niedrige Hecke zum Nachbarn
		Kit.rounded(base, cf * CFrame.new(x, 0.8, -20), Vector3.new(1.6, 1.8, 98), 0.6, Theme.leaf, { Material = Enum.Material.Grass, CanCollide = false })
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Start"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Size = Vector3.new(6, 0.4, 6)
	spawn.CFrame = cf * CFrame.new(0, 0.2, 20) -- Blick zum Gebäude (-z)
	spawn.Parent = base
	return base, spawn
end

return World
