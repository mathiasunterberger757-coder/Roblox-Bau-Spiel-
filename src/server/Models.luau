--!strict
-- Baut alles Sichtbare aus einfachen Teilen. Kein fremdes Material, keine Asset-IDs.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local Models = {}

local C = {
	wall = Color3.fromRGB(74, 36, 92),
	wallDark = Color3.fromRGB(48, 24, 66),
	gold = Color3.fromRGB(240, 190, 70),
	bronze = Color3.fromRGB(176, 120, 72),
	silver = Color3.fromRGB(196, 202, 214),
	felt = Color3.fromRGB(20, 120, 80),
	feltBlue = Color3.fromRGB(30, 80, 160),
	wood = Color3.fromRGB(96, 56, 36),
	red = Color3.fromRGB(196, 36, 56),
	white = Color3.fromRGB(245, 242, 235),
	black = Color3.fromRGB(28, 26, 34),
	pink = Color3.fromRGB(255, 70, 170),
	cyan = Color3.fromRGB(70, 220, 255),
	green = Color3.fromRGB(70, 220, 120),
	stone = Color3.fromRGB(168, 164, 176),
	skin = Color3.fromRGB(234, 192, 158),
}
Models.Colors = C

type Extra = { [string]: any }

local function part(parent: Instance, cf: CFrame, size: Vector3, color: Color3, extra: Extra?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Size = size
	p.CFrame = cf
	p.Color = color
	if extra then
		for key, value in extra do
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
	return p
end
Models.part = part

local NEON = { Material = Enum.Material.Neon, CanCollide = false }
local CYL = Enum.PartType.Cylinder
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2) -- Zylinder aufrecht stellen

local function cylinder(parent: Instance, cf: CFrame, height: number, diameter: number, color: Color3, extra: Extra?): Part
	local p = part(parent, cf * UPRIGHT, Vector3.new(height, diameter, diameter), color, extra)
	p.Shape = CYL
	return p
end

