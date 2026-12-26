--!strict
-- Spielgeräte. `cf` steht auf dem Boden, vorne (-z) stehen oder sitzen die Gäste.
-- Was die Clients bewegen, erkennen sie am Namen: Figur (Bild auf dem Schirm),
-- Kachel (Tanzfeld), Puck, Rad und RadMitte (Drehung), Birne (Lauflicht).
local Shared = game:GetService("ReplicatedStorage").Shared
local Figure = require(Shared.Figure)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local Stations = {}

local rgb = Color3.fromRGB
local PURE = Color3.new(1, 1, 1)
local SOFT = { CanCollide = false }
local METAL = Kit.with(Kit.Metal, SOFT)
local GLOSS = { Reflectance = 0.08 }
local GLASS = { Material = Enum.Material.Glass, Transparency = 0.6, CanCollide = false, CastShadow = false }

type Game = { title: string, hero: string, foe: string, body: Color3, glow: Color3, sky: Color3 }

local GAMES: { Game } = {
	{ title = "STERNENJÄGER", hero = "🚀", foe = "👾", body = rgb(48, 70, 200), glow = Theme.cyan, sky = rgb(30, 30, 110) },
	{ title = "TURBO RALLYE", hero = "🏎️", foe = "🏁", body = rgb(214, 44, 58), glow = rgb(255, 196, 60), sky = rgb(120, 40, 60) },
	{ title = "MONSTER MIX", hero = "👻", foe = "🍄", body = rgb(126, 52, 196), glow = Theme.pink, sky = rgb(70, 20, 110) },
	{ title = "DINO SPRUNG", hero = "🦖", foe = "🌵", body = rgb(36, 148, 88), glow = rgb(160, 255, 110), sky = rgb(20, 90, 80) },
	{ title = "BLOCK PARTY", hero = "🟦", foe = "🟧", body = rgb(240, 132, 32), glow = rgb(255, 230, 90), sky = rgb(120, 60, 30) },
	{ title = "NINJA LAUF", hero = "🥷", foe = "🏯", body = rgb(44, 46, 62), glow = rgb(255, 70, 70), sky = rgb(90, 26, 50) },
	{ title = "TIEFSEE", hero = "🐙", foe = "🐠", body = rgb(20, 138, 170), glow = rgb(90, 255, 230), sky = rgb(10, 70, 130) },
	{ title = "ROBO BOXEN", hero = "🤖", foe = "⚡", body = rgb(220, 60, 140), glow = rgb(120, 220, 255), sky = rgb(110, 24, 84) },
}
local LEGEND: Game = { title = "LEGENDE", hero = "🐲", foe = "⭐", body = Theme.gold, glow = Theme.goldLight, sky = rgb(120, 70, 20) }
local FLYER: Game = { title = "FLIPPER", hero = "⚪", foe = "🌟", body = rgb(40, 40, 60), glow = Theme.pink, sky = rgb(60, 30, 130) }
local RACE: Game = { title = "GRAND PRIX", hero = "🏎️", foe = "🌴", body = Theme.red, glow = Theme.cyan, sky = rgb(70, 140, 230) }
local VR: Game = { title = "VR-WELTEN", hero = "🐉", foe = "🏰", body = Theme.plumLight, glow = Theme.pink, sky = rgb(90, 40, 170) }
local SPACE: Game = { title = "GALAXIE", hero = "🛸", foe = "🪐", body = Theme.silver, glow = Theme.cyan, sky = rgb(20, 16, 70) }

local function levelTrim(level: number): Color3
	return if level >= 10 then Theme.gold elseif level >= 5 then Theme.silver else Theme.bronze
end

-- Bildschirm mit laufendem Spiel: Himmel, Sterne, Gegner oben, Held unten
local function screen(m: Model, cf: CFrame, width: number, height: number, info: Game, foes: number)
	local part = Kit.box(m, cf, Vector3.new(width, height, 0.1), Theme.night, SOFT)
	part.Name = "Bildschirm"
	local gui = Kit.surface(part, Enum.NormalId.Front, 40)
	gui.ClipsDescendants = true
	gui.MaxDistance = 130
	Kit.gradient(Kit.frame(gui, PURE, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), info.sky, Theme.night, 90)
	for i = 1, 9 do
		Kit.frame(gui, if i % 3 == 0 then info.glow else PURE, UDim2.fromScale((i * 0.37) % 0.94 + 0.02, (i * 0.23) % 0.7 + 0.12), UDim2.fromOffset(4, 4))
	end
	local ground = Kit.frame(gui, PURE, UDim2.fromScale(0, 0.86), UDim2.fromScale(1, 0.14))
	Kit.gradient(ground, info.glow, info.sky, 90)
	local w = 0.3 * height / width
	local function sprite(text: string, x: number, y: number, size: number, reach: number, pace: number)
		local face = Kit.label(gui, text, PURE, UDim2.fromScale(x - w * size / 2, y), UDim2.fromScale(w * size, 0.3 * size))
		face.Name = "Figur"
		face:SetAttribute("Weite", reach)
		face:SetAttribute("Tempo", pace)
	end
	for i = 1, foes do
		sprite(info.foe, i / (foes + 1), 0.2 + i % 2 * 0.12, 0.75, 0.09, 1.6)
	end
	sprite(info.hero, 0.5, 0.56, 1.1, 0.3, 2.3)
	Kit.label(gui, "PUNKTE 12500", PURE, UDim2.fromScale(0.04, 0.03), UDim2.fromScale(0.5, 0.11)).TextXAlignment = Enum.TextXAlignment.Left
	Kit.label(gui, "❤❤❤", rgb(255, 90, 110), UDim2.fromScale(0.68, 0.03), UDim2.fromScale(0.28, 0.11))
