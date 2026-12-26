--!strict
-- Spielgeräte. `cf` steht auf dem Boden, vorne (-z) sitzen die Gäste.
-- Teile mit den Namen Symbol, Rad, RadMitte und Birne bewegen die Clients.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Figure = require(Shared.Figure)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local Stations = {}

local SOFT = { CanCollide = false }
local METAL = Kit.with(Kit.Metal, SOFT)
local TOP = 3.3 -- Höhe der Tischplatte

local function levelTrim(level: number): Color3
	return if level >= 10 then Theme.gold elseif level >= 5 then Theme.silver else Theme.bronze
end

local function stool(m: Model, cf: CFrame, trim: Color3)
	Kit.cylinder(m, cf * CFrame.new(0, 0.12, 0), 0.24, 1.9, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 1.2, 0), 2.1, 0.35, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 2.15, 0), 0.25, 1.95, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 2.4, 0), 0.4, 1.8, Theme.redDeep, Kit.with(Kit.Fabric, SOFT))
end

local function chipStack(m: Model, cf: CFrame, count: number, color: Color3)
	for i = 0, count - 1 do
		Kit.cylinder(m, cf * CFrame.new(0, 0.07 + i * 0.13, 0), 0.12, 0.62, if i % 2 == 0 then color else Theme.white, SOFT)
	end
end

local function card(m: Model, cf: CFrame, text: string)
	local isRed = text:find("♥") ~= nil or text:find("♦") ~= nil
	local part = Kit.box(m, cf, Vector3.new(0.75, 0.05, 1.05), Theme.white, SOFT)
	Kit.label(Kit.surface(part, Enum.NormalId.Top, 60), text, if isRed then Theme.red else Theme.black)
end

local function croupier(m: Model, cf: CFrame, look: number)
	Figure.static(m, cf, {
		skin = ({ Color3.fromRGB(240, 200, 168), Color3.fromRGB(196, 142, 104), Color3.fromRGB(120, 80, 56) })[look % 3 + 1],
		top = Color3.fromRGB(110, 20, 40),
		bottom = Theme.black,
		hair = ({ Color3.fromRGB(44, 30, 26), Color3.fromRGB(206, 160, 90), Color3.fromRGB(26, 24, 30) })[look % 3 + 1],
		hairStyle = look % 3 + 1,
		suit = true,
	})
end

local function lampOver(m: Model, cf: CFrame, trim: Color3)
	Kit.cylinder(m, cf * CFrame.new(0, 11.5, 0), 6, 0.14, trim, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 8.6, 0), 0.7, 3.4, Theme.felt, METAL)
	Kit.cylinder(m, cf * CFrame.new(0, 8.2, 0), 0.25, 3.8, trim, METAL)
	local bulb = Kit.cylinder(m, cf * CFrame.new(0, 8.1, 0), 0.2, 3, Theme.warm, Kit.Neon)
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Left -- Zylinder steht, seine Unterseite ist links
	light.Angle = 110
	light.Range = 14
	light.Brightness = 0.7
	light.Color = Theme.lamp
	light.Parent = bulb
end

local function pedestal(m: Model, cf: CFrame, trim: Color3)
	Kit.cylinder(m, cf * CFrame.new(0, 0.2, 0), 0.4, 3.6, trim, Kit.Metal)
	Kit.cylinder(m, cf * CFrame.new(0, 1.4, 0), 2.6, 1.5, Theme.woodDark, Kit.Wood)
	Kit.cylinder(m, cf * CFrame.new(0, 2.6, 0), 0.4, 3, trim, Kit.Metal)
end

-- Ovaler Tisch mit Polsterrand
local function ovalTable(m: Model, cf: CFrame, felt: Color3, trim: Color3)
	for _, x in { -3.4, 3.4 } do
		pedestal(m, cf * CFrame.new(x, 0, 0.4), trim)
	end
	Kit.oval(m, cf * CFrame.new(0, TOP - 0.35, 0), Vector3.new(14, 0.7, 7.4), Theme.woodDark, Kit.Wood)
	Kit.oval(m, cf * CFrame.new(0, TOP - 0.02, 0), Vector3.new(14.2, 0.18, 7.6), trim, Kit.Metal)
	Kit.oval(m, cf * CFrame.new(0, TOP + 0.08, 0), Vector3.new(13.6, 0.2, 7), Theme.redDeep, Kit.Fabric)
	Kit.oval(m, cf * CFrame.new(0, TOP + 0.13, 0), Vector3.new(12.4, 0.2, 5.8), felt, Kit.Fabric)