local function sign(target: BasePart, face: Enum.NormalId, text: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 25
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text
	label.Parent = gui
	gui.Parent = target
end

local function person(parent: Instance, cf: CFrame, shirt: Color3, trousers: Color3)
	part(parent, cf * CFrame.new(-0.5, 1, 0), Vector3.new(0.9, 2, 0.9), trousers)
	part(parent, cf * CFrame.new(0.5, 1, 0), Vector3.new(0.9, 2, 0.9), trousers)
	part(parent, cf * CFrame.new(0, 3, 0), Vector3.new(2, 2, 1), shirt)
	part(parent, cf * CFrame.new(-1.45, 3, 0), Vector3.new(0.8, 2, 0.9), shirt)
	part(parent, cf * CFrame.new(1.45, 3, 0), Vector3.new(0.8, 2, 0.9), shirt)
	part(parent, cf * CFrame.new(0, 4.65, 0), Vector3.new(1.3, 1.3, 1.3), C.skin)
	part(parent, cf * CFrame.new(0, 5.4, 0.1), Vector3.new(1.4, 0.4, 1.4), C.wood)
	part(parent, cf * CFrame.new(0, 3.75, -0.55), Vector3.new(0.7, 0.3, 0.15), C.red) -- Fliege
end

local function newModel(name: string, parent: Instance?): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

----------------------------------------------------------------------
-- Welt

function Models.world(plotXs: { number }): Model
	local world = newModel("Welt")
	local length = Config.PlotSpacing * #plotXs + 90
	local half = Config.StreetOffset

	part(world, CFrame.new(0, -1.5, 0), Vector3.new(length + 200, 2, 520), Color3.fromRGB(70, 118, 74), { Material = Enum.Material.Grass, Name = "Wiese" })
	part(world, CFrame.new(0, -0.45, 0), Vector3.new(length, 0.4, 24), Color3.fromRGB(52, 52, 62), { Material = Enum.Material.Asphalt, Name = "Strasse" })
	for x = -length / 2 + 6, length / 2 - 6, 12 do
		part(world, CFrame.new(x, -0.23, 0), Vector3.new(5, 0.06, 0.5), C.white)
	end
	for _, side in { -1, 1 } do
		part(world, CFrame.new(0, -0.35, side * (half - Config.SidewalkZ)), Vector3.new(length, 0.7, 6), C.stone, { Material = Enum.Material.Pavement, Name = "Gehweg" })
		for i = 0, #plotXs do
			local x = plotXs[1] - Config.PlotSpacing / 2 + i * Config.PlotSpacing
			local z = side * (half - 28)
			cylinder(world, CFrame.new(x, 7, z), 14, 0.6, C.black)
			local lamp = part(world, CFrame.new(x, 14.4, z), Vector3.new(1.8, 1.8, 1.8), Color3.fromRGB(255, 224, 160), { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball })
			local light = Instance.new("PointLight")
			light.Range = 34
			light.Color = Color3.fromRGB(255, 214, 150)
			light.Parent = lamp
			-- Bäume zwischen den Grundstücken
			for _, z2 in { 60, 95, 130 } do
				cylinder(world, CFrame.new(x, 4, side * z2), 8, 1.6, C.wood)
				part(world, CFrame.new(x, 11, side * z2), Vector3.new(9, 9, 9), Color3.fromRGB(48, 128, 76), { Shape = Enum.PartType.Ball, Material = Enum.Material.Grass })
			end
		end
	end
	return world
end

function Models.plotBase(cf: CFrame, index: number): (Model, SpawnLocation)
	local base = newModel("Grundstueck" .. index)
	part(base, cf * CFrame.new(0, -0.3, -44), Vector3.new(70, 0.5, 148), Color3.fromRGB(92, 88, 104), { Material = Enum.Material.Concrete, Name = "Boden" })
	part(base, cf * CFrame.new(0, 0, 15), Vector3.new(9, 0.12, 30), C.red, { Material = Enum.Material.Fabric, Name = "Teppich", CanCollide = false })
	for _, x in { -4.7, 4.7 } do
		part(base, cf * CFrame.new(x, 0.02, 15), Vector3.new(0.4, 0.14, 30), C.gold, { CanCollide = false })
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

----------------------------------------------------------------------
-- Gebäude: wird bei jedem Ausbau neu und größer aufgebaut

local HALL_FLOORS = {
	Color3.fromRGB(116, 38, 58),
	Color3.fromRGB(34, 92, 78),
	Color3.fromRGB(36, 62, 120),
	Color3.fromRGB(88, 46, 118),
}

-- mit jedem Saal auch höher
function Models.buildingHeight(halls: number): number
	return 12 + (halls - 1) * 2.5
end

function Models.building(cf: CFrame, halls: number, depth: number, title: string, neon: boolean, gold: boolean): Model
	local model = newModel("Gebaeude")
	local w = Config.HallWidth
	local h = Models.buildingHeight(halls)
	local trim = if gold then C.gold else C.silver
	local wall = if gold then Color3.fromRGB(150, 104, 40) else C.wall

	for i = 1, halls do
		local front = if i == 1 then 0 else Config.FirstHallDepth + (i - 2) * Config.HallDepth
		local d = if i == 1 then Config.FirstHallDepth else Config.HallDepth
		local mid = -(front + d / 2)
		part(model, cf * CFrame.new(0, 0.05, mid), Vector3.new(w, 0.3, d), HALL_FLOORS[i], { Material = Enum.Material.Fabric, Name = "Saalboden" })
		part(model, cf * CFrame.new(0, 0.08, mid), Vector3.new(9, 0.3, d), Color3.fromRGB(214, 176, 104), { Material = Enum.Material.Marble })
		for _, side in { -1, 1 } do
			part(model, cf * CFrame.new(side * (w / 2 - 0.65), 1.2, mid), Vector3.new(0.3, 0.3, d), if i % 2 == 1 then C.pink else C.cyan, NEON)
			if i > 1 then -- Säulen zwischen den Sälen
				part(model, cf * CFrame.new(side * (w / 2 - 1.5), h / 2, -front), Vector3.new(2, h, 2), trim, { Material = Enum.Material.Marble })
			end
		end
		-- Deckenbalken mit Lampe, das Dach bleibt offen, damit die Kamera frei ist
		part(model, cf * CFrame.new(0, h - 0.5, mid), Vector3.new(w, 1, 1), trim)
		cylinder(model, cf * CFrame.new(0, h - 1.7, mid), 1.4, 0.3, C.black, { CanCollide = false })
		local lamp = part(model, cf * CFrame.new(0, h - 3, mid), Vector3.new(2.4, 2.4, 2.4), Color3.fromRGB(255, 232, 180), { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball, CanCollide = false })
		local light = Instance.new("PointLight")
		light.Range = 40
		light.Brightness = 1.4
		light.Color = Color3.fromRGB(255, 226, 180)
		light.Parent = lamp
	end

	-- Seitenwände: unten fest, oben Glas, damit man bei den Nachbarn hineinsieht
	for _, side in { -1, 1 } do
		part(model, cf * CFrame.new(side * (w / 2 + 0.5), h / 2, -depth / 2), Vector3.new(1, h, depth), Color3.fromRGB(170, 140, 210), { Name = "Wand", Material = Enum.Material.Glass, Transparency = 0.7 })
		part(model, cf * CFrame.new(side * (w / 2 + 0.5), 2, -depth / 2), Vector3.new(1.3, 4, depth), wall)
		part(model, cf * CFrame.new(side * (w / 2 + 0.5), h + 0.4, -depth / 2), Vector3.new(1.6, 0.8, depth + 2), trim)
	end
	part(model, cf * CFrame.new(0, h / 2, -depth - 0.5), Vector3.new(w + 2, h, 1), wall, { Name = "Rueckwand" })
	part(model, cf * CFrame.new(0, h + 0.4, -depth - 0.5), Vector3.new(w + 2.6, 0.8, 1.6), trim)

	-- Fassade mit Tür (12 breit) und Fenstern
	local sideWidth = (w + 2 - 12) / 2
	for _, side in { -1, 1 } do
		local x = side * (6 + sideWidth / 2)
		part(model, cf * CFrame.new(x, 1.5, 0.5), Vector3.new(sideWidth, 3, 1), wall)
		part(model, cf * CFrame.new(x, 3 + (h - 4.5) / 2, 0.5), Vector3.new(sideWidth, h - 4.5, 0.4), Color3.fromRGB(255, 214, 140), { Material = Enum.Material.Glass, Transparency = 0.7 })
		part(model, cf * CFrame.new(x, h - 0.75, 0.5), Vector3.new(sideWidth, 1.5, 1), wall)
		for i = 0, 3 do
			part(model, cf * CFrame.new(side * (6.5 + i * (sideWidth - 1) / 3), h / 2, 0.6), Vector3.new(1, h, 1.6), trim)
		end
	end
	part(model, cf * CFrame.new(0, 8 + (h - 8) / 2, 0.5), Vector3.new(12, h - 8, 1), wall)
	part(model, cf * CFrame.new(0, h + 0.4, 0.6), Vector3.new(w + 3, 0.8, 2), trim)

	-- Schild über der Tür
	local signY = h + 3.4
	local board = part(model, cf * CFrame.new(0, signY, 0.6), Vector3.new(34, 5, 1), if neon then C.black else C.wallDark, { Name = "Schild" })
	sign(board, Enum.NormalId.Back, title, if neon then Color3.fromRGB(255, 226, 120) else C.white)
	if neon then
		for _, y in { -2.7, 2.7 } do
			part(model, cf * CFrame.new(0, signY + y, 0.9), Vector3.new(35, 0.4, 1), C.pink, NEON)
		end
		for _, x in { -17.3, 17.3 } do
			part(model, cf * CFrame.new(x, signY, 0.9), Vector3.new(0.4, 5.6, 1), C.cyan, NEON)
		end
		for _, side in { -1, 1 } do
			for i = 0, 3 do
				part(model, cf * CFrame.new(side * (6.5 + i * (sideWidth - 1) / 3), h / 2, 1.5), Vector3.new(0.3, h - 1, 0.3), if i % 2 == 0 then C.pink else C.cyan, NEON)
			end
		end
	end
	if gold then
		for _, side in { -1, 1 } do
			cylinder(model, cf * CFrame.new(side * 23, h + 4, -2), 7, 6, C.gold, { Material = Enum.Material.Metal })
			part(model, cf * CFrame.new(side * 23, h + 8, -2), Vector3.new(7, 7, 7), C.gold, { Material = Enum.Material.Metal, Shape = Enum.PartType.Ball })
		end
	end
	return model
end

-- Tafel über dem Casino, von der ganzen Straße aus lesbar
function Models.board(cf: CFrame, height: number): (Part, { TextLabel })
	local anchor = part(nil :: any, cf * CFrame.new(0, height, 0), Vector3.one, C.gold, { Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Name = "Tafel" })
	local gui = Instance.new("BillboardGui")
	gui.Name = "Fortschritt"
	gui.Size = UDim2.fromScale(26, 7)
	gui.MaxDistance = 600
	gui.LightInfluence = 0
	local labels = {}
	for i, color in { C.gold, C.green } do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0, (i - 1) * 0.55)
		label.Size = UDim2.fromScale(1, if i == 1 then 0.55 else 0.45)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = color
		label.TextStrokeTransparency = 0.2
		label.Parent = gui
		labels[i] = label
	end
	gui.Parent = anchor
	return anchor, labels
