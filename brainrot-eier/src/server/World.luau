--!strict
-- Landschaft, Fließband mit Riesenhenne und die acht Höfe.
local Shared = game:GetService("ReplicatedStorage").Shared
local Build = require(Shared.Build)
local Config = require(Shared.Config)

local World = {}

local rgb = Color3.fromRGB
local R = CFrame.Angles
local WHITE, YELLOW, RED, ORANGE = rgb(255, 255, 255), rgb(255, 212, 66), rgb(238, 76, 76), rgb(255, 146, 44)
local GRASS = { Material = Enum.Material.Grass }
local METAL, WOOD = Build.Metal, Build.Wood

local function tree(b: Build.Build, x: number, z: number, s: number, kind: number)
	b:cyl(x, 3 * s, z, 6 * s, 1.5 * s, rgb(140, 92, 56), nil, { Material = Enum.Material.Wood })
	local leaf = ({ rgb(96, 196, 92), rgb(72, 176, 104), rgb(255, 160, 200), rgb(150, 214, 88) })[kind % 4 + 1]
	b:ball(x, 8.6 * s, z, 8 * s, 7 * s, 8 * s, leaf, nil, { CanCollide = false })
	b:ball(x - 2.4 * s, 7 * s, z + 1 * s, 5 * s, 4.4 * s, 5 * s, leaf, nil, { CanCollide = false })
	b:ball(x + 2.5 * s, 7.2 * s, z - 0.8 * s, 5 * s, 4.4 * s, 5 * s, leaf, nil, { CanCollide = false })
end

-- Die Henne sitzt am Anfang des Bandes und legt die Eier
local function hen(): Model
	local b = Build.new("Riesenhenne", 6.5, nil, true)
	b:ball(0, 2.6, 0.6, 4.6, 4.2, 5.6, WHITE)
	b:ball(0, 3.6, 3.2, 2.2, 2.6, 1.6, WHITE, R(-0.5, 0, 0))
	b:ball(0.5, 4.4, 3.5, 0.9, 2.2, 0.9, rgb(255, 226, 150), R(-0.6, 0, -0.2))
	b:ball(-0.5, 4.4, 3.5, 0.9, 2.2, 0.9, rgb(255, 170, 120), R(-0.6, 0, 0.2))
	b:ball(0, 5, -1.3, 2.4, 3.4, 2.4, WHITE)
	b:eyes(5.75, -2.2, 0.62, 0.9)
	b:ball(0, 5, -2.7, 0.9, 0.7, 1.3, ORANGE)
	b:ball(0, 4.35, -2.45, 0.6, 1, 0.5, RED)
	for i = -1, 1 do
		b:ball(0, 6.8 - math.abs(i) * 0.2, -1.3 + i * 0.65, 0.5, 1.3, 0.9, RED)
	end
	for _, s in { -1, 1 } do
		b:ball(s * 2.25, 2.9, 0.7, 0.8, 2.4, 3.6, rgb(255, 240, 220), R(0.2, 0, s * 0.12))
		b:cheeks(5.2, -2.25, 0.95, 0.5)
	end
	b:crown(7.4, 1.3, -1.3)
	for i = 0, 13 do
		local a = i * math.pi / 7
		b:box(math.cos(a) * 3, 0.4, 0.6 + math.sin(a) * 3.4, 0.7, 0.8, 1.9, if i % 2 == 0 then rgb(232, 190, 98) else rgb(210, 160, 70), R(0, -a, 0.1), GRASS)
	end
	return b:finish()
end

