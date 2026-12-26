--!strict
-- Günstige Kleinigkeiten für den Anfang. `cf` liegt auf Bodenhöhe, vorne ist +z.
local Shared = game:GetService("ReplicatedStorage").Shared
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)

local SOFT = { CanCollide = false }
local METAL = Kit.with(Kit.Metal, SOFT)
local WOOD = Kit.with(Kit.Wood, SOFT)
local rgb = Color3.fromRGB
local at = CFrame.new
local BRIGHT = { Theme.pink, Theme.cyan, Theme.goldLight, Theme.green, rgb(255, 140, 60), rgb(160, 110, 255) }
local TO_RIGHT, TO_LEFT = CFrame.Angles(0, math.pi / 2, 0), CFrame.Angles(0, -math.pi / 2, 0)

local function flower(m: Model, cf: CFrame, color: Color3)
	Kit.cylinder(m, cf * at(0, 0.5, 0), 1, 0.12, Theme.leaf, SOFT)
	for i = 0, 4 do
		Kit.ball(m, cf * at(0, 1, 0) * CFrame.Angles(0, i * math.pi * 0.4, 0) * at(0, 0, 0.26), 0.36, color, SOFT)
	end
	Kit.ball(m, cf * at(0, 1.08, 0), 0.3, Theme.goldLight, SOFT)
end

local function shelf(m: Model, cf: CFrame, color: Color3)
	for _, x in { -1.9, 1.9 } do
		Kit.box(m, cf * at(x, 3, 0), Vector3.new(0.25, 6, 1.4), color, Kit.Wood)
	end
	Kit.box(m, cf * at(0, 3, -0.6), Vector3.new(3.8, 6, 0.2), color, Kit.Wood)
	for _, y in { 0.3, 2, 3.8, 5.9 } do
		Kit.box(m, cf * at(0, y, 0), Vector3.new(3.8, 0.22, 1.4), color, Kit.Wood)
	end
	Kit.box(m, cf * at(0, 5.72, 0.55), Vector3.new(3.4, 0.12, 0.15), Theme.warm, Kit.Neon)
end