end

----------------------------------------------------------------------
-- Geräte. `cf` steht auf dem Boden, vorne (-z) stehen die Gäste.

local function levelTrim(level: number): Color3
	return if level >= 10 then C.gold elseif level >= 5 then C.silver else C.bronze
end

local function slotMachine(m: Model, cf: CFrame, trim: Color3)
	part(m, cf * CFrame.new(0, 1.5, 0.2), Vector3.new(4, 3, 3), C.red)
	part(m, cf * CFrame.new(0, 5, 0.6), Vector3.new(4, 4, 2.2), C.red)
	part(m, cf * CFrame.new(0, 7.7, 0.6), Vector3.new(4.4, 1.4, 2.4), trim, { Material = Enum.Material.Metal })
	part(m, cf * CFrame.new(0, 3.1, -0.9), Vector3.new(4.2, 0.4, 1.4), trim, { Material = Enum.Material.Metal })
	part(m, cf * CFrame.new(0, 5.2, -0.55), Vector3.new(3.4, 2.2, 0.2), C.black)
	for i, x in { -1.05, 0, 1.05 } do
		part(m, cf * CFrame.new(x, 5.2, -0.7), Vector3.new(0.85, 1.7, 0.2), ({ C.gold, C.pink, C.cyan })[i], { Material = Enum.Material.Neon, Name = "Walze", CanCollide = false })
	end
	part(m, cf * CFrame.new(2.3, 5, 0.2), Vector3.new(0.3, 2, 0.3), C.silver, { CanCollide = false })
	part(m, cf * CFrame.new(2.3, 6.2, 0.2), Vector3.new(0.8, 0.8, 0.8), C.red, { Shape = Enum.PartType.Ball, CanCollide = false })
	part(m, cf * CFrame.new(0, 8.7, 0.6), Vector3.new(1, 0.8, 1), C.gold, { Material = Enum.Material.Neon, Name = "Lampe", CanCollide = false })