function World.build(): Model
	local world = Instance.new("Model")
	world.Name = "Welt"
	local b = Build.new("Boden", 1, nil, true)
	local half = Config.BeltLength / 2
	b:box(0, -2, 0, half * 2 + 260, 4, 420, rgb(126, 206, 104), nil, GRASS).CanQuery = true
	-- Weg und Band
	b:box(0, 0.06, 0, half * 2 + 20, 0.12, 40, rgb(252, 226, 170))
	for i = 0, 1 do
		b:box(0, 0.08, (i * 2 - 1) * 20, half * 2 + 20, 0.3, 0.8, WHITE)
	end
	b:box(0, 0.55, 0, half * 2, 1.1, 8, rgb(72, 76, 104))
	b:box(0, 1.12, 0, half * 2, 0.1, 6.6, rgb(98, 104, 138))
	for _, z in { -3.75, 3.75 } do
		b:box(0, 1.3, z, half * 2, 0.6, 0.6, YELLOW, nil, METAL)
	end
	for x = -half + 10, half - 10, 20 do
		for _, z in { -4.05, 4.05 } do
			b:disc(x, 0.6, z, 0.2, 0.8, rgb(255, 104, 128))
		end
	end
	-- Ziel: Backofen-Tunnel, in dem die Eier verschwinden
	b:box(half + 8, 6, 0, 18, 12, 18, rgb(255, 122, 140))
	b:cyl(half + 8, 12, 0, 18, 18, rgb(255, 122, 140), R(0, 0, math.pi / 2))
	b:box(half - 1.2, 4.2, 0, 1, 7, 9, rgb(36, 28, 54))
	b:cyl(half - 1.2, 7.7, 0, 1, 9, rgb(36, 28, 54), R(0, 0, math.pi / 2))
	for i = 0, 6 do
		local a = i * math.pi / 6
		b:ball(half - 1.5, 7.7 + math.sin(a) * 5.4, math.cos(a) * 5.4, 1.2, 1.7, 1.7, if i % 2 == 0 then YELLOW else WHITE)
	end
	-- Hügel und Bäume rundherum
	local rng = Random.new(7)
	for i = 0, 25 do
		local a = i * math.pi * 2 / 26
		local x, z = math.cos(a) * (half + 95), math.sin(a) * 178
		local s = rng:NextNumber(50, 90)
		b:ball(x, -4, z, s, s * rng:NextNumber(0.45, 0.8), s, if i % 2 == 0 then rgb(108, 190, 96) else rgb(140, 216, 116), nil, GRASS)
	end
	for i = 1, 46 do
		local side = if i % 2 == 0 then 1 else -1
		tree(b, rng:NextNumber(-half - 60, half + 60), side * rng:NextNumber(112, 142), rng:NextNumber(0.9, 1.7), i)
	end
	for _, p in { { -half - 10, 40 }, { -half - 14, -42 }, { half + 34, 44 }, { half + 36, -40 }, { half + 14, 32 }, { -half - 48, 26 } } do
		tree(b, p[1], p[2], 1.5, math.floor(p[2]))
	end
	for _ = 1, 14 do
		local x, y, z = rng:NextNumber(-half - 100, half + 100), rng:NextNumber(85, 120), rng:NextNumber(-180, 180)
		for k = -1, 1 do
			b:ball(x + k * 11, y - math.abs(k) * 2, z + k * 3, 22 - math.abs(k) * 6, 11 - math.abs(k) * 3, 14, WHITE, nil, { CastShadow = false, CanCollide = false })
		end
	end
	b:finish().Parent = world

	local mother = hen()
	mother:PivotTo(CFrame.new(-half - 17, 0, 0) * R(0, -math.pi / 2, 0))
	mother.Parent = world
	return world
end

-- Tafel mit der Weltrangliste, gefüllt vom Hauptskript
function World.board(): (Model, { TextLabel })
	local b = Build.new("Rangliste", 1, nil, true)
	b:box(0, 1.5, 0.2, 13, 3, 1.4, rgb(140, 92, 56), nil, WOOD)
	b:box(0, 10.5, 0.2, 17, 17, 1, rgb(140, 92, 56), nil, WOOD)
	local face = b:box(0, 10.5, -0.4, 15.6, 15.6, 0.4, rgb(58, 44, 120))
	for _, x in { -8.5, 8.5 } do
		b:ball(x, 19.4, 0.2, 2, 2.7, 2, YELLOW, nil, METAL)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.MaxDistance = 200
	gui.Parent = face
	local rows = {}
	for i = 0, 10 do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, -50, 0, if i == 0 then 84 else 46)
		label.Position = UDim2.fromOffset(25, if i == 0 then 14 else 56 + i * 50)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = if i == 0 then YELLOW elseif i <= 3 then rgb(255, 236, 160) else WHITE
		label.TextXAlignment = if i == 0 then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
		label.Text = if i == 0 then "🏆 TOP 10 🥚" else `{i}.`
		label.Parent = gui
		rows[i + 1] = label
	end
	return b:finish(), rows