end

-- leuchtendes Namensschild, von vorne lesbar
local function sign(m: Model, cf: CFrame, width: number, height: number, text: string, color: Color3)
	Kit.box(m, cf * CFrame.new(0, 0, 0.06), Vector3.new(width + 0.24, height + 0.24, 0.16), color, Kit.Neon)
	local plate = Kit.box(m, cf * CFrame.new(0, 0, -0.06), Vector3.new(width, height, 0.14), Theme.night, SOFT)
	local gui = Kit.surface(plate, Enum.NormalId.Front, 40)
	Kit.gradient(Kit.frame(gui, PURE, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), color:Lerp(Theme.night, 0.35), Theme.night, 90)
	Kit.neonText(gui, text, UDim2.fromScale(0.05, 0.12), UDim2.fromScale(0.9, 0.76))
end

local function stool(m: Model, cf: CFrame, trim: Color3, color: Color3)
	Kit.cylinder(m, cf * CFrame.new(0, 0.12, 0), 0.24, 1.9, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 1.2, 0), 2.1, 0.35, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 0.95, 0), 0.12, 1.2, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 2.15, 0), 0.25, 1.95, color, Kit.Neon)
	Kit.cylinder(m, cf * CFrame.new(0, 2.4, 0), 0.4, 1.8, Theme.black, Kit.with(Kit.Fabric, SOFT))
end

local function crew(m: Model, cf: CFrame, look: number, top: Color3, angles: { number }?)
	Figure.static(m, cf, {
		skin = ({ rgb(240, 200, 168), rgb(196, 142, 104), rgb(120, 80, 56) })[look % 3 + 1],
		top = top,
		bottom = rgb(44, 52, 86),
		hair = ({ rgb(44, 30, 26), rgb(206, 160, 90), rgb(26, 24, 30) })[look % 3 + 1],
		hairStyle = if look % 2 == 0 then 5 else 2,
		suit = false,
	}, angles)
end

-- Traverse mit zwei Leuchtröhren über großen Geräten
local function rig(m: Model, cf: CFrame, width: number, color: Color3)
	for _, x in { -width / 2, width / 2 } do
		Kit.cylinder(m, cf * CFrame.new(x, 12.5, 0), 4.6, 0.12, Theme.silver, METAL)
	end
	Kit.box(m, cf * CFrame.new(0, 10.3, 0), Vector3.new(width + 1.6, 0.3, 1.5), Theme.black, METAL)
	local tube = Kit.box(m, cf * CFrame.new(0, 10.08, 0), Vector3.new(width + 1, 0.16, 0.8), Theme.warm, Kit.Neon)
	for _, z in { -0.8, 0.8 } do
		Kit.box(m, cf * CFrame.new(0, 10.3, z), Vector3.new(width + 1.6, 0.18, 0.14), color, Kit.Neon)
	end
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Bottom
	light.Angle = 115
	light.Range = 15
	light.Brightness = 0.8
	light.Color = Theme.lamp
	light.Parent = tube
end