end

local function tableBase(m: Model, cf: CFrame, felt: Color3, trim: Color3)
	part(m, cf * CFrame.new(0, 1.3, 0), Vector3.new(9, 2.6, 5), C.wood, { Material = Enum.Material.Wood })
	part(m, cf * CFrame.new(0, 2.9, 0), Vector3.new(14, 0.6, 9), trim, { Material = Enum.Material.Metal })
	part(m, cf * CFrame.new(0, 3.15, 0), Vector3.new(13.2, 0.3, 8.2), felt, { Material = Enum.Material.Fabric })
	person(m, cf * CFrame.new(0, 0.2, 6.5), C.black, C.black)
end

local function chips(m: Model, cf: CFrame)
	for i, x in { -4.5, 0, 4.5 } do
		cylinder(m, cf * CFrame.new(x, 3.6, -3), 0.6, 0.9, ({ C.red, C.white, C.gold })[i], { CanCollide = false })
	end
end

local function cards(m: Model, cf: CFrame, z: number)
	for _, x in { -4.5, 0, 4.5 } do
		for _, dx in { -0.5, 0.5 } do
			part(m, cf * CFrame.new(x + dx, 3.35, z), Vector3.new(0.8, 0.08, 1.2), C.white, { CanCollide = false })
		end
	end