end

export type Plot = { cf: CFrame, folder: Folder, spawn: SpawnLocation }

function World.plot(i: number): (Model, Plot)
	local cf = Config.plotAt(i)
	local color = Config.PlotColors[i]
	local size = Config.PlotSize
	local b = Build.new("Hof" .. i, 1, nil, true)
	b:box(0, 0.15, 0, size.X, 0.5, size.Z, rgb(156, 224, 118), nil, GRASS)
	b:box(0, 0.22, -30, 14, 0.5, 16, rgb(252, 226, 170))
	b:box(0, 0.21, -17, 60, 0.5, 11, rgb(226, 188, 122))
	b:box(0, 0.21, 8.5, 42, 0.5, 34, rgb(244, 238, 226))
	for col = 0, 4 do
		for row = 0, 3 do
			b:box(-16 + col * 8, 0.225, -4 + row * 8.5, 7.4, 0.5, 7.9, if (col + row) % 2 == 0 then color:Lerp(WHITE, 0.72) else color:Lerp(WHITE, 0.86))
		end
	end
	-- Zaun
	local hx, hz = size.X / 2, size.Z / 2
	local function fence(x: number, z: number, length: number, along: boolean)
		for _, y in { 1.3, 2.5 } do
			b:box(x, y, z, if along then length else 0.35, 0.5, if along then 0.35 else length, WHITE)
		end
		local n = math.floor(length / 4)
		for k = 0, n do
			local d = -length / 2 + k * length / n
			b:box(x + (if along then d else 0), 1.9, z + (if along then 0 else d), 0.8, 3.4, 0.8, WHITE)
			b:ball(x + (if along then d else 0), 3.8, z + (if along then 0 else d), 1, 1, 1, color)
		end
	end
	fence(-hx, 0, size.Z, false)
	fence(hx, 0, size.Z, false)
	fence(0, hz, size.X, true)
	fence(-(hx + 8) / 2 - 0.5, -hz, hx - 9, true)
	fence((hx + 8) / 2 + 0.5, -hz, hx - 9, true)
	local model = b:finish()
	model:PivotTo(cf)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Size = Vector3.new(6, 0.4, 6)
	spawnLocation.CFrame = cf * CFrame.new(Config.SpawnAt) * R(0, math.pi, 0) -- Blick auf das erste Ei
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Duration = 0
	spawnLocation.Transparency = 1
	spawnLocation.CanCollide = false
	spawnLocation.Parent = model

	-- Zustand des Hofs, steht als Attribut in diesen Ordnern
	local folder = Instance.new("Folder")
	folder.Name = "Hof" .. i
	folder:SetAttribute("Nr", i)
	for k = 1, Config.StartNests + #Config.NestPrices do
		local nest = Instance.new("Folder")
		nest.Name = "N" .. k
		nest.Parent = folder
		-- unsichtbarer Sitz oben auf dem Ei
		local seat = Instance.new("Seat")
		seat.Name = "Sitz" .. k
		seat.Size = Vector3.new(1.6, 0.4, 1.6)
		seat.CFrame = cf * CFrame.new(Config.nestAt(k) + Vector3.new(0, 4.6, 0))
		seat.Anchored = true
		seat.CanCollide = false
		seat.Transparency = 1
		seat.Disabled = true
		seat.Parent = folder
	end
	for k = 1, Config.StartStands + #Config.StandPrices do
		local stand = Instance.new("Folder")
		stand.Name = "S" .. k
		stand.Parent = folder
	end
	return model, { cf = cf, folder = folder, spawn = spawnLocation }
end

return World
