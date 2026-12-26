--!strict
-- Das Gebäude der Arcade: 1 bis 4 Etagen, Glasfront, Treppenhaus und Lift.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local Building = {}

local W, H = Config.HallWidth, Config.FloorHeight
local ROOM, STAIRS = Config.RoomDepth, Config.StairDepth
local STAIR_X = 14 -- Treppen laufen von -14 bis 14
local LANES = { -ROOM - 4.5, -ROOM - 13.5 } -- ungerade Treppen vorne, gerade hinten

local FLOORS = {
	{ carpet = Color3.fromRGB(48, 44, 150), accent = Theme.pink, name = "VIDEOSPIELE" },
	{ carpet = Color3.fromRGB(20, 92, 150), accent = Theme.cyan, name = "AIRHOCKEY & TANZ" },
	{ carpet = Color3.fromRGB(122, 32, 104), accent = Theme.green, name = "RENNEN & FLIPPER" },
	{ carpet = Color3.fromRGB(62, 34, 138), accent = Theme.goldLight, name = "GALAXIE-LOUNGE" },
}
local CONFETTI = { Theme.pink, Theme.cyan, Theme.goldLight, Theme.green, Color3.fromRGB(255, 130, 60) }

local POSTERS = {
	{ "🚀", "STERNENJÄGER" }, { "🏎️", "TURBO RALLYE" }, { "👻", "MONSTER MIX" }, { "🦖", "DINO SPRUNG" },
	{ "🥷", "NINJA LAUF" }, { "🐙", "TIEFSEE" }, { "🤖", "ROBO BOXEN" }, { "🐲", "LEGENDE" },
}

function Building.height(floors: number): number
	return floors * H
end

-- Ringleuchte aus Neonröhren
local function ringLamp(m: Model, cf: CFrame, color: Color3)
	for _, x in { -2.2, 2.2 } do
		Kit.cylinder(m, cf * CFrame.new(x, -0.9, 0), 1.8, 0.1, Theme.silver, Kit.with(Kit.Metal, { CanCollide = false }))
	end
	local sides = 12
	for ring, radius in { 3.4, 2 } do
		for i = 0, sides - 1 do
			local a = i * math.pi * 2 / sides
			Kit.box(m, cf * CFrame.new(0, -1.3 - ring * 0.5, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, radius), Vector3.new(radius * 0.54, 0.26, 0.26), if ring == 1 then color else Theme.warm, Kit.Neon)
		end
	end
	local core = Kit.cylinder(m, cf * CFrame.new(0, -2.1, 0), 0.3, 1.6, Theme.warm, Kit.Neon)
	Kit.light(core, Theme.lamp, 34, 0.75)
end

-- Spielplakat im Leuchtrahmen
local function poster(m: Model, cf: CFrame, icon: string, title: string, color: Color3)
	Kit.box(m, cf, Vector3.new(4.9, 6.3, 0.2), color, Kit.Neon)
	Kit.box(m, cf * CFrame.new(0, 0, -0.08), Vector3.new(4.6, 6, 0.2), Theme.black, Kit.Metal)
	local canvas = Kit.box(m, cf * CFrame.new(0, 0, -0.16), Vector3.new(4.2, 5.6, 0.2), Theme.night)
	local gui = Kit.surface(canvas, Enum.NormalId.Front, 30)
	Kit.gradient(Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), color, Theme.night, 60)
	for i = 1, 6 do
		Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale((i * 0.31) % 0.9 + 0.04, (i * 0.17) % 0.66 + 0.05), UDim2.fromOffset(4, 4))
	end
	Kit.label(gui, icon, Theme.white, UDim2.fromScale(0.15, 0.12), UDim2.fromScale(0.7, 0.54))
	Kit.neonText(gui, title, UDim2.fromScale(0.08, 0.72), UDim2.fromScale(0.84, 0.18))
end