end

local BUILDERS: { [string]: (Model, CFrame, Color3) -> () } = {
	slot = slotMachine,
	roulette = function(m, cf, trim)
		tableBase(m, cf, C.felt, trim)
		chips(m, cf)
		cylinder(m, cf * CFrame.new(-3.8, 3.5, 1.2), 0.6, 4.6, C.wood)
		-- Rad aus Keilen, dreht sich auf den Clients
		for i = 0, 11 do
			local a = i * math.pi / 6
			part(m, cf * CFrame.new(-3.8, 3.9, 1.2) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 1.4), Vector3.new(0.7, 0.2, 1.2), if i % 2 == 0 then C.red else C.black, { Name = "Rad", CanCollide = false })
		end
		cylinder(m, cf * CFrame.new(-3.8, 4.1, 1.2), 0.8, 0.7, C.gold, { Name = "RadMitte", CanCollide = false })
		for i = 0, 7 do
			part(m, cf * CFrame.new(-0.2 + (i % 4) * 1.6, 3.35, if i < 4 then 0.4 else 1.9), Vector3.new(1.4, 0.08, 1.3), if i % 2 == 0 then C.red else C.black, { CanCollide = false })
		end
	end,
	blackjack = function(m, cf, trim)
		tableBase(m, cf, C.feltBlue, trim)
		chips(m, cf)
		cards(m, cf, -1)
		part(m, cf * CFrame.new(5, 3.8, 2.6), Vector3.new(1.2, 1, 1.8), C.black)
	end,
	poker = function(m, cf, trim)
		tableBase(m, cf, Color3.fromRGB(120, 28, 48), trim)
		chips(m, cf)
		cards(m, cf, -1.4)
		for i = 0, 4 do
			part(m, cf * CFrame.new(-2.4 + i * 1.2, 3.35, 1.2), Vector3.new(1, 0.08, 1.5), C.white, { CanCollide = false })
		end
	end,
	wheel = function(m, cf, trim)
		part(m, cf * CFrame.new(0, 0.6, 1), Vector3.new(12, 1.2, 5), C.wallDark)
		part(m, cf * CFrame.new(0, 4.5, 2.4), Vector3.new(1.4, 7, 1), trim, { Material = Enum.Material.Metal })
		local colors = { C.red, C.gold, C.cyan, C.pink, C.green, C.white }
		for i = 0, 11 do
			local a = i * math.pi / 6
			part(m, cf * CFrame.new(0, 7.6, 1.2) * CFrame.Angles(0, 0, a) * CFrame.new(0, 2.7, 0), Vector3.new(2.3, 3.4, 0.5), colors[i % 6 + 1], { Name = "Rad", CanCollide = false })
		end
		part(m, cf * CFrame.new(0, 7.6, 0.8), Vector3.new(1.8, 1.8, 1), C.gold, { Name = "RadMitte", CanCollide = false, Shape = Enum.PartType.Ball })
		part(m, cf * CFrame.new(0, 12.6, 0.9), Vector3.new(0.8, 1.6, 0.8), C.red, { CanCollide = false })
		person(m, cf * CFrame.new(7.4, 0.2, 2.5), C.black, C.black)
	end,
}