-- Automat mit geschwungener Seitenwand und leuchtender Kante
local function cabinet(m: Model, cf: CFrame, trim: Color3, info: Game, s: number)
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x * s, y * s, z * s)
	end
	local function size(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z) * s
	end
	local dark = info.body:Lerp(Theme.black, 0.55)
	-- Korpus
	Kit.box(m, at(0, 1.75, 0.45), size(3.8, 3.1, 3.2), Theme.black, GLOSS)
	Kit.box(m, at(0, 5.6, 1.4), size(3.8, 5, 1.4), Theme.black, GLOSS)
	Kit.box(m, at(0, 7.65, 0.5), size(3.8, 1.7, 3.1), dark, GLOSS)
	Kit.box(m, at(0, 0.12, 0.4), size(4.5, 0.24, 3.6), trim, Kit.Metal)
	for _, x in { -2.05, 2.05 } do
		Kit.box(m, at(x, 1.75, 0.4), size(0.3, 3.1, 3.4), info.body, GLOSS)
		Kit.box(m, at(x, 3.1, 0.05), size(0.3, 0.9, 4.1), info.body, GLOSS)
		Kit.box(m, at(x, 5.1, 0.95), size(0.3, 3.2, 2.3), info.body, GLOSS)
		Kit.wedge(m, at(x, 6.35, -0.7), size(0.3, 0.7, 1), info.body, Kit.with(GLOSS, { CFrame = at(x, 6.35, -0.7) * CFrame.Angles(math.pi, 0, 0), CanCollide = false }))
		Kit.box(m, at(x, 7.65, 0.45), size(0.3, 1.9, 3.3), info.body, GLOSS)
		-- Leuchtkante
		local edge = { { 0.25, -1.36, 2.66, -1.36 }, { 2.66, -2.05, 3.58, -2.05 }, { 3.58, -2.05, 3.58, -0.26 }, { 3.58, -0.26, 6, -0.26 }, { 6, -0.26, 6.7, -1.26 }, { 6.7, -1.26, 8.62, -1.26 }, { 8.62, -1.26, 8.62, 2.1 } }
		for _, e in edge do
			Kit.tube(m, at(x, e[1], e[2]).Position, at(x, e[3], e[4]).Position, 0.13 * s, info.glow)
		end
		-- Zierstreifen auf der Seitenwand
		local out = math.sign(x) * 0.17
		for i = 0, 1 do
			Kit.box(m, at(x + out, 2.2 + i * 0.75, 0.5) * CFrame.Angles(-0.5, 0, 0), size(0.05, 0.34, 3), if i == 0 then info.glow else trim, SOFT)
		end
	end
	-- Namensschild, Bildschirm mit Rahmen, Lautsprecher
	sign(m, at(0, 7.7, -1.12), 3.5 * s, 1.35 * s, info.title, info.glow)
	Kit.box(m, at(0, 5.2, 0.55) * CFrame.Angles(0.14, 0, 0), size(3.8, 2.9, 0.4), rgb(16, 16, 22), SOFT)
	screen(m, at(0, 5.2, 0.32) * CFrame.Angles(0.14, 0, 0), 3.4 * s, 2.5 * s, info, 3)
	for i = -3, 3 do
		Kit.box(m, at(i * 0.4, 6.78, -0.9), size(0.2, 0.06, 0.5), trim, METAL)
	end
	-- Bedienpult mit zwei Joysticks und Knöpfen
	local deck = at(0, 3.55, -1.05) * CFrame.Angles(-0.16, 0, 0)
	Kit.box(m, deck, size(3.8, 0.2, 1.9), dark, SOFT)
	Kit.box(m, deck * CFrame.new(0, 0.11 * s, 0), size(3.5, 0.03, 1.6), Theme.night, SOFT)
	for _, x in { -1.25, 0.65 } do
		Kit.cylinder(m, deck * CFrame.new(x * s, 0.16 * s, 0.1 * s), 0.1 * s, 0.6 * s, trim, METAL)
		Kit.cylinder(m, deck * CFrame.new(x * s, 0.45 * s, 0.1 * s), 0.6 * s, 0.14 * s, Theme.silver, METAL)
		Kit.ball(m, deck * CFrame.new(x * s, 0.82 * s, 0.1 * s), 0.44 * s, if x < 0 then Theme.red else info.glow, Kit.with(SOFT, { Reflectance = 0.15 }))
		for i, color in { Theme.cyan, Theme.goldLight, Theme.green } do
			Kit.cylinder(m, deck * CFrame.new((x + 0.3 + i * 0.24) * s, 0.16 * s, (0.35 - i * 0.2) * s), 0.1 * s, 0.22 * s, color, Kit.Neon)
		end
	end
	-- Frontklappe mit Startknöpfen
	Kit.box(m, at(0, 1.45, -1.2), size(2.3, 1.9, 0.1), trim, METAL)
	Kit.box(m, at(0, 1.45, -1.25), size(2.1, 1.7, 0.1), dark, SOFT)
	for _, x in { -0.5, 0.5 } do
		Kit.disc(m, at(x, 1.65, -1.32), 0.08 * s, 0.5 * s, info.glow, Kit.Neon)
	end
	Kit.box(m, at(0, 0.95, -1.32), size(1.4, 0.16, 0.06), trim, METAL)
end