-- typischer Arcade-Teppich mit bunten Formen, als ein einziges Bild
local function carpet(m: Model, cf: CFrame, size: Vector3, color: Color3)
	local part = Kit.box(m, cf, size, color, Kit.with(Kit.Fabric, { CanCollide = false }))
	local gui = Kit.surface(part, Enum.NormalId.Top, 12)
	gui.LightInfluence = 0.55
	gui.MaxDistance = 150
	for i = 0, 43 do
		local x, y = ((i % 6) + 0.5 + math.sin(i * 7.3) * 0.28) / 6, (math.floor(i / 6) + 0.5 + math.cos(i * 4.1) * 0.28) / 8
		local tint = CONFETTI[(i * 7 + math.floor(i / 6)) % #CONFETTI + 1]:Lerp(color, 0.25)
		local kind = i % 4
		if kind == 0 then -- Ring
			local ring = Kit.frame(gui, tint, UDim2.fromScale(x, y), UDim2.fromOffset(20, 20), 0.5)
			ring.BackgroundTransparency = 1
			Kit.stroke(ring, tint, 5)
		elseif kind == 1 then -- Raute
			Kit.frame(gui, tint, UDim2.fromScale(x, y), UDim2.fromOffset(17, 17)).Rotation = 45
		elseif kind == 2 then -- Blitz aus zwei Balken
			Kit.frame(gui, tint, UDim2.fromScale(x, y), UDim2.fromOffset(28, 6), 0.5).Rotation = i * 37
			Kit.frame(gui, tint, UDim2.new(x, 14, y, 9), UDim2.fromOffset(28, 6), 0.5).Rotation = i * 37 + 50
		else
			Kit.frame(gui, tint, UDim2.fromScale(x, y), UDim2.fromOffset(11, 11), 0.5)
		end
	end
end

local function rail(m: Model, cf: CFrame, length: number)
	Kit.box(m, cf * CFrame.new(0, 1.7, 0), Vector3.new(length, 3, 0.2), Color3.fromRGB(190, 220, 240), { Material = Enum.Material.Glass, Transparency = 0.6 })
	Kit.box(m, cf * CFrame.new(0, 3.3, 0), Vector3.new(length, 0.3, 0.45), Theme.gold, Kit.Metal)
	for x = -length / 2, length / 2, math.max(length / 3, 3) do
		Kit.box(m, cf * CFrame.new(x, 1.7, 0), Vector3.new(0.3, 3.4, 0.3), Theme.gold, Kit.Metal)
	end
end

local function flight(m: Model, cf: CFrame, lane: number, direction: number)
	local run = STAIR_X * 2
	local angle = math.atan2(H, run)
	local slope = math.sqrt(run * run + H * H)
	Kit.box(m, cf * CFrame.new(0, H / 2 - 0.35, lane) * CFrame.Angles(0, 0, direction * angle), Vector3.new(slope + 0.6, 0.7, 7), Theme.marbleDark, Kit.with(Kit.Marble, { Name = "Treppe" }))
	local steps = 14
	for i = 1, steps do
		local x = direction * (-STAIR_X + (i - 0.5) * run / steps)
		local y = (i - 0.5) * H / steps
		Kit.box(m, cf * CFrame.new(x, y, lane), Vector3.new(run / steps, 0.9, 6.6), Theme.marble, Kit.with(Kit.Marble, { CanCollide = false, CastShadow = false }))
		Kit.box(m, cf * CFrame.new(x, y + 0.48, lane), Vector3.new(run / steps - 0.2, 0.08, 4), Theme.red, Kit.with(Kit.Fabric, { CanCollide = false }))
	end
	for _, z in { -3.6, 3.6 } do
		Kit.box(m, cf * CFrame.new(0, H / 2 + 2.6, lane + z) * CFrame.Angles(0, 0, direction * angle), Vector3.new(slope, 0.3, 0.35), Theme.gold, Kit.Metal)
		Kit.box(m, cf * CFrame.new(0, H / 2 + 1.2, lane + z) * CFrame.Angles(0, 0, direction * angle), Vector3.new(slope, 2.6, 0.15), Color3.fromRGB(190, 220, 240), { Material = Enum.Material.Glass, Transparency = 0.6 })
	end
end

local function floorSlab(m: Model, cf: CFrame, level: number)
	local info = FLOORS[level]
	Kit.box(m, cf * CFrame.new(0, -0.35, -ROOM / 2), Vector3.new(W, 0.9, ROOM), Theme.marbleDark, Kit.with(Kit.Marble, { Name = "Etage" }))
	-- bunte Teppiche links und rechts, dazwischen dunkler Gang mit Leuchtpfeilen
	for _, side in { -1, 1 } do
		carpet(m, cf * CFrame.new(side * 17.4, 0.12, -ROOM / 2), Vector3.new(24.6, 0.12, ROOM - 1.5), info.carpet)
		Kit.box(m, cf * CFrame.new(side * 4.95, 0.13, -ROOM / 2), Vector3.new(0.22, 0.14, ROOM - 1), info.accent, Kit.Neon)
		Kit.box(m, cf * CFrame.new(side * (W / 2 - 0.6), 0.5, -ROOM / 2), Vector3.new(0.4, 0.8, ROOM - 1), Theme.black, Kit.Metal)
		Kit.box(m, cf * CFrame.new(side * (W / 2 - 0.85), 0.6, -ROOM / 2), Vector3.new(0.14, 0.22, ROOM - 1.5), info.accent, Kit.Neon)
	end
	Kit.box(m, cf * CFrame.new(0, 0.11, -ROOM / 2), Vector3.new(9.7, 0.1, ROOM - 0.5), Color3.fromRGB(46, 46, 66), Kit.with(Kit.Marble, { CanCollide = false, Reflectance = 0.12 }))
	for i = 0, 4 do
		for _, side in { -1, 1 } do
			Kit.box(m, cf * CFrame.new(side * 0.8, 0.17, -5 - i * 7.4) * CFrame.Angles(0, -side * 0.8, 0), Vector3.new(2.5, 0.05, 0.4), info.accent, Kit.with(Kit.Neon, { Transparency = 0.25 }))
		end
	end
end

local function sideWalls(m: Model, cf: CFrame, level: number, depth: number, trim: Color3, wall: Color3)
	local accent = FLOORS[level].accent
	for _, side in { -1, 1 } do
		local x = side * (W / 2 + 0.5)
		Kit.box(m, cf * CFrame.new(x, 1.8, -depth / 2), Vector3.new(1, 3.6, depth), wall, { Name = "Wand" })
		Kit.box(m, cf * CFrame.new(x, 3.7, -depth / 2), Vector3.new(1.3, 0.3, depth), trim, Kit.Metal)
		Kit.box(m, cf * CFrame.new(x, 8.8, -depth / 2), Vector3.new(0.4, 10, depth), Color3.fromRGB(176, 150, 214), { Material = Enum.Material.Glass, Transparency = 0.72, Name = "Wand" })
		Kit.box(m, cf * CFrame.new(x, H - 1.1, -depth / 2), Vector3.new(1.2, 2.2, depth), wall)
		Kit.box(m, cf * CFrame.new(x + side * 0.65, H - 1.1, -depth / 2), Vector3.new(0.2, 0.3, depth), accent, Kit.Neon)
		for z = -ROOM / 4, -ROOM, -ROOM / 4 do
			Kit.box(m, cf * CFrame.new(side * (W / 2 + 0.3), H / 2, z), Vector3.new(1.6, H, 1.2), wall)
			Kit.box(m, cf * CFrame.new(side * (W / 2 - 0.55), H / 2, z), Vector3.new(0.2, H - 1, 0.5), trim, Kit.Metal)
			local sconce = Kit.ball(m, cf * CFrame.new(side * (W / 2 - 0.9), 8.5, z), 0.9, Theme.warm, Kit.Neon)
			sconce.Name = "Wandlampe"
		end
	end
end

local function facade(m: Model, cf: CFrame, level: number, trim: Color3, wall: Color3, neon: boolean)
	local ground = level == 1
	local columns = { 7, 14.7, 22.4, 30 }
	for _, side in { -1, 1 } do
		for i = 1, 3 do
			local a, b = columns[i], columns[i + 1]
			local x, width = side * (a + b) / 2, b - a - 1
			Kit.box(m, cf * CFrame.new(x, 1.1, 0.5), Vector3.new(width, 2.2, 0.9), wall)
			Kit.box(m, cf * CFrame.new(x, H / 2 + 0.6, 0.5), Vector3.new(width, H - 4.2, 0.25), Color3.fromRGB(255, 214, 150), { Material = Enum.Material.Glass, Transparency = 0.75, Reflectance = 0.05 })
			Kit.box(m, cf * CFrame.new(x, H / 2 + 0.6, 0.5), Vector3.new(0.2, H - 4.2, 0.45), trim, Kit.Metal)
			Kit.box(m, cf * CFrame.new(x, H * 0.62, 0.5), Vector3.new(width, 0.2, 0.45), trim, Kit.Metal)
		end
		for i, x in columns do
			Kit.box(m, cf * CFrame.new(side * x, H / 2, 0.7), Vector3.new(1.2, H, 1.6), wall)
			Kit.box(m, cf * CFrame.new(side * x, H / 2, 1.55), Vector3.new(0.6, H - 1.5, 0.2), trim, Kit.Metal)
			if neon then
				Kit.box(m, cf * CFrame.new(side * x, H / 2, 1.75), Vector3.new(0.22, H - 2.5, 0.2), if (i + level) % 2 == 0 then Theme.pink else Theme.cyan, Kit.Neon)
			end
		end
	end
	if ground then
		Kit.box(m, cf * CFrame.new(0, 12.4, 0.5), Vector3.new(12.8, 4.8, 0.9), wall)
	else
		Kit.box(m, cf * CFrame.new(0, 1.1, 0.5), Vector3.new(12.8, 2.2, 0.9), wall)
		Kit.box(m, cf * CFrame.new(0, H / 2 + 0.6, 0.5), Vector3.new(12.8, H - 4.2, 0.25), Color3.fromRGB(255, 214, 150), { Material = Enum.Material.Glass, Transparency = 0.78 })
		-- Etagenname an der Front, damit man von der Straße sieht, was es dort gibt
		local plate = Kit.box(m, cf * CFrame.new(0, 1.2, 1.1), Vector3.new(12.6, 1.9, 0.3), Theme.night)
		Kit.neonText(Kit.surface(plate, Enum.NormalId.Back, 30), FLOORS[level].name)
	end
	-- Gesims zwischen den Etagen
	Kit.box(m, cf * CFrame.new(0, H - 0.6, 0.7), Vector3.new(W + 3, 1.2, 1.8), wall)
	Kit.box(m, cf * CFrame.new(0, H, 1), Vector3.new(W + 3.6, 0.4, 2.8), trim, Kit.Metal)
	if neon then
		Kit.box(m, cf * CFrame.new(0, H - 0.7, 1.75), Vector3.new(W + 2.4, 0.3, 0.2), FLOORS[level].accent, Kit.Neon)
	end
end

-- Vordach mit Glühbirnen, die auf den Clients als Lauflicht blinken
local function marquee(m: Model, cf: CFrame, trim: Color3)
	Kit.rounded(m, cf * CFrame.new(0, 11.2, 4), Vector3.new(17, 1.4, 8), 1.5, Theme.plum, { CanCollide = false })
	Kit.rounded(m, cf * CFrame.new(0, 12, 4), Vector3.new(17.6, 0.3, 8.6), 1.8, trim, Kit.with(Kit.Metal, { CanCollide = false }))
	Kit.rounded(m, cf * CFrame.new(0, 10.4, 4), Vector3.new(17.6, 0.3, 8.6), 1.8, trim, Kit.with(Kit.Metal, { CanCollide = false }))
	for i = 0, 10 do
		Kit.ball(m, cf * CFrame.new(-7 + i * 1.4, 11.2, 8.1), 0.6, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
	end
	local under = Kit.box(m, cf * CFrame.new(0, 10.2, 4), Vector3.new(12, 0.15, 5), Theme.warm, Kit.Neon)
	Kit.light(under, Theme.lamp, 26, 0.9)
	for _, x in { -7.4, 7.4 } do
		Kit.column(m, cf * CFrame.new(x, 0, 7), 10.3, 0.9, Theme.marble, trim)
	end
	-- offene Türflügel
	for _, side in { -1, 1 } do
		Kit.box(m, cf * CFrame.new(side * 6.1, 5, 2.6) * CFrame.Angles(0, side * 0.25, 0), Vector3.new(0.35, 9.6, 4), Color3.fromRGB(210, 230, 240), { Material = Enum.Material.Glass, Transparency = 0.6, CanCollide = false })
		Kit.box(m, cf * CFrame.new(side * 5.7, 5, 3.6), Vector3.new(0.3, 3, 0.3), trim, Kit.with(Kit.Metal, { CanCollide = false }))
	end
end

local function roof(m: Model, cf: CFrame, depth: number, title: string, trim: Color3, wall: Color3, neon: boolean, gold: boolean)
	-- Glasdach, durch das man von oben hineinsieht
	Kit.box(m, cf * CFrame.new(0, 0.1, -depth / 2), Vector3.new(W, 0.3, depth), Color3.fromRGB(180, 200, 240), { Material = Enum.Material.Glass, Transparency = 0.8 })
	for _, side in { -1, 1 } do
		Kit.box(m, cf * CFrame.new(side * (W / 2 + 0.5), 0.9, -depth / 2), Vector3.new(1.8, 1.8, depth + 2), wall)
		Kit.box(m, cf * CFrame.new(side * (W / 2 + 0.5), 1.9, -depth / 2), Vector3.new(2.4, 0.4, depth + 3), trim, Kit.Metal)
	end
	Kit.box(m, cf * CFrame.new(0, 0.9, -depth - 0.5), Vector3.new(W + 2, 1.8, 1.8), wall)
	Kit.box(m, cf * CFrame.new(0, 1.9, -depth - 0.5), Vector3.new(W + 4, 0.4, 2.4), trim, Kit.Metal)

	-- gestufter Giebel im Art-déco-Stil
	Kit.box(m, cf * CFrame.new(0, 1.5, 0.5), Vector3.new(W + 2, 3, 1.6), wall)
	Kit.box(m, cf * CFrame.new(0, 3.1, 0.6), Vector3.new(W + 3, 0.4, 2.2), trim, Kit.Metal)
	Kit.box(m, cf * CFrame.new(0, 6.6, 0.2), Vector3.new(46, 7, 1.2), wall)
	Kit.box(m, cf * CFrame.new(0, 10.3, 0.3), Vector3.new(46.8, 0.5, 1.8), trim, Kit.Metal)
	Kit.box(m, cf * CFrame.new(0, 11.6, 0.2), Vector3.new(24, 2.2, 1.2), wall)
	Kit.box(m, cf * CFrame.new(0, 12.9, 0.3), Vector3.new(24.8, 0.5, 1.8), trim, Kit.Metal)
	for _, x in { -20, 20 } do
		Kit.box(m, cf * CFrame.new(x, 11.5, 0.3), Vector3.new(1, 2.4, 1), trim, Kit.Metal)
		Kit.ball(m, cf * CFrame.new(x, 13.4, 0.3), 1.8, if neon then Theme.pink else trim, if neon then Kit.Neon else Kit.Metal)
	end

	local board = Kit.box(m, cf * CFrame.new(0, 6.7, 1.1), Vector3.new(42, 5.6, 0.6), Theme.night, { Name = "Schild" })
	local gui = Kit.surface(board, Enum.NormalId.Back, 25)
	gui.MaxDistance = 700
	Kit.neonText(gui, title, UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.92, 0.84))
	local icons = Kit.box(m, cf * CFrame.new(0, 11.6, 0.9), Vector3.new(16, 1.9, 0.3), wall)
	Kit.neonText(Kit.surface(icons, Enum.NormalId.Back, 25), "🕹️ 👾 🏁 🚀")
	for i = 0, 20 do
		for _, y in { 3.7, 9.7 } do
			Kit.ball(m, cf * CFrame.new(-21 + i * 2.1, y, 1.4), 0.55, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
		end
	end
	if neon then
		for _, x in { -21.6, 21.6 } do
			Kit.box(m, cf * CFrame.new(x, 6.7, 1.4), Vector3.new(0.35, 6.4, 0.3), Theme.cyan, Kit.Neon)
		end
	end
	if gold then
		for _, x in { -26, 26 } do
			Kit.cylinder(m, cf * CFrame.new(x, 4.5, -4), 5, 7.5, Theme.marble, Kit.Marble)
			Kit.cylinder(m, cf * CFrame.new(x, 7.2, -4), 0.6, 8.4, Theme.gold, Kit.Metal)
			Kit.ball(m, cf * CFrame.new(x, 7.6, -4), 7.4, Theme.gold, Kit.with(Kit.Metal, { Reflectance = 0.3 }))
			Kit.cylinder(m, cf * CFrame.new(x, 13, -4), 4, 0.4, Theme.gold, Kit.Metal)
			-- Lichtkegel in den Himmel
			Kit.cylinder(m, cf * CFrame.new(x, 60, -12) * CFrame.Angles(-0.12, 0, -math.sign(x) * 0.16), 110, 3, Theme.goldLight, Kit.with(Kit.Neon, { Transparency = 0.9, CanQuery = false, CanTouch = false }))
		end
	end
end

-- Lift aus Glas in der Mitte hinten: Gäste schweben, Spieler nutzen den Knopf
local function lift(m: Model, cf: CFrame, floors: number, onLift: (Player, number) -> ())
	Kit.cylinder(m, cf * CFrame.new(0, floors * H / 2, Config.LiftZ), floors * H, 6.4, Color3.fromRGB(150, 220, 255), { Material = Enum.Material.Glass, Transparency = 0.8, CanCollide = false, CanQuery = false, CastShadow = false })
	for level = 1, floors do
		local base = cf * CFrame.new(0, (level - 1) * H, Config.LiftZ)
		Kit.cylinder(m, base * CFrame.new(0, 0.2, 0), 0.25, 6.8, Theme.gold, Kit.with(Kit.Metal, { CanCollide = false }))
		local disc = Kit.cylinder(m, base * CFrame.new(0, 0.3, 0), 0.2, 5.6, Theme.cyan, Kit.with(Kit.Neon, { Transparency = 0.25 }))
		Kit.cylinder(m, base * CFrame.new(0, H - 1.6, 0), 0.4, 6.8, Theme.gold, Kit.with(Kit.Metal, { CanCollide = false }))
		for index, step in { 1, -1 } do
			local target = level + step
			if target >= 1 and target <= floors then
				local anchor = Kit.box(m, disc.CFrame.Rotation + (base * Vector3.new(if step == 1 then 1.4 else -1.4, 3, 1)), Vector3.one * 0.5, Theme.cyan, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
				local prompt = Instance.new("ProximityPrompt")
				prompt.ActionText = if step == 1 then "Nach oben" else "Nach unten"
				prompt.ObjectText = `Etage {target}`
				prompt.KeyboardKeyCode = if index == 1 then Enum.KeyCode.E else Enum.KeyCode.Q
				prompt.GamepadKeyCode = if index == 1 then Enum.KeyCode.ButtonX else Enum.KeyCode.ButtonY
				prompt.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
				prompt.MaxActivationDistance = 6
				prompt.RequiresLineOfSight = false
				prompt.UIOffset = Vector2.new(0, if index == 1 then -40 else 40)
				prompt.Parent = anchor
				prompt.Triggered:Connect(function(player)
					onLift(player, target)
				end)
			end
		end
	end
end

local function stairwell(m: Model, cf: CFrame, floors: number)
	Kit.box(m, cf * CFrame.new(0, -0.35, -ROOM - STAIRS / 2), Vector3.new(W, 0.9, STAIRS), Theme.marble, Kit.Marble)
	for level = 1, floors do
		local base = cf * CFrame.new(0, (level - 1) * H, 0)
		-- ungerade Treppen gehen nach rechts oben, gerade zurück nach links
		if level < floors then
			flight(m, base, LANES[(level - 1) % 2 + 1], if level % 2 == 1 then 1 else -1)
		end
		if level > 1 then
			local arrival = if level % 2 == 0 then 1 else -1
			for _, side in { -1, 1 } do
				Kit.box(m, base * CFrame.new(side * (STAIR_X + W / 2) / 2, -0.35, -ROOM - STAIRS / 2), Vector3.new(W / 2 - STAIR_X, 0.9, STAIRS), Theme.marble, Kit.Marble)
			end
			rail(m, base * CFrame.new(0, 0, -ROOM + 0.2), STAIR_X * 2)
			rail(m, base * CFrame.new(-arrival * STAIR_X, 0, -ROOM - STAIRS / 2) * CFrame.Angles(0, math.pi / 2, 0), STAIRS)
			if level == floors then
				rail(m, base * CFrame.new(arrival * STAIR_X, 0, LANES[(level - 1) % 2 + 1]) * CFrame.Angles(0, math.pi / 2, 0), 8)
			end
		end
		for _, x in { -W / 2 + 3, W / 2 - 3 } do
			Kit.plant(m, base * CFrame.new(x, 0.1, -ROOM - STAIRS + 3))
		end
	end
end

export type Options = {
	floors: number,
	title: string,
	neon: boolean,
	gold: boolean,
	onLift: (Player, number) -> (),
}

function Building.build(cf: CFrame, options: Options): Model
	local m = Kit.model("Gebaeude")
	local floors = options.floors
	local depth = if floors > 1 then ROOM + STAIRS else ROOM
	local trim = if options.gold then Theme.gold else Theme.silver
	local wall = if options.gold then Color3.fromRGB(112, 74, 44) else Theme.plum

	for level = 1, floors do
		local base = cf * CFrame.new(0, (level - 1) * H, 0)
		floorSlab(m, base, level)
		sideWalls(m, base, level, depth, trim, wall)
		facade(m, base, level, trim, wall, options.neon)
		Kit.box(m, base * CFrame.new(0, H / 2, -depth - 0.5), Vector3.new(W + 2, H, 1), wall, { Name = "Rueckwand" })
		Kit.box(m, base * CFrame.new(0, 3.7, -depth + 0.1), Vector3.new(W, 0.3, 0.4), trim, Kit.Metal)
		for i, x in { -20, -10, 10, 20 } do
			local art = POSTERS[(i + level * 3) % #POSTERS + 1]
			poster(m, base * CFrame.new(x, 8.5, -depth + 0.2) * CFrame.Angles(0, math.pi, 0), art[1], art[2], CONFETTI[(i + level) % #CONFETTI + 1])
		end
		for _, z in { -13, -31 } do
			-- Unterzüge mit warmer Lichtleiste und Kronleuchter
			Kit.box(m, base * CFrame.new(0, H - 1.2, z), Vector3.new(W, 1, 1.4), wall, { CanCollide = false })
			Kit.box(m, base * CFrame.new(0, H - 1.8, z), Vector3.new(W - 2, 0.15, 0.5), Theme.warm, Kit.Neon)
			ringLamp(m, base * CFrame.new(0, H - 1.8, z), FLOORS[level].accent)
		end
		for _, x in { -W / 2 + 2.6, W / 2 - 2.6 } do
			Kit.plant(m, base * CFrame.new(x, 0.1, -2.8))
		end
	end
	marquee(m, cf, trim)
	Kit.box(m, cf * CFrame.new(0, 6, 2), Vector3.new(14.4, 12, 3), Theme.night, { Name = "Autosperre", CollisionGroup = "Autosperre", Transparency = 1, CanTouch = false, CanQuery = false, CastShadow = false })
	roof(m, cf * CFrame.new(0, floors * H, 0), depth, options.title, trim, wall, options.neon, options.gold)
	if floors > 1 then
		stairwell(m, cf, floors)
		lift(m, cf, floors, options.onLift)
	end
	return m
end

-- Tafel über der Arcade, von der ganzen Straße aus lesbar
function Building.board(cf: CFrame, height: number): (Part, { TextLabel })
	local anchor = Kit.box(nil, cf * CFrame.new(0, height, 0), Vector3.one, Theme.gold, { Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Name = "Tafel" })
	local gui = Instance.new("BillboardGui")
	gui.Name = "Fortschritt"
	gui.Size = UDim2.fromScale(28, 7.5)
	gui.MaxDistance = 700
	gui.LightInfluence = 0
	local card = Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 0.2)
	card.BackgroundTransparency = 0.12
	Kit.gradient(card, Theme.plum, Theme.night)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.cyan
	stroke.Thickness = 2
	stroke.Parent = card
	local name = Kit.neonText(card, "", UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.46))
	local stats = Kit.label(card, "", Theme.green, UDim2.fromScale(0.05, 0.56), UDim2.fromScale(0.9, 0.34))
	gui.Parent = anchor
	return anchor, { name, stats }
end

-- Schilder hängen an einem geraden Anker: der Versatz dreht sich sonst mit dem gekippten Zylinder mit
local function signAnchor(m: Model, cf: CFrame, height: number): BasePart
	return Kit.box(m, cf * CFrame.new(0, height, 0), Vector3.new(0.2, 0.2, 0.2), Theme.night, { Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Name = "Schildanker" })
end

-- Kaufplatte mit Leuchtring und Preiskarte
function Building.pad(cf: CFrame, name: string, price: string, hint: string?, icon: string, small: boolean?): (Model, BasePart)
	local m = Kit.model("Kaufplatte")
	local s = if small then 0.66 else 1
	Kit.cylinder(m, cf * CFrame.new(0, 0.12, 0), 0.24, 6.6 * s, Theme.silver, Kit.with(Kit.Metal, { CanCollide = false }))
	Kit.cylinder(m, cf * CFrame.new(0, 0.2, 0), 0.24, 6.1 * s, if small then Theme.goldLight else Theme.cyan, Kit.Neon)
	Kit.cylinder(m, cf * CFrame.new(0, 0.24, 0), 0.24, 5.6 * s, Theme.night, { CanCollide = false })
	local plate = Kit.cylinder(m, cf * CFrame.new(0, 0.3, 0), 0.24, 4.9 * s, Theme.green, Kit.with(Kit.Neon, { Name = "Platte" }))
	local gui = Instance.new("BillboardGui")
	gui.Name = "Preis"
	gui.Size = UDim2.fromScale(8.5 * s, 4.2 * s)
	gui.MaxDistance = if small then 65 else 90
	gui.LightInfluence = 0
	local card = Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.96, 0.96), 0.14)
	card.BackgroundTransparency = 0.06
	Kit.gradient(card, Theme.plumLight, Theme.night)
	Kit.gradient(Kit.stroke(card, Color3.new(1, 1, 1), 2.5), Theme.cyan, Theme.pink, 20)
	Kit.label(card, icon, Theme.white, UDim2.fromScale(0.03, 0.1), UDim2.fromScale(0.24, 0.42))
	Kit.label(card, name, Theme.white, UDim2.fromScale(0.28, 0.08), UDim2.fromScale(0.68, 0.28))
	Kit.label(card, hint or "Neues Gerät", Theme.cyan, UDim2.fromScale(0.28, 0.36), UDim2.fromScale(0.68, 0.18))
	local tag = Kit.frame(card, Color3.new(1, 1, 1), UDim2.fromScale(0.08, 0.6), UDim2.fromScale(0.84, 0.32), 0.4)
	Kit.gradient(tag, Color3.fromRGB(120, 240, 150), Color3.fromRGB(36, 160, 84))
	Kit.stroke(Kit.label(tag, price, Theme.white, UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.84)), Color3.fromRGB(16, 80, 44), 1.5)
	gui.Parent = signAnchor(m, cf, 4.4 * s)
	return m, plate
end

-- Leuchtkreis und Betrag vor der Kasse. Der Name "Kasse" blendet das Schild bei fremden Arcades aus.
function Building.registerSign(m: Model, cf: CFrame): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Name = "Kasse"
	gui.Size = UDim2.fromScale(7.5, 3)
	gui.MaxDistance = 110
	gui.LightInfluence = 0
	local card = Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.96, 0.96), 0.16)
	card.BackgroundTransparency = 0.06
	Kit.gradient(card, Theme.plumLight, Theme.night)
	Kit.gradient(Kit.stroke(card, Color3.new(1, 1, 1), 2.5), Theme.goldLight, Theme.pink, 20)
	Kit.label(card, "💰", Theme.white, UDim2.fromScale(0.04, 0.12), UDim2.fromScale(0.2, 0.5))
	local amount = Kit.label(card, "0 $", Theme.goldLight, UDim2.fromScale(0.26, 0.08), UDim2.fromScale(0.7, 0.56))
	Kit.stroke(amount, Theme.night, 2)
	Kit.label(card, "Hier Geld abholen", Theme.green, UDim2.fromScale(0.08, 0.68), UDim2.fromScale(0.84, 0.24))
	gui.Parent = signAnchor(m, cf * CFrame.new(0, 0, -2), 12.4) -- hoch genug, damit es an der Kasse nicht die Sicht verdeckt
	return amount