function Models.station(kind: string, cf: CFrame, level: number): Model
	local m = newModel("Geraet")
	BUILDERS[kind](m, cf, levelTrim(level))
	return m
end

----------------------------------------------------------------------
-- Deko und Personal

local DECOR: { [string]: (Model, CFrame) -> () } = {
	billboard = function(m, cf)
		for _, x in { -3, 3 } do
			cylinder(m, cf * CFrame.new(x, 5, 0), 10, 0.7, C.black)
		end
		local board = part(m, cf * CFrame.new(0, 11, 0), Vector3.new(12, 7, 0.8), C.wallDark)
		sign(board, Enum.NormalId.Back, "HEUTE GEÖFFNET", C.gold)
		sign(board, Enum.NormalId.Front, "CASINO", C.gold)
		part(m, cf * CFrame.new(0, 14.7, 0), Vector3.new(12.6, 0.4, 1), C.pink, NEON)
		part(m, cf * CFrame.new(0, 7.3, 0), Vector3.new(12.6, 0.4, 1), C.pink, NEON)
	end,
	cashier = function(m, cf)
		part(m, cf * CFrame.new(0, 1.7, -1.2), Vector3.new(8, 3.4, 1.4), C.wood, { Material = Enum.Material.Wood })
		part(m, cf * CFrame.new(0, 3.5, -1.2), Vector3.new(8.4, 0.3, 1.8), C.gold)
		part(m, cf * CFrame.new(2, 4.3, -1.2), Vector3.new(1.6, 1.2, 1.2), C.black)
		person(m, cf * CFrame.new(-0.5, 0.2, 0.9), Color3.fromRGB(40, 110, 90), C.black)
	end,
	snacks = function(m, cf)
		part(m, cf * CFrame.new(0, 1.7, 0), Vector3.new(4, 3.4, 9), Color3.fromRGB(224, 120, 60))
		part(m, cf * CFrame.new(0, 3.5, 0), Vector3.new(4.6, 0.3, 9.6), C.white)
		for _, z in { -4.4, 4.4 } do
			cylinder(m, cf * CFrame.new(-1.6, 5, z), 10, 0.4, C.white)
		end
		for i = 0, 5 do
			part(m, cf * CFrame.new(0.2, 10, -5 + i * 2) * CFrame.Angles(0, 0, -0.18), Vector3.new(7, 0.3, 2), if i % 2 == 0 then C.red else C.white)
		end
		for i, z in { -3, 0, 3 } do -- Säfte und Popcorn
			cylinder(m, cf * CFrame.new(0.8, 4.3, z), 1.3, 0.8, ({ C.gold, C.green, C.pink })[i])
		end
		person(m, cf * CFrame.new(-3.2, 0.2, 0) * CFrame.Angles(0, -math.pi / 2, 0), C.white, C.black)
	end,
	limo = function(m, cf)
		part(m, cf * CFrame.new(0, 1.8, 0), Vector3.new(18, 1.8, 5), C.white)
		part(m, cf * CFrame.new(-0.5, 3.4, 0), Vector3.new(12, 1.5, 4.4), C.black, { Material = Enum.Material.Glass })
		part(m, cf * CFrame.new(-0.5, 4.3, 0), Vector3.new(11.6, 0.3, 4.4), C.white)
		for _, x in { -6, 6 } do
			for _, z in { -2.3, 2.3 } do
				part(m, cf * CFrame.new(x, 1, z) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(0.8, 2, 2), C.black, { Shape = CYL })
			end
		end
		for _, z in { -1.7, 1.7 } do
			part(m, cf * CFrame.new(9.05, 1.9, z), Vector3.new(0.2, 0.6, 1), Color3.fromRGB(255, 240, 190), NEON)
		end
	end,
	fountain = function(m, cf)
		cylinder(m, cf * CFrame.new(0, 0.8, 0), 1.6, 13, C.stone, { Material = Enum.Material.Marble })
		cylinder(m, cf * CFrame.new(0, 1.5, 0), 0.4, 11.6, C.cyan, { Material = Enum.Material.Glass, Transparency = 0.2 })
		cylinder(m, cf * CFrame.new(0, 3, 0), 4, 1.6, C.stone, { Material = Enum.Material.Marble })
		cylinder(m, cf * CFrame.new(0, 5, 0), 0.7, 5, C.gold, { Material = Enum.Material.Metal })
		local jet = part(m, cf * CFrame.new(0, 5.6, 0), Vector3.new(0.6, 0.6, 0.6), C.cyan, NEON)
		local water = Instance.new("ParticleEmitter")
		water.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		water.Color = ColorSequence.new(C.cyan)
		water.Rate = 30
		water.Lifetime = NumberRange.new(0.8, 1.1)
		water.Speed = NumberRange.new(12, 14)
		water.SpreadAngle = Vector2.new(18, 18)
		water.Acceleration = Vector3.new(0, -28, 0)
		water.EmissionDirection = Enum.NormalId.Top
		water.Parent = jet
	end,
	vip = function(m, cf)
		for _, x in { -6, 6 } do
			for _, z in { -3, 1, 5 } do
				cylinder(m, cf * CFrame.new(x, 1.7, z), 3.4, 0.5, C.gold, { Material = Enum.Material.Metal })
				part(m, cf * CFrame.new(x, 3.6, z), Vector3.new(0.9, 0.9, 0.9), C.gold, { Shape = Enum.PartType.Ball, Material = Enum.Material.Metal })
			end
			for _, z in { -1, 3 } do
				part(m, cf * CFrame.new(x, 2.8, z), Vector3.new(0.3, 0.4, 4), C.red, { CanCollide = false })
			end
			-- Türsteher
			person(m, cf * CFrame.new(x * 1.45, 0, 3) * CFrame.Angles(0, math.pi, 0), C.black, C.black)
		end
		for _, x in { -6.3, 6.3 } do
			cylinder(m, cf * CFrame.new(x, 5, -4), 10, 0.6, C.gold, { Material = Enum.Material.Metal })
		end
		local arch = part(m, cf * CFrame.new(0, 10.6, -4), Vector3.new(13.5, 2.4, 0.8), C.black)
		sign(arch, Enum.NormalId.Back, "★ VIP ★", C.gold)
	end,
}