local BUILD: { [string]: (Model, CFrame, Color3, number) -> () } = {
	arcade = function(m, cf, trim, variant)
		local info = GAMES[(variant - 1) % #GAMES + 1]
		cabinet(m, cf, trim, info, 1)
		stool(m, cf * CFrame.new(0, 0, -3.6), trim, info.glow)
	end,
	retro = function(m, cf, trim)
		cabinet(m, cf, trim, LEGEND, 1.25)
		stool(m, cf * CFrame.new(0, 0, -4.3), Theme.gold, Theme.goldLight)
		-- Stern über dem Automaten
		local star = cf * CFrame.new(0, 12.4, 0.4)
		for i = 0, 4 do
			Kit.wedge(m, star * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0.27, 0.95, 0), Vector3.new(0.3, 1.3, 0.55), Theme.gold, Kit.with(METAL, { Reflectance = 0.25, CFrame = star * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0.27, 0.95, 0) * CFrame.Angles(0, math.pi / 2, 0) }))
			Kit.wedge(m, star, Vector3.new(0.3, 1.3, 0.55), Theme.goldLight, Kit.with(METAL, { Reflectance = 0.25, CFrame = star * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(-0.27, 0.95, 0) * CFrame.Angles(0, -math.pi / 2, 0) }))
		end
		Kit.light(Kit.ball(m, star, 0.8, Theme.goldLight, Kit.Neon), Theme.goldLight, 12, 0.4)
	end,
	hockey = function(m, cf, trim)
		for _, x in { -4.6, 4.6 } do
			Kit.rounded(m, cf * CFrame.new(x, 1.1, 0), Vector3.new(2, 2.2, 4.4), 0.5, Theme.black, Kit.Metal)
			Kit.box(m, cf * CFrame.new(x, 0.15, 0), Vector3.new(2.6, 0.3, 5), trim, Kit.Metal)
		end
		Kit.rounded(m, cf * CFrame.new(0, 2.6, 0), Vector3.new(13.6, 1.3, 7), 1.2, rgb(34, 58, 170), GLOSS)
		Kit.rounded(m, cf * CFrame.new(0, 2.35, 0), Vector3.new(13.8, 0.2, 7.2), 1.3, Theme.cyan, Kit.Neon)
		Kit.rounded(m, cf * CFrame.new(0, 3.4, 0), Vector3.new(13.8, 0.35, 7.2), 1.3, trim, Kit.Metal)
		Kit.rounded(m, cf * CFrame.new(0, 3.5, 0), Vector3.new(12.6, 0.22, 6), 0.8, rgb(236, 244, 255), Kit.with(SOFT, { Reflectance = 0.12 }))
		local ice = Kit.box(m, cf * CFrame.new(0, 3.62, 0), Vector3.new(12.4, 0.03, 5.6), rgb(236, 244, 255), SOFT)
		local gui = Kit.surface(ice, Enum.NormalId.Top, 30)
		gui.MaxDistance = 110
		Kit.frame(gui, rgb(236, 244, 255), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
		Kit.frame(gui, Theme.red, UDim2.fromScale(0.495, 0), UDim2.fromScale(0.01, 1))
		for _, x in { 0.2, 0.8 } do
			Kit.frame(gui, rgb(40, 110, 230), UDim2.fromScale(x - 0.004, 0), UDim2.fromScale(0.008, 1))
		end
		for _, spot in { { 0.5, 0.34 }, { 0, 0.5 }, { 1, 0.5 } } do
			local ring = Kit.frame(gui, PURE, UDim2.fromScale(spot[1] - spot[2] * 5.6 / 12.4 / 2, 0.5 - spot[2] / 2), UDim2.fromScale(spot[2] * 5.6 / 12.4, spot[2]), 0.5)
			ring.BackgroundTransparency = 1
			Kit.stroke(ring, if spot[1] == 0.5 then Theme.red else rgb(40, 110, 230), 5)
		end
		for _, x in { -6.35, 6.35 } do -- Tore
			Kit.box(m, cf * CFrame.new(x, 3.62, 0), Vector3.new(0.5, 0.12, 2.6), Theme.black, SOFT)
			Kit.box(m, cf * CFrame.new(x * 1.09, 2.9, 0), Vector3.new(0.12, 0.6, 2.6), Theme.pink, Kit.Neon)
		end
		for i, spot in { { -4.5, -1.9 }, { 0, -1.9 }, { 4.5, -1.9 }, { -2.2, 1.9 }, { 2.2, 1.9 } } do
			local color = if i <= 3 then Theme.red else rgb(30, 160, 255)
			Kit.cylinder(m, cf * CFrame.new(spot[1], 3.76, spot[2]), 0.24, 1, color, SOFT)
			Kit.cylinder(m, cf * CFrame.new(spot[1], 4.02, spot[2]), 0.4, 0.5, color, SOFT)
			Kit.ball(m, cf * CFrame.new(spot[1], 4.24, spot[2]), 0.5, color, SOFT)
		end
		Kit.cylinder(m, cf * CFrame.new(1.2, 3.72, 0.3), 0.14, 0.75, Theme.green, Kit.with(Kit.Neon, { Name = "Puck" }))
		-- Anzeigetafel am Rand
		for _, x in { -5.6, 5.6 } do
			Kit.cylinder(m, cf * CFrame.new(x, 5.6, 3.7), 4.6, 0.3, trim, METAL)
		end
		sign(m, cf * CFrame.new(0, 7.6, 3.7), 11, 1.9, "AIRHOCKEY   3 : 2", Theme.cyan)
		rig(m, cf, 10, Theme.cyan)
		crew(m, cf * CFrame.new(-2.2, 0.2, 5), 1, rgb(30, 160, 255), { 0, 0, 1.1, 0.8 })
		crew(m, cf * CFrame.new(2.2, 0.2, 5), 2, rgb(30, 160, 255), { 0, 0, 0.8, 1.2 })
	end,
	dance = function(m, cf, trim)
		-- Bühne mit drei Tanzfeldern vor den Schirmen
		Kit.rounded(m, cf * CFrame.new(0, 0.6, 1), Vector3.new(14, 1.2, 3.6), 0.7, Theme.black, Kit.Metal)
		Kit.rounded(m, cf * CFrame.new(0, 1.2, 1), Vector3.new(14.2, 0.16, 3.8), 0.8, trim, Kit.Metal)
		local arrows = { "◀", "▲", "▼", "▶" }
		local spots = { { 1.15, 0 }, { 0, 1.15 }, { 0, -1.15 }, { -1.15, 0 } }
		for index, x in { -4.5, 0, 4.5 } do
			local mat = cf * CFrame.new(x, 0.1, -5.2)
			local glow = ({ Theme.pink, Theme.cyan, Theme.green })[index]
			Kit.box(m, mat, Vector3.new(4, 0.16, 4), Theme.black, METAL)
			Kit.box(m, mat * CFrame.new(0, -0.02, 0), Vector3.new(4.2, 0.14, 4.2), glow, Kit.Neon)
			for i, spot in spots do
				local tile = Kit.box(m, mat * CFrame.new(spot[1], 0.1, spot[2]), Vector3.new(1.05, 0.08, 1.05), glow, Kit.with(Kit.Neon, { Name = "Kachel" }))
				local face = Kit.surface(tile, Enum.NormalId.Top, 30)
				face.MaxDistance = 60
				Kit.label(face, arrows[i], Theme.night, UDim2.fromScale(0.1, 0.1), UDim2.fromScale(0.8, 0.8)).Rotation = 180
			end
			for _, corner in { -1.15, 1.15 } do
				Kit.box(m, mat * CFrame.new(corner, 0.1, corner), Vector3.new(1.05, 0.06, 1.05), Theme.silver, METAL)
				Kit.box(m, mat * CFrame.new(corner, 0.1, -corner), Vector3.new(1.05, 0.06, 1.05), Theme.silver, METAL)
			end
			-- Haltebügel hinter der Matte
			Kit.box(m, mat * CFrame.new(0, 3, 2.2), Vector3.new(3.2, 0.24, 0.24), trim, METAL)
			for _, side in { -1.5, 1.5 } do
				Kit.cylinder(m, mat * CFrame.new(side, 1.5, 2.2), 3, 0.24, trim, METAL)
			end
			-- Schirm
			Kit.rounded(m, cf * CFrame.new(x, 4.6, 1.4), Vector3.new(4.1, 6.6, 1.4), 0.35, glow:Lerp(Theme.black, 0.55), GLOSS)
			Kit.box(m, cf * CFrame.new(x, 5.4, 0.68), Vector3.new(3.7, 3.4, 0.12), glow, Kit.Neon)
			local dance: Game = { title = "", hero = "🕺", foe = "⬆️", body = glow, glow = glow, sky = glow:Lerp(Theme.night, 0.5) }
			screen(m, cf * CFrame.new(x, 5.4, 0.58), 3.4, 3.1, dance, 3)
			for _, side in { -0.95, 0.95 } do -- Lautsprecher
				Kit.disc(m, cf * CFrame.new(x + side, 2.6, 0.66), 0.12, 1.5, trim, METAL)
				Kit.disc(m, cf * CFrame.new(x + side, 2.6, 0.6), 0.14, 1.2, Theme.black, SOFT)
				Kit.disc(m, cf * CFrame.new(x + side, 2.6, 0.54), 0.14, 0.45, glow, Kit.Neon)
			end
		end
		sign(m, cf * CFrame.new(0, 8.9, 0.8), 11, 1.7, "♪ TANZFIEBER ♪", Theme.pink)
		rig(m, cf * CFrame.new(0, 0.6, -4), 10, Theme.pink)
	end,
	racing = function(m, cf, trim)
		for index, x in { -4.5, 0, 4.5 } do
			local car = cf * CFrame.new(x, 0, 0)
			local paint = ({ Theme.red, rgb(30, 120, 240), rgb(255, 170, 30) })[index]
			Kit.box(m, car * CFrame.new(0, 0.3, -3.2), Vector3.new(3.4, 0.6, 7.4), Theme.black, METAL)
			Kit.box(m, car * CFrame.new(0, 0.3, -3.2), Vector3.new(3.7, 0.18, 7.6), Theme.cyan, Kit.Neon)
			-- Schalensitz
			Kit.rounded(m, car * CFrame.new(0, 1.9, -5.3), Vector3.new(2.5, 1.1, 2.3), 0.4, Theme.black, Kit.with(Kit.Fabric, SOFT))
			Kit.box(m, car * CFrame.new(0, 3.3, -6.45) * CFrame.Angles(0.12, 0, 0), Vector3.new(2.3, 2.4, 0.45), Theme.black, Kit.with(Kit.Fabric, SOFT))
			Kit.box(m, car * CFrame.new(0, 3.3, -6.72) * CFrame.Angles(0.12, 0, 0), Vector3.new(2.5, 2.6, 0.2), paint, SOFT)
			for _, side in { -1.3, 1.3 } do
				Kit.box(m, car * CFrame.new(side, 2.5, -5.4), Vector3.new(0.3, 1, 2.2), paint, SOFT)
			end
			-- Motorhaube, Räder, Lenkrad
			Kit.rounded(m, car * CFrame.new(0, 1.5, -1.4), Vector3.new(3.4, 1.9, 2.8), 0.5, paint, Kit.with(Kit.Metal, { Reflectance = 0.18 }))
			Kit.box(m, car * CFrame.new(0, 2.47, -1.4), Vector3.new(0.7, 0.06, 2.8), Theme.white, SOFT)
			for _, side in { -1.8, 1.8 } do
				Kit.disc(m, car * CFrame.new(side, 1.05, -1.5) * CFrame.Angles(0, math.pi / 2, 0), 0.6, 1.9, rgb(20, 20, 24), SOFT)
				Kit.disc(m, car * CFrame.new(side * 1.02, 1.05, -1.5) * CFrame.Angles(0, math.pi / 2, 0), 0.64, 1.1, trim, METAL)
			end
			local wheel = car * CFrame.new(0, 3.5, -3) * CFrame.Angles(0.45, 0, 0)
			Kit.disc(m, wheel, 0.2, 1.7, Theme.black, SOFT)
			Kit.disc(m, wheel * CFrame.new(0, 0, -0.04), 0.2, 1.25, trim, METAL)
			Kit.disc(m, wheel * CFrame.new(0, 0, -0.08), 0.2, 0.5, paint, SOFT)
			Kit.cylinder(m, wheel * CFrame.new(0, 0, 0.7) * CFrame.Angles(math.pi / 2, 0, 0), 1.3, 0.24, Theme.silver, METAL)
			-- Schirm
			Kit.box(m, car * CFrame.new(0, 3.4, 0.9), Vector3.new(1.2, 3.6, 0.8), Theme.black, Kit.Metal)
			Kit.rounded(m, car * CFrame.new(0, 5.9, 0.3), Vector3.new(4.2, 3, 0.7), 0.25, Theme.black, Kit.Metal)
			Kit.box(m, car * CFrame.new(0, 5.9, -0.08), Vector3.new(4, 2.8, 0.1), paint, Kit.Neon)
			screen(m, car * CFrame.new(0, 5.9, -0.16), 3.8, 2.6, RACE, 2)
		end
		sign(m, cf * CFrame.new(0, 8.6, 0.3), 9, 1.6, "🏁 GRAND PRIX 🏁", Theme.red)
		rig(m, cf * CFrame.new(0, 0, -3), 10, Theme.red)
		crew(m, cf * CFrame.new(7.1, 0.2, 1.6), 0, Theme.red, { 0, 0, 0.3, 2.5 })
	end,
	pinball = function(m, cf, trim)
		for index, x in { -4.5, 0, 4.5 } do
			local color = ({ rgb(120, 50, 200), rgb(20, 130, 190), rgb(220, 60, 120) })[index]
			local glow = ({ Theme.pink, Theme.cyan, Theme.goldLight })[index]
			local body = cf * CFrame.new(x, 3.1, -0.4) * CFrame.Angles(-0.1, 0, 0)
			for _, side in { -1.3, 1.3 } do
				Kit.box(m, cf * CFrame.new(x + side, 1.3, -2.8), Vector3.new(0.24, 2.6, 0.24), Theme.silver, METAL)
				Kit.box(m, cf * CFrame.new(x + side, 1.5, 2), Vector3.new(0.24, 3, 0.24), Theme.silver, METAL)
				Kit.box(m, body * CFrame.new(side * 1.12, 0.62, 0), Vector3.new(0.2, 0.2, 5.8), trim, METAL)
				Kit.box(m, body * CFrame.new(side * 1.17, -0.45, 0), Vector3.new(0.08, 0.14, 5.7), glow, Kit.Neon)
				Kit.disc(m, body * CFrame.new(side * 1.18, 0.15, -2.5) * CFrame.Angles(0, math.pi / 2, 0), 0.14, 0.36, Theme.red, Kit.Neon)
			end
			Kit.box(m, body, Vector3.new(3, 1.2, 5.8), color, GLOSS)
			local field = Kit.box(m, body * CFrame.new(0, 0.62, 0), Vector3.new(2.7, 0.04, 5.5), Theme.night, SOFT)
			local gui = Kit.surface(field, Enum.NormalId.Top, 30)
			gui.MaxDistance = 80
			gui.ClipsDescendants = true
			Kit.gradient(Kit.frame(gui, PURE, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), color, Theme.night, 60)
			for i, spot in { { 0.3, 0.28 }, { 0.68, 0.22 }, { 0.5, 0.45 }, { 0.22, 0.6 }, { 0.78, 0.6 } } do
				local bumper = Kit.frame(gui, ({ Theme.red, Theme.goldLight, Theme.cyan, Theme.green, Theme.pink })[i], UDim2.fromScale(spot[1] - 0.12, spot[2] - 0.06), UDim2.fromScale(0.24, 0.24 * 2.7 / 5.5), 0.5)
				Kit.stroke(bumper, PURE, 3)
			end
			for _, spot in { { 0.18, 28 }, { 0.54, -28 } } do
				local flipper = Kit.frame(gui, PURE, UDim2.fromScale(spot[1], 0.84), UDim2.fromScale(0.28, 0.035), 0.5)
				flipper.Rotation = spot[2]
			end
			local ball = Kit.label(gui, "⚪", PURE, UDim2.fromScale(0.44, 0.7), UDim2.fromScale(0.13, 0.07))
			ball.Name = "Figur"
			ball:SetAttribute("Weite", 0.3)
			ball:SetAttribute("Tempo", 3.4)
			for i, spot in { Vector3.new(-0.55, 0.85, 1.2), Vector3.new(0.5, 0.85, 1.5), Vector3.new(0, 0.85, 0.3) } do
				Kit.cylinder(m, body * CFrame.new(spot), 0.4, 0.5, ({ Theme.red, Theme.goldLight, Theme.cyan })[i], Kit.Neon)
			end
			Kit.box(m, body * CFrame.new(0, 1.05, 0), Vector3.new(2.7, 0.05, 5.5), rgb(200, 230, 255), Kit.with(GLASS, { Transparency = 0.8 }))
			-- Kopf mit Bild
			Kit.rounded(m, cf * CFrame.new(x, 5.9, 2.4), Vector3.new(3.5, 3.6, 1.2), 0.25, color, GLOSS)
			Kit.box(m, cf * CFrame.new(x, 5.9, 1.76), Vector3.new(3.3, 3.4, 0.1), glow, Kit.Neon)
			screen(m, cf * CFrame.new(x, 5.9, 1.68), 3, 3.1, { title = "", hero = ({ "🐲", "🚀", "🦄" })[index], foe = FLYER.foe, body = color, glow = glow, sky = color:Lerp(Theme.night, 0.3) }, 2)
			for i = -2, 2 do
				Kit.ball(m, cf * CFrame.new(x + i * 0.75, 7.95, 2.2), 0.34, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
			end
		end
		sign(m, cf * CFrame.new(0, 9.1, 2.4), 9, 1.5, "FLIPPER-ECKE", Theme.goldLight)
		rig(m, cf * CFrame.new(0, 0, -1.5), 10, Theme.goldLight)
	end,
	vr = function(m, cf, trim)
		Kit.oval(m, cf * CFrame.new(0, 0.2, -0.6), Vector3.new(14, 0.4, 6), Theme.black, Kit.with(Kit.Metal, SOFT))
		Kit.oval(m, cf * CFrame.new(0, 0.26, -0.6), Vector3.new(14.2, 0.16, 6.2), Theme.pink, Kit.Neon)
		-- Panorama aus drei Schirmen
		for i = -1, 1 do
			local wall = cf * CFrame.new(i * 4.75, 5.4, 2.1 - math.abs(i) * 0.9) * CFrame.Angles(0, i * 0.35, 0)
			Kit.box(m, wall * CFrame.new(0, 0, 0.3), Vector3.new(5, 6, 0.5), Theme.black, Kit.Metal)
			Kit.box(m, wall, Vector3.new(4.8, 5.6, 0.12), if i == 0 then Theme.pink else Theme.cyan, Kit.Neon)
			screen(m, wall * CFrame.new(0, 0, -0.1), 4.5, 5.3, VR, 2 + math.abs(i))
			Kit.box(m, wall * CFrame.new(0, -4, 0.2), Vector3.new(1.4, 2.6, 0.8), trim, METAL)
		end
		for index, x in { -4.5, 0, 4.5 } do
			local glow = ({ Theme.cyan, Theme.pink, Theme.green })[index]
			local spot = cf * CFrame.new(x, 0, -5.2)
			Kit.cylinder(m, spot * CFrame.new(0, 0.12, 0), 0.24, 4.1, Theme.black, METAL)
			Kit.cylinder(m, spot * CFrame.new(0, 0.16, 0), 0.2, 3.7, glow, Kit.Neon)
			Kit.cylinder(m, spot * CFrame.new(0, 0.2, 0), 0.2, 3.3, Theme.night, SOFT)
			-- Brille am Kabel, hängt genau vor dem Gesicht der Gäste
			Kit.cylinder(m, spot * CFrame.new(0, 8.2, 0.5), 5, 0.1, glow, Kit.Neon)
			Kit.box(m, spot * CFrame.new(0, 5.45, 0.8), Vector3.new(1.35, 0.7, 0.6), Theme.white, Kit.with(GLOSS, SOFT))
			Kit.box(m, spot * CFrame.new(0, 5.45, 1.12), Vector3.new(1.15, 0.4, 0.06), glow, Kit.Neon)
		end
		Kit.box(m, cf * CFrame.new(0, 10.7, -4.7), Vector3.new(11.5, 0.3, 0.5), trim, METAL)
		sign(m, cf * CFrame.new(0, 9.6, 1.6), 9, 1.7, "VR-WELTEN", Theme.pink)
		rig(m, cf * CFrame.new(0, 0.7, -2.4), 10, Theme.pink)
		crew(m, cf * CFrame.new(7.4, 0.2, -1), 3, Theme.plumLight, { 0, 0, 0.9, 1.3 })
	end,
	space = function(m, cf, trim)
		-- offenes Raumschiff mit drei Sitzen
		Kit.oval(m, cf * CFrame.new(0, 0.5, -3.6), Vector3.new(15, 1, 8.6), Theme.silver, Kit.with(Kit.Metal, SOFT))
		Kit.oval(m, cf * CFrame.new(0, 0.55, -3.6), Vector3.new(15.3, 0.24, 8.9), Theme.cyan, Kit.Neon)
		Kit.oval(m, cf * CFrame.new(0, 1.04, -3.6), Vector3.new(14, 0.1, 7.6), Theme.night, SOFT)
		for _, side in { -1, 1 } do -- Flügel mit Triebwerken
			Kit.wedge(m, cf, Vector3.new(0.4, 3.6, 5), Theme.red, Kit.with(METAL, { CFrame = cf * CFrame.new(side * 7.4, 2.7, -1) }))
			local engine = cf * CFrame.new(side * 7.4, 1.7, 0.8)
			Kit.disc(m, engine, 3.2, 1.9, trim, METAL)
			Kit.disc(m, engine * CFrame.new(0, 0, 1.7), 0.3, 1.5, rgb(255, 150, 50), Kit.Neon)
		end
		for index, x in { -4.5, 0, 4.5 } do
			local seat = cf * CFrame.new(x, 0, -5.2)
			Kit.rounded(m, seat * CFrame.new(0, 1.75, 0), Vector3.new(2.6, 1.5, 2.4), 0.4, Theme.plumLight, Kit.with(Kit.Fabric, SOFT))
			Kit.box(m, seat * CFrame.new(0, 3.5, -1.2) * CFrame.Angles(0.1, 0, 0), Vector3.new(2.4, 2.4, 0.5), Theme.plumLight, Kit.with(Kit.Fabric, SOFT))
			Kit.box(m, seat * CFrame.new(0, 3.5, -1.5) * CFrame.Angles(0.1, 0, 0), Vector3.new(2.6, 2.6, 0.2), Theme.silver, METAL)
			-- Steuerpult
			local desk = cf * CFrame.new(x, 2.9, -2.4) * CFrame.Angles(-0.35, 0, 0)
			Kit.box(m, cf * CFrame.new(x, 1.8, -2), Vector3.new(3.4, 1.8, 1.2), Theme.silver, METAL)
			Kit.box(m, desk, Vector3.new(3.7, 0.25, 1.7), Theme.black, METAL)
			for i = 0, 5 do
				Kit.cylinder(m, desk * CFrame.new(-1.3 + i % 3 * 0.42, 0.18, -0.25 + math.floor(i / 3) * 0.5), 0.1, 0.28, ({ Theme.cyan, Theme.pink, Theme.green })[(i + index) % 3 + 1], Kit.Neon)
			end
			Kit.cylinder(m, desk * CFrame.new(0.9, 0.5, 0), 0.8, 0.18, Theme.silver, METAL)
			Kit.ball(m, desk * CFrame.new(0.9, 0.95, 0), 0.5, Theme.red, SOFT)
		end
		-- Panoramafenster
		for i = -1, 1 do
			local wall = cf * CFrame.new(i * 4.75, 5.6, 2 - math.abs(i) * 0.9) * CFrame.Angles(0, i * 0.35, 0)
			Kit.box(m, wall * CFrame.new(0, 0, 0.3), Vector3.new(5, 5.2, 0.5), Theme.silver, Kit.Metal)
			Kit.box(m, wall, Vector3.new(4.8, 5, 0.12), Theme.cyan, Kit.Neon)
			screen(m, wall * CFrame.new(0, 0, -0.1), 4.5, 4.7, SPACE, 2)
		end
		sign(m, cf * CFrame.new(0, 9.2, 1.4), 9.6, 1.6, "🚀 GALAXIE-FLUG", Theme.cyan)
		-- Sonnensystem, das sich über dem Schiff dreht
		local hub = cf * CFrame.new(0, 11.9, -2.6)
		Kit.light(Kit.ball(m, hub, 1.6, rgb(255, 200, 80), Kit.with(Kit.Neon, { Name = "RadMitte" })), Theme.goldLight, 16, 0.6)
		for i, planet in { { 2, 0.7, rgb(230, 120, 70) }, { 3.4, 1, Theme.cyan }, { 5, 1.4, rgb(220, 170, 110) } } do
			local spot = hub * CFrame.Angles(0, i * 2.1, 0) * CFrame.new(planet[1], 0, 0)
			Kit.ball(m, spot, planet[2], planet[3], Kit.with(SOFT, { Name = "Rad" }))
			if i == 3 then
				Kit.cylinder(m, spot * CFrame.Angles(0.35, 0, 0), 0.08, 2.4, Theme.goldLight, Kit.with(SOFT, { Name = "Rad", Transparency = 0.3 }))
			end
		end
	end,
}

-- `variant`: Nummer des Geräts, damit nicht jeder Automat dasselbe Spiel zeigt
function Stations.build(kind: string, cf: CFrame, level: number, variant: number): Model
	local m = Kit.model("Geraet")
	BUILD[kind](m, cf, levelTrim(level), variant)
	return m
end

-- Höhe der Kassenanzeige über dem Boden
Stations.LabelHeight = { arcade = 11, retro = 15.2, hockey = 8.4, dance = 8.4, racing = 8.2, pinball = 8.4, vr = 8.6, space = 14.4 }
-- und wie weit vorne sie hängt: unter und vor den Lampen, damit nichts den Preis verdeckt
Stations.LabelFront = { hockey = 4.6, dance = 6.4, racing = 5.4, pinball = 4.4, vr = 5.2 } :: { [string]: number }

return Stations