end

local function slot(m: Model, cf: CFrame, trim: Color3, big: boolean)
	local body = if big then Theme.goldDeep else Theme.redDeep
	local glow = if big then Theme.goldLight else Theme.pink
	local s = if big then 1.25 else 1
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x * s, y * s, z * s)
	end
	local function size(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z) * s
	end
	-- Sockel, Bedienpult, Rückwand mit rundem Kopf
	Kit.rounded(m, at(0, 1.3, 0.5), size(4.2, 2.6, 3), 0.45 * s, Theme.black, Kit.Metal)
	Kit.box(m, at(0, 1.4, -1.03), size(3.2, 1.8, 0.12), body, Kit.with(Kit.Metal, SOFT))
	Kit.goldText(Kit.surface(Kit.box(m, at(0, 1.5, -1.1), size(2.8, 1.2, 0.05), Theme.night), Enum.NormalId.Front, 40), if big then "GOLD" else "LUCKY 7")
	Kit.rounded(m, at(0, 2.85, -0.2), size(4.5, 0.5, 3), 0.5 * s, trim, Kit.Metal)
	Kit.rounded(m, at(0, 5.6, 1), size(4.2, 5.2, 1.9), 0.45 * s, body, Kit.Metal)
	Kit.disc(m, at(0, 8.2, 1), 1.9 * s, 4.2 * s, body, Kit.Metal)
	Kit.disc(m, at(0, 8.2, 0.02), 0.14 * s, 3.8 * s, trim, METAL)
	local badge = Kit.disc(m, at(0, 8.4, -0.08), 0.14 * s, 3.1 * s, Theme.night, SOFT)
	badge.Name = "Krone"
	local plate = Kit.box(m, at(0, 8.45, -0.2), size(2.7, 1.4, 0.06), Theme.night, { Transparency = 1, CanCollide = false })
	Kit.goldText(Kit.surface(plate, Enum.NormalId.Front, 40), if big then "💎" else "777")
	for _, x in { -2.02, 2.02 } do
		Kit.box(m, at(x, 5.5, -0.02), size(0.16, 5, 0.16), glow, Kit.Neon)
	end
	for i = 0, 8 do
		local a = math.pi * i / 8
		Kit.ball(m, at(math.cos(a) * 2.05, 8.2 + math.sin(a) * 2.05, 0), 0.32 * s, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
	end

	-- Bildschirm mit drei Walzen
	Kit.box(m, at(0, 5.4, -0.02), size(3.8, 2.7, 0.2), trim, METAL)
	local screen = Kit.box(m, at(0, 5.4, -0.14), size(3.5, 2.4, 0.1), Theme.night, SOFT)
	screen.Name = "Bildschirm"
	local gui = Kit.surface(screen, Enum.NormalId.Front, 50)
	Kit.gradient(Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), Theme.plumLight, Theme.night)
	for i, symbol in { "🍒", "🔔", "🍋" } do
		local reel = Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0.04 + (i - 1) * 0.315, 0.1), UDim2.fromScale(0.29, 0.8), 0.12)
		Kit.gradient(reel, Color3.fromRGB(255, 255, 255), Color3.fromRGB(206, 200, 222))
		local face = Kit.label(reel, symbol, Theme.black, UDim2.fromScale(0.08, 0.18), UDim2.fromScale(0.84, 0.64))
		face.Name = "Symbol"
	end
	local top = Kit.box(m, at(0, 7.05, -0.06), size(3.4, 0.55, 0.1), Theme.night, SOFT)
	Kit.goldText(Kit.surface(top, Enum.NormalId.Front, 50), "★ JACKPOT ★")

	-- schräges Pult mit Knöpfen, Hebel, Münzfach
	Kit.box(m, at(0, 3.25, -0.75) * CFrame.Angles(-0.3, 0, 0), size(3.7, 0.2, 1.5), Theme.black, METAL)
	for i, color in { Theme.cyan, Theme.goldLight, Theme.green, Theme.pink } do
		Kit.cylinder(m, at(-1.35 + (i - 1) * 0.7, 3.38, -0.8) * CFrame.Angles(-0.3, 0, 0), 0.16 * s, 0.46 * s, color, Kit.Neon)
	end
	Kit.cylinder(m, at(1.45, 3.4, -0.8) * CFrame.Angles(-0.3, 0, 0), 0.22 * s, 0.75 * s, Theme.red, Kit.Neon)
	Kit.cylinder(m, at(2.45, 4.9, 0.6) * CFrame.Angles(0.15, 0, 0), 2.4 * s, 0.24 * s, Theme.silver, METAL)
	Kit.ball(m, at(2.45, 6.2, 0.8), 0.75 * s, Theme.red, { Reflectance = 0.15, CanCollide = false })
	Kit.box(m, at(0, 0.55, -1.25), size(2.4, 0.3, 0.7), trim, METAL)
	if big then
		Kit.light(Kit.ball(m, at(0, 11, 1), 1.1, Theme.goldLight, Kit.Neon), Theme.goldLight, 12, 0.4)
	end