-- nil bei Käufen, die nur das Gebäude verändern (Neon, Gold)
function Models.decor(id: string, cf: CFrame): Model?
	local build = DECOR[id]
	if not build then
		return nil
	end
	local m = newModel(id)
	build(m, cf)
	return m
end

----------------------------------------------------------------------
-- Kaufplatte mit Name und Preis

function Models.pad(cf: CFrame, name: string, price: string, hint: string?): (Model, BasePart)
	local m = newModel("Kaufplatte")
	cylinder(m, cf * CFrame.new(0, 0.3, 0), 0.3, 6, C.black, { CanCollide = false })
	local plate = cylinder(m, cf * CFrame.new(0, 0.4, 0), 0.3, 5.2, C.green, { Material = Enum.Material.Neon, Name = "Platte", CanCollide = false })
	local gui = Instance.new("BillboardGui")
	gui.Name = "Preis"
	gui.Size = UDim2.fromScale(9, 3.6)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.2, 0)
	gui.MaxDistance = 90
	gui.LightInfluence = 0
	local rows = {
		{ name, 0.36, C.white },
		{ price, 0.38, C.green },
		{ hint or "", 0.26, C.gold },
	}
	local y = 0
	for i, row in rows do
		local label = Instance.new("TextLabel")
		label.Name = "Zeile" .. i
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0, y)
		label.Size = UDim2.fromScale(1, row[2] :: number)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = row[3] :: Color3
		label.TextStrokeTransparency = 0.2
		label.Text = row[1] :: string
		label.Parent = gui
		y += row[2] :: number
	end
	gui.Parent = plate
	return m, plate
end

return Models