end

-- Was später kommt: grauer Ring und ein kleines Preisschild mit Schloss
function Building.preview(cf: CFrame, name: string, price: string, icon: string): Model
	local m = Kit.model("Vorschau")
	local ghost = { Transparency = 0.55, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
	Kit.cylinder(m, cf * CFrame.new(0, 0.1, 0), 0.2, 4.4, Theme.silver, ghost)
	Kit.cylinder(m, cf * CFrame.new(0, 0.14, 0), 0.2, 3.8, Theme.night, ghost)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Preis"
	gui.Size = UDim2.fromScale(5.4, 1.9)
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	local card = Kit.frame(gui, Theme.night, UDim2.fromScale(0.02, 0.04), UDim2.fromScale(0.96, 0.92), 0.24)
	card.BackgroundTransparency = 0.25
	Kit.stroke(card, Theme.plumLight, 1.5)
	Kit.label(card, icon, Theme.white, UDim2.fromScale(0.03, 0.14), UDim2.fromScale(0.2, 0.72))
	Kit.label(card, name, Theme.white, UDim2.fromScale(0.25, 0.08), UDim2.fromScale(0.71, 0.4))
	Kit.label(card, "🔒 " .. price, Theme.goldLight, UDim2.fromScale(0.25, 0.5), UDim2.fromScale(0.71, 0.42))
	gui.Parent = signAnchor(m, cf, 2.7)
	return m
end

-- Leuchtender Zielring für Gästefahrten
function Building.marker(cf: CFrame, text: string): Model
	local m = Kit.model("Fahrziel")
	local soft = Kit.with(Kit.Neon, { Transparency = 0.45, CanTouch = false, CanQuery = false })
	Kit.cylinder(m, cf * CFrame.new(0, 0.2, 0), 0.3, 18, Theme.goldLight, Kit.with(soft, { Name = "Ziel" }))
	Kit.cylinder(m, cf * CFrame.new(0, 9, 0), 18, 16, Theme.gold, Kit.with(soft, { Transparency = 0.88 }))
	local gui = Instance.new("BillboardGui")
	gui.Name = "Fahrschild"
	gui.Size = UDim2.new(0, 210, 0, 44)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	local card = Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 0.3)
	Kit.gradient(card, Theme.plumLight, Theme.night)
	Kit.label(card, text, Theme.goldLight, UDim2.fromScale(0.06, 0.18), UDim2.fromScale(0.88, 0.64))
	gui.Parent = signAnchor(m, cf, 13)
	return m
end

return Building