end

local RED_NUMBERS = { [1] = true, [3] = true, [5] = true, [7] = true, [9] = true, [12] = true, [14] = true, [16] = true, [18] = true, [19] = true, [21] = true, [23] = true, [25] = true, [27] = true, [30] = true, [32] = true, [34] = true, [36] = true }

local BUILD: { [string]: (Model, CFrame, Color3) -> () } = {
	slot = function(m, cf, trim)
		slot(m, cf, trim, false)
	end,
	goldslot = function(m, cf, trim)
		slot(m, cf, trim, true)
	end,
	roulette = function(m, cf, trim)
		ovalTable(m, cf, Theme.felt, trim)
		-- Zahlenfeld
		local layout = Kit.box(m, cf * CFrame.new(1.7, TOP + 0.25, -0.1), Vector3.new(7.4, 0.04, 3.6), Theme.felt, Kit.with(Kit.Fabric, SOFT))
		local gui = Kit.surface(layout, Enum.NormalId.Top, 40)
		gui.MaxDistance = 90
		for n = 1, 36 do
			local cell = Kit.frame(gui, if RED_NUMBERS[n] then Theme.red else Theme.black, UDim2.fromScale(math.floor((n - 1) / 3) / 12 + 0.004, (n - 1) % 3 / 3 + 0.015), UDim2.fromScale(1 / 12 - 0.008, 1 / 3 - 0.03), 0.1)
			Kit.label(cell, tostring(n), Theme.white, UDim2.fromScale(0.1, 0.25), UDim2.fromScale(0.8, 0.5))
		end
		-- Kessel
		local hub = cf * CFrame.new(-4.2, TOP, 0)
		Kit.cylinder(m, hub * CFrame.new(0, 0.4, 0), 0.7, 4.9, Theme.wood, Kit.with(Kit.Wood, { Reflectance = 0.1 }))
		Kit.cylinder(m, hub * CFrame.new(0, 0.76, 0), 0.08, 4.5, trim, METAL)
		Kit.cylinder(m, hub * CFrame.new(0, 0.79, 0), 0.08, 4.1, Theme.woodDark, SOFT)
		for i = 0, 23 do
			local a = i * math.pi / 12
			Kit.box(m, hub * CFrame.new(0, 0.86, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 1.45), Vector3.new(0.4, 0.1, 0.8), if i == 0 then Theme.green elseif i % 2 == 0 then Theme.red else Theme.black, Kit.with(SOFT, { Name = "Rad" }))
		end
		Kit.ball(m, hub * CFrame.new(1.75, 1, 0), 0.28, Theme.white, Kit.with(SOFT, { Name = "Rad" }))
		for i = 0, 3 do
			Kit.box(m, hub * CFrame.new(0, 1, 0) * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, 0.55), Vector3.new(0.14, 0.14, 1.1), Theme.gold, Kit.with(METAL, { Name = "Rad" }))
		end
		Kit.cylinder(m, hub * CFrame.new(0, 1.1, 0), 0.7, 0.5, Theme.gold, Kit.with(METAL, { Name = "RadMitte" }))
		for i, x in { -0.8, 1.6, 3.4 } do
			chipStack(m, cf * CFrame.new(x, TOP + 0.26, -1.1 + i * 0.6), 2 + i, ({ Theme.red, Theme.feltBlue, Theme.goldDeep })[i])
		end
		lampOver(m, cf, trim)
		croupier(m, cf * CFrame.new(1, 0.2, 5.4), 0)
	end,
	dice = function(m, cf, trim)
		-- tiefer Tisch mit hohem Rand
		for _, x in { -4, 4 } do
			pedestal(m, cf * CFrame.new(x, 0, 0.4), trim)
		end
		Kit.oval(m, cf * CFrame.new(0, TOP - 0.35, 0), Vector3.new(14, 0.7, 7.4), Theme.woodDark, Kit.Wood)
		Kit.oval(m, cf * CFrame.new(0, TOP + 0.05, 0), Vector3.new(13, 0.12, 6.4), Theme.feltBlue, Kit.Fabric)
		for _, z in { -3.4, 3.4 } do
			Kit.box(m, cf * CFrame.new(0, TOP + 0.45, z), Vector3.new(6.8, 1, 0.5), Theme.wood, Kit.Wood)
			Kit.box(m, cf * CFrame.new(0, TOP + 1, z), Vector3.new(6.8, 0.16, 0.7), trim, Kit.Metal)
		end
		for _, side in { -1, 1 } do
			for i = 0, 6 do
				local a = -math.pi / 2 + i * math.pi / 6
				local spot = cf * CFrame.new(side * (3.4 + math.cos(a) * 3.4), TOP + 0.45, math.sin(a) * 3.4) * CFrame.Angles(0, -side * a + math.pi / 2, 0)
				Kit.box(m, spot, Vector3.new(1.95, 1, 0.5), Theme.wood, Kit.Wood)
				Kit.box(m, spot * CFrame.new(0, 0.55, 0), Vector3.new(1.95, 0.16, 0.7), trim, Kit.Metal)
			end
		end
		local layout = Kit.box(m, cf * CFrame.new(0, TOP + 0.13, 0.2), Vector3.new(9, 0.04, 4), Theme.feltBlue, Kit.with(Kit.Fabric, SOFT))
		local gui = Kit.surface(layout, Enum.NormalId.Top, 40)
		gui.MaxDistance = 90
		for i, text in { "4", "5", "SECHS", "8", "NEUN", "10" } do
			local cell = Kit.frame(gui, Theme.night, UDim2.fromScale((i - 1) / 6 + 0.01, 0.05), UDim2.fromScale(1 / 6 - 0.02, 0.4), 0.12)
			Kit.goldText(cell, text, UDim2.fromScale(0.1, 0.25), UDim2.fromScale(0.8, 0.5))
		end
		Kit.goldText(Kit.frame(gui, Theme.redDeep, UDim2.fromScale(0.01, 0.52), UDim2.fromScale(0.98, 0.42), 0.12), "GLÜCKSWURF", UDim2.fromScale(0.1, 0.2), UDim2.fromScale(0.8, 0.6))
		for i, offset in { CFrame.new(-0.7, 0, -1), CFrame.new(0.5, 0, -0.5) } do
			local die = Kit.box(m, cf * CFrame.new(0, TOP + 0.55, 0) * offset * CFrame.Angles(0, i, 0), Vector3.one * 0.75, Theme.red, Kit.with(SOFT, { Reflectance = 0.1 }))
			for _, face in { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Back } do
				local dots = Kit.surface(die, face, 50)
				dots.MaxDistance = 60
				for d = 1, 3 do
					Kit.frame(dots, Theme.white, UDim2.fromScale(d * 0.25 - 0.1, d * 0.25 - 0.1), UDim2.fromScale(0.2, 0.2), 0.5)
				end
			end
		end
		for i, x in { -3.6, 3.4, 4.4 } do
			chipStack(m, cf * CFrame.new(x, TOP + 0.15, 1.3 - i * 0.3), 3 + i, ({ Theme.green, Theme.red, Theme.goldDeep })[i])
		end
		lampOver(m, cf, trim)
		croupier(m, cf * CFrame.new(0, 0.2, 5.4), 1)
	end,
	blackjack = function(m, cf, trim)
		-- D-Form: vorne rund, hinten gerade
		pedestal(m, cf, trim)
		local function layer(y: number, height: number, diameter: number, color: Color3, extra: Kit.Extra)
			Kit.cylinder(m, cf * CFrame.new(0, y, 0), height, diameter, color, extra)
			Kit.box(m, cf * CFrame.new(0, y, diameter / 4), Vector3.new(diameter, height, diameter / 2), color, extra)
		end
		layer(TOP - 0.35, 0.7, 10.6, Theme.woodDark, Kit.Wood)
		layer(TOP - 0.02, 0.18, 10.8, trim, Kit.Metal)
		layer(TOP + 0.08, 0.2, 10.2, Theme.black, Kit.Fabric)
		layer(TOP + 0.13, 0.2, 9, Theme.feltBlue, Kit.Fabric)
		local text = Kit.box(m, cf * CFrame.new(0, TOP + 0.24, 1.2), Vector3.new(6, 0.04, 1.4), Theme.feltBlue, Kit.with(Kit.Fabric, SOFT))
		Kit.goldText(Kit.surface(text, Enum.NormalId.Top, 40), "BLACKJACK")
		for i, hand in { { "A♠", "K♥" }, { "9♦", "7♣" }, { "Q♥", "8♠" } } do
			local a = math.rad(({ -42, 0, 42 })[i])
			local spot = cf * CFrame.Angles(0, -a, 0) * CFrame.new(0, TOP + 0.27, -2.9)
			card(m, spot * CFrame.new(-0.3, 0, 0), hand[1])
			card(m, spot * CFrame.new(0.35, 0.05, 0.15), hand[2])
			chipStack(m, spot * CFrame.new(1.3, -0.03, -0.4), 3 + i, ({ Theme.red, Theme.green, Theme.goldDeep })[i])
		end
		card(m, cf * CFrame.new(-0.5, TOP + 0.27, 3), "J♣")
		card(m, cf * CFrame.new(0.5, TOP + 0.27, 3), "★")
		Kit.box(m, cf * CFrame.new(3.4, TOP + 0.65, 3.2) * CFrame.Angles(0, 0.4, 0), Vector3.new(1.2, 0.9, 1.7), Theme.black, METAL)
		for i = 0, 4 do
			chipStack(m, cf * CFrame.new(-3.8 + i * 0.66, TOP + 0.24, 4), 5, ({ Theme.red, Theme.feltBlue, Theme.green, Theme.black, Theme.goldDeep })[i + 1])
		end
		lampOver(m, cf, trim)
		croupier(m, cf * CFrame.new(0, 0.2, 7), 2)
	end,
	poker = function(m, cf, trim)
		ovalTable(m, cf, Theme.feltRed, trim)
		Kit.oval(m, cf * CFrame.new(0, TOP + 0.16, 0), Vector3.new(8.4, 0.17, 3.2), trim, Kit.with(Kit.Fabric, SOFT))
		Kit.oval(m, cf * CFrame.new(0, TOP + 0.18, 0), Vector3.new(8.2, 0.17, 3), Theme.feltRed, Kit.with(Kit.Fabric, SOFT))
		for i, text in { "10♠", "J♠", "Q♠", "K♠", "A♠" } do
			card(m, cf * CFrame.new(-2.2 + (i - 1) * 1.1, TOP + 0.3, 0.1), text)
		end
		for _, x in { -4.5, 0, 4.5 } do
			card(m, cf * CFrame.new(x - 0.25, TOP + 0.26, -2) * CFrame.Angles(0, 0.2, 0), "★")
			card(m, cf * CFrame.new(x + 0.3, TOP + 0.31, -2) * CFrame.Angles(0, -0.2, 0), "★")
			chipStack(m, cf * CFrame.new(x + 1.3, TOP + 0.24, -2), 6, Theme.feltBlue)
			chipStack(m, cf * CFrame.new(x + 1.9, TOP + 0.24, -1.7), 4, Theme.goldDeep)
		end
		for i = 0, 5 do
			chipStack(m, cf * CFrame.new(math.cos(i) * 0.8, TOP + 0.27, 1.9 + math.sin(i) * 0.4), 2 + i % 3, ({ Theme.red, Theme.green, Theme.goldDeep })[i % 3 + 1])
		end
		lampOver(m, cf, trim)
		croupier(m, cf * CFrame.new(0, 0.2, 5.4), 3)
	end,
	baccarat = function(m, cf, _trim)
		ovalTable(m, cf, Theme.feltViolet, Theme.gold)
		local layout = Kit.box(m, cf * CFrame.new(0, TOP + 0.24, 0), Vector3.new(8, 0.04, 3.4), Theme.feltViolet, Kit.with(Kit.Fabric, SOFT))
		local gui = Kit.surface(layout, Enum.NormalId.Top, 40)
		gui.MaxDistance = 90
		for i, text in { "SPIELER", "BANK", "GLEICH" } do
			local cell = Kit.frame(gui, Theme.night, UDim2.fromScale(0.02, (i - 1) / 3 + 0.02), UDim2.fromScale(0.96, 0.29), 0.2)
			Kit.goldText(cell, text, UDim2.fromScale(0.1, 0.12), UDim2.fromScale(0.8, 0.76))
		end
		for i, text in { "9♥", "K♦", "4♠", "3♣" } do
			card(m, cf * CFrame.new(-4.9 + (i - 1) * 0.35, TOP + 0.26 + i * 0.03, 0.4), text)
		end
		for _, x in { -4.5, 0, 4.5 } do
			chipStack(m, cf * CFrame.new(x, TOP + 0.24, -2.2), 7, Theme.goldDeep)
			chipStack(m, cf * CFrame.new(x + 0.7, TOP + 0.24, -2.1), 5, Theme.black)
		end
		Kit.box(m, cf * CFrame.new(5, TOP + 0.65, 1), Vector3.new(1.2, 0.9, 1.7), Theme.gold, METAL)
		lampOver(m, cf, Theme.gold)
		croupier(m, cf * CFrame.new(0, 0.2, 5.4), 4)
	end,
	wheel = function(m, cf, trim)
		Kit.rounded(m, cf * CFrame.new(0, 0.5, 1.5), Vector3.new(12, 1, 5), 1, Theme.marbleDark, Kit.Marble)
		Kit.rounded(m, cf * CFrame.new(0, 1.05, 1.5), Vector3.new(12.4, 0.2, 5.4), 1.2, trim, Kit.Metal)
		for _, x in { -1, 1 } do
			Kit.box(m, cf * CFrame.new(x * 2.2, 4, 2.6) * CFrame.Angles(0, 0, x * 0.35), Vector3.new(0.8, 7, 0.8), trim, Kit.Metal)
		end
		local hub = cf * CFrame.new(0, 7.4, 1.6)
		Kit.disc(m, hub * CFrame.new(0, 0, 0.45), 0.6, 11.4, Theme.goldDeep, Kit.Metal)
		Kit.disc(m, hub * CFrame.new(0, 0, 0.2), 0.3, 10.6, Theme.night)
		-- zwölf Felder aus je zwei Keilen
		local colors = { Theme.red, Theme.goldDeep, Theme.feltBlue, Theme.pink, Theme.felt, Theme.plumLight }
		local radius = 5
		local halfWidth = radius * math.tan(math.pi / 12)
		for i = 0, 11 do
			local field = hub * CFrame.Angles(0, 0, i * math.pi / 6)
			local color = colors[i % 6 + 1]
			for _, side in { -1, 1 } do
				-- rechter Winkel außen auf der Mittellinie, Spitze in der Nabe
				local turn = CFrame.fromMatrix(Vector3.new(side * halfWidth / 2, radius / 2, 0), Vector3.new(0, 0, -side), Vector3.new(0, -1, 0), Vector3.new(-side, 0, 0))
				Kit.wedge(m, field * turn, Vector3.new(0.25, radius, halfWidth), color, Kit.with(SOFT, { Name = "Rad" }))
			end
			local tag = Kit.box(m, field * CFrame.new(0, 3.9, -0.16), Vector3.new(1.7, 1.2, 0.04), color, Kit.with(SOFT, { Name = "Rad", Transparency = 1 }))
			Kit.label(Kit.surface(tag, Enum.NormalId.Front, 40), ({ "⭐", "💎", "🍀", "🎁", "👑", "🔔" })[i % 6 + 1], Theme.white)
			Kit.ball(m, hub * CFrame.Angles(0, 0, (i + 0.5) * math.pi / 6) * CFrame.new(0, 5.35, -0.05), 0.5, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
		end
		Kit.ball(m, hub * CFrame.new(0, 0, -0.2), 1.7, Theme.gold, Kit.with(METAL, { Name = "RadMitte", Reflectance = 0.25 }))
		Kit.wedge(m, hub * CFrame.new(0, 5.7, -0.35) * CFrame.Angles(math.pi, 0, 0), Vector3.new(0.7, 1.4, 0.4), Theme.red, Kit.Neon)
		Figure.static(m, cf * CFrame.new(7.4, 0.2, 1), { skin = Color3.fromRGB(230, 184, 146), top = Theme.gold, bottom = Theme.black, hair = Theme.wood, hairStyle = 4, suit = true, glow = true }, { 0, 0, 0.2, 2.4 })
	end,
}

function Stations.build(kind: string, cf: CFrame, level: number): Model
	local m = Kit.model("Geraet")
	local trim = levelTrim(level)
	BUILD[kind](m, cf, trim)
	local info = Config.Stations[kind]
	if info.sit then
		for _, seat in info.seats do
			stool(m, cf * CFrame.new(seat.X, 0, -seat.Y), trim)
		end
	end
	return m
end

return Stations