local BUILD: { [string]: (Model, CFrame) -> () } = {
	trash = function(m, cf)
		Kit.cylinder(m, cf * at(0, 1.4, 0), 2.6, 1.9, Theme.plumLight, Kit.Metal)
		Kit.cylinder(m, cf * at(0, 0.3, 0), 0.3, 2.1, Theme.black, METAL)
		Kit.cylinder(m, cf * at(0, 2.75, 0), 0.3, 2.1, Theme.silver, METAL)
		Kit.ball(m, cf * at(0, 2.85, 0), 1.5, Theme.silver, METAL)
		Kit.cylinder(m, cf * at(0, 1.7, 0), 0.25, 2, Theme.cyan, Kit.Neon)
	end,
	mat = function(m, cf)
		Kit.box(m, cf * at(0, 0.09, 0), Vector3.new(9, 0.12, 4.4), Theme.goldLight, Kit.with(Kit.Fabric, SOFT))
		local top = Kit.box(m, cf * at(0, 0.12, 0), Vector3.new(8.5, 0.12, 3.9), Theme.plum, Kit.with(Kit.Fabric, SOFT))
		-- Oberseite so gedreht, dass man es von der Straße aus lesen kann
		local gui = Kit.surface(top, Enum.NormalId.Top, 25)
		Kit.neonText(gui, "WILLKOMMEN", UDim2.fromScale(0.05, 0.2), UDim2.fromScale(0.9, 0.6))
	end,
	plant = function(m, cf)
		Kit.plant(m, cf)
		for i = 0, 2 do
			flower(m, cf * CFrame.Angles(0, i * 2.1, 0) * at(0, 1.7, 0.75), BRIGHT[i + 1])
		end
	end,
	lamp = function(m, cf)
		Kit.cylinder(m, cf * at(0, 0.2, 0), 0.4, 1.8, Theme.black, METAL)
		Kit.cylinder(m, cf * at(0, 3, 0), 5.8, 0.22, Theme.gold, METAL)
		Kit.cylinder(m, cf * at(0, 5.4, 0), 0.24, 2.5, Theme.gold, METAL)
		local shade = Kit.cylinder(m, cf * at(0, 6.1, 0), 1.4, 2.4, Theme.warm, Kit.with(Kit.Neon, { Transparency = 0.1 }))
		Kit.cylinder(m, cf * at(0, 6.85, 0), 0.24, 2.5, Theme.gold, METAL)
		Kit.light(shade, Theme.lamp, 14, 0.6)
	end,
	rug = function(m, cf)
		local ring = Kit.with(Kit.Fabric, SOFT)
		for i, color in { Theme.goldLight, Theme.plumLight, Theme.night } do
			Kit.cylinder(m, cf * at(0, 0.07 + i * 0.03, 0), 0.14, 8.4 - i * 0.9, color, ring)
		end
		for i = 0, 4 do -- Stern aus fünf Zacken
			local turn = cf * at(0, 0.2, 0) * CFrame.Angles(0, i * math.pi * 0.4, 0)
			Kit.box(m, turn * at(0, 0, 0.95) * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(0.95, 0.1, 0.95), Theme.goldLight, ring)
			Kit.wedge(m, turn * at(0, 0, 1.75) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.09, 0.5, 1.3), Theme.goldLight, ring)
		end
		Kit.cylinder(m, cf * at(0, 0.2, 0), 0.12, 2, Theme.goldLight, ring)
	end,
	bench = function(m, cf)
		cf *= TO_RIGHT
		for _, x in { -2.3, 2.3 } do
			Kit.box(m, cf * at(x, 0.7, 0), Vector3.new(0.3, 1.4, 1.7), Theme.gold, METAL)
		end
		Kit.rounded(m, cf * at(0, 1.6, 0), Vector3.new(5.6, 0.6, 2), 0.4, Theme.pink, Kit.with(Kit.Fabric, SOFT))
		Kit.rounded(m, cf * at(0, 2.8, -0.85), Vector3.new(5.6, 1.8, 0.6), 0.28, Theme.pink, Kit.with(Kit.Fabric, SOFT))
		for x = -2, 2 do
			Kit.ball(m, cf * at(x, 2.9, -0.53), 0.18, Theme.goldLight, METAL)
		end
	end,
	water = function(m, cf)
		cf *= TO_LEFT
		Kit.rounded(m, cf * at(0, 1.7, 0), Vector3.new(1.9, 3.4, 1.8), 0.3, Theme.white, SOFT)
		Kit.box(m, cf * at(0, 2.6, 0.9), Vector3.new(1.4, 1, 0.12), Theme.black, SOFT)
		for i, x in { -0.35, 0.35 } do
			Kit.box(m, cf * at(x, 2.75, 1.02), Vector3.new(0.25, 0.35, 0.25), if i == 1 then rgb(40, 130, 240) else Theme.red, SOFT)
		end
		Kit.cylinder(m, cf * at(0, 3.55, 0), 0.4, 0.9, Theme.silver, METAL)
		local bottle = { Material = Enum.Material.Glass, Transparency = 0.3, CanCollide = false }
		Kit.cylinder(m, cf * at(0, 4.7, 0), 2, 1.6, rgb(120, 200, 255), bottle)
		Kit.ball(m, cf * at(0, 5.6, 0), 1.6, rgb(120, 200, 255), bottle)
	end,
	balloons = function(m, cf)
		Kit.cylinder(m, cf * at(0, 0.3, 0), 0.6, 1.2, Theme.gold, METAL)
		for i, color in BRIGHT do
			local angle = i * math.pi / 3
			local top = cf * Vector3.new(math.cos(angle) * 1.1, 6 + i % 3 * 0.9, math.sin(angle) * 1.1)
			local ball = Kit.ball(m, CFrame.new(top), 1.7, color, Kit.with(SOFT, { Reflectance = 0.12 }))
			ball.CastShadow = false
			local bottom = cf * Vector3.new(0, 0.6, 0)
			Kit.box(m, CFrame.lookAt((top + bottom) / 2, bottom), Vector3.new(0.05, 0.05, (top - bottom).Magnitude - 1.6), Theme.white, SOFT)
		end
	end,
	beanbag = function(m, cf)
		for i, spot in { Vector3.new(0, 0, -1.3), Vector3.new(-0.2, 0, 1.7) } do
			local color = if i == 1 then rgb(160, 110, 255) else Theme.cyan
			local bag = cf * CFrame.new(spot)
			local cloth = Kit.with(Kit.Fabric, SOFT)
			Kit.ball(m, bag * at(0, 0.75, 0), 2.7, color, cloth)
			Kit.ball(m, bag * at(-0.7, 1.35, 0), 2, color, cloth)
			Kit.ball(m, bag * at(0.6, 0.6, 0), 1.9, color:Lerp(Theme.white, 0.15), cloth)
		end
	end,
	sign = function(m, cf)
		for _, side in { -1, 1 } do
			local board = Kit.box(m, cf * at(0, 2, side * 0.65) * CFrame.Angles(-side * 0.28, 0, 0), Vector3.new(3.2, 4, 0.2), Theme.woodDark, WOOD)
			local gui = Kit.surface(board, if side == 1 then Enum.NormalId.Back else Enum.NormalId.Front, 40)
			Kit.frame(gui, Theme.night, UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.9), 0.06)
			Kit.label(gui, "🕹️", Theme.white, UDim2.fromScale(0.25, 0.08), UDim2.fromScale(0.5, 0.36))
			Kit.neonText(gui, "KOMM REIN!", UDim2.fromScale(0.12, 0.46), UDim2.fromScale(0.76, 0.24))
			Kit.label(gui, "Spiel & Spaß", Theme.goldLight, UDim2.fromScale(0.14, 0.72), UDim2.fromScale(0.72, 0.16))
		end
	end,
	tubs = function(m, cf)
		for _, spot in { { -27, 1 }, { 27, 2 } } do -- einer links, einer rechts vor der Fassade
			local tub = cf * at(spot[1] + 27, 0, 0)
			Kit.rounded(m, tub * at(0, 0.7, 0), Vector3.new(4.4, 1.4, 1.8), 0.4, Theme.marble, Kit.Marble)
			Kit.rounded(m, tub * at(0, 1.4, 0), Vector3.new(4, 0.16, 1.4), 0.3, Theme.woodDark, WOOD)
			for i = 0, 5 do
				flower(m, tub * at(-1.6 + i * 0.64, 1.35, if i % 2 == 0 then 0.25 else -0.3), BRIGHT[(i + spot[2]) % #BRIGHT + 1])
			end
		end
	end,
	lights = function(m, cf) -- Girlanden quer über den Saal
		for row = -1, 1 do
			local last: Vector3? = nil
			for i = -8, 8 do
				local point = cf * Vector3.new(i * 3.5, 11.6 + (i / 8) ^ 2 * 2.2, row * 9)
				Kit.ball(m, CFrame.new(point - Vector3.new(0, 0.35, 0)), 0.6, BRIGHT[(i + row + 12) % #BRIGHT + 1], Kit.Neon)
				if last then
					Kit.box(m, CFrame.lookAt((point + last) / 2, point), Vector3.new(0.08, 0.08, (point - last).Magnitude), Theme.black, SOFT)
				end
				last = point
			end
		end
	end,
	comics = function(m, cf)
		cf *= TO_RIGHT
		shelf(m, cf, Theme.woodDark)
		for row, y in { 0.4, 2.1, 3.9 } do
			for i = 0, 9 do
				local h = 1.05 + (i * 7 + row * 3) % 4 * 0.09
				Kit.box(m, cf * at(-1.6 + i * 0.355, y + h / 2, 0.1), Vector3.new(0.3, h, 0.9), BRIGHT[(i * 5 + row) % #BRIGHT + 1], SOFT)
			end
		end
	end,
	drinks = function(m, cf)
		cf *= TO_RIGHT
		Kit.rounded(m, cf * at(0, 3.4, 0), Vector3.new(3.6, 6.8, 2.4), 0.3, rgb(20, 110, 230), { Reflectance = 0.08 })
		local window = Kit.box(m, cf * at(-0.4, 4, 1.2), Vector3.new(2.3, 4.6, 0.12), Theme.night, SOFT)
		window.Name = "Fenster"
		for y = 0, 3 do
			Kit.box(m, cf * at(-0.4, 2.25 + y * 1.1, 1.3), Vector3.new(2.2, 0.1, 0.2), Theme.silver, METAL)
			for x = 0, 3 do
				Kit.cylinder(m, cf * at(-1.2 + x * 0.54, 2.68 + y * 1.1, 1.32), 0.7, 0.4, BRIGHT[(x + y * 2) % #BRIGHT + 1], SOFT)
			end
		end
		Kit.box(m, cf * at(1.25, 3.8, 1.22), Vector3.new(0.6, 1.4, 0.1), Theme.silver, METAL)
		Kit.box(m, cf * at(-0.4, 1, 1.22), Vector3.new(2.3, 0.7, 0.1), Theme.black, SOFT)
		local head = Kit.box(m, cf * at(0, 6.7, 1.22), Vector3.new(3, 0.5, 0.1), Theme.night, SOFT)
		Kit.neonText(Kit.surface(head, Enum.NormalId.Back, 50), "SAFT & LIMO")
	end,
	flags = function(m, cf)
		for i, x in { -1.5, 1.5 } do
			local pole = cf * at(x, 0, 0)
			Kit.cylinder(m, pole * at(0, 0.2, 0), 0.4, 1.2, Theme.marbleDark, SOFT)
			Kit.cylinder(m, pole * at(0, 6, 0), 12, 0.22, Theme.silver, METAL)
			Kit.ball(m, pole * at(0, 12.1, 0), 0.5, Theme.goldLight, METAL)
			for part = 0, 3 do -- leicht wehendes Tuch
				Kit.box(m, pole * at(0.45 + part * 0.62, 9.4, math.sin(part * 1.5) * 0.18) * CFrame.Angles(0, math.cos(part * 1.5) * -0.3, 0), Vector3.new(0.68, 4, 0.08), if i == 1 then Theme.pink else Theme.cyan, Kit.with(Kit.Fabric, SOFT))
			end
		end
	end,
	tv = function(m, cf)
		cf *= TO_LEFT
		Kit.rounded(m, cf * at(0, 1, 0), Vector3.new(4, 2, 1.8), 0.3, Theme.wood, Kit.Wood)
		Kit.rounded(m, cf * at(0, 3.4, 0), Vector3.new(3.6, 2.6, 1.9), 0.4, rgb(255, 140, 60), SOFT)
		local screen = Kit.box(m, cf * at(-0.4, 3.45, 0.98), Vector3.new(2.3, 1.9, 0.1), Theme.night, SOFT)
		local gui = Kit.surface(screen, Enum.NormalId.Back, 50)
		Kit.gradient(Kit.frame(gui, Theme.white, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), Theme.cyan, Theme.plum, 60)
		Kit.label(gui, "👾", Theme.white, UDim2.fromScale(0.2, 0.12), UDim2.fromScale(0.6, 0.76))
		for i, y in { 4, 3.3 } do
			Kit.disc(m, cf * at(1.2, y, 1), 0.16, 0.45, if i == 1 then Theme.white else Theme.black, SOFT)
		end
		for _, side in { -1, 1 } do
			Kit.cylinder(m, cf * at(side * 0.6, 5.5, 0) * CFrame.Angles(0, 0, -side * 0.45), 2, 0.09, Theme.silver, METAL)
		end
	end,
	speaker = function(m, cf)
		cf *= TO_LEFT
		Kit.box(m, cf * at(0, 3.2, 0), Vector3.new(3, 6.4, 2.2), Theme.black)
		for _, spot in { { 1.7, 2.3 }, { 4, 1.9 }, { 5.6, 0.9 } } do
			Kit.disc(m, cf * at(0, spot[1], 1.12), 0.12, spot[2] + 0.25, Theme.pink, Kit.Neon)
			Kit.disc(m, cf * at(0, spot[1], 1.17), 0.14, spot[2], rgb(44, 44, 58), SOFT)
			Kit.ball(m, cf * at(0, spot[1], 1.2), spot[2] * 0.4, Theme.silver, METAL)
		end
	end,
	trophies = function(m, cf)
		cf *= TO_RIGHT
		shelf(m, cf, Theme.plumLight)
		for row, y in { 0.45, 2.15, 3.95 } do
			for i, x in { -1.1, 0, 1.1 } do
				local color = ({ Theme.gold, Theme.silver, Theme.bronze })[(i + row) % 3 + 1]
				local shiny = Kit.with(METAL, { Reflectance = 0.25 })
				Kit.box(m, cf * at(x, y + 0.12, 0.1), Vector3.new(0.6, 0.24, 0.6), Theme.black, SOFT)
				Kit.cylinder(m, cf * at(x, y + 0.45, 0.1), 0.45, 0.16, color, shiny)
				Kit.cylinder(m, cf * at(x, y + 0.85, 0.1), 0.45, 0.62, color, shiny)
				Kit.ball(m, cf * at(x, y + 0.68, 0.1), 0.6, color, shiny)
			end
		end
	end,
	pixel = function(m, cf) -- Weltraum-Männchen aus leuchtenden Würfeln
		cf *= TO_LEFT
		Kit.rounded(m, cf * at(0, 0.5, 0), Vector3.new(4.4, 1, 2), 0.4, Theme.black, Kit.Metal)
		local rows = { "..#...#..", "...###...", "..#####..", ".##.#.##.", "#########", "#.#####.#", "#.#...#.#", "...#.#..." }
		for y, row in rows do
			for x = 1, #row do
				if row:sub(x, x) == "#" then
					Kit.box(m, cf * at((x - 5) * 0.46, 1.3 + (#rows - y) * 0.46, 0), Vector3.new(0.46, 0.46, 0.7), if y <= 4 then Theme.green else rgb(40, 190, 150), Kit.Neon)
				end
			end
		end
	end,
	bikes = function(m, cf)
		for i, z in { -2.2, 0, 2.2 } do
			for _, x in { -1, 1 } do
				Kit.cylinder(m, cf * at(x * 0.7, 0.8, z - 0.5), 1.6, 0.14, Theme.silver, METAL)
			end
			Kit.box(m, cf * at(0, 1.6, z - 0.5), Vector3.new(1.54, 0.14, 0.14), Theme.silver, METAL)
			local color = BRIGHT[i]
			for _, x in { -1.35, 1.35 } do
				Kit.disc(m, cf * at(x, 1.05, z), 0.14, 2.1, Theme.black, SOFT)
				Kit.disc(m, cf * at(x, 1.05, z), 0.16, 1.7, Theme.silver, METAL)
			end
			local function bar(ax: number, ay: number, bx: number, by: number)
				local a, b = cf * Vector3.new(ax, ay, z), cf * Vector3.new(bx, by, z)
				Kit.box(m, CFrame.lookAt((a + b) / 2, b), Vector3.new(0.16, 0.16, (b - a).Magnitude), color, METAL)
			end
			bar(-1.35, 1.05, -0.4, 2.3)
			bar(-0.4, 2.3, 1, 2.3)
			bar(-0.4, 2.3, 0, 1)
			bar(0, 1, 1, 2.3)
			bar(-1.35, 1.05, 0, 1)
			bar(1.35, 1.05, 0.95, 2.9)
			Kit.box(m, cf * at(-0.45, 2.55, z), Vector3.new(0.8, 0.18, 0.4), Theme.black, SOFT)
			Kit.box(m, cf * at(0.95, 2.9, z), Vector3.new(0.14, 0.14, 1.4), Theme.black, SOFT)
		end
	end,
}

return BUILD
