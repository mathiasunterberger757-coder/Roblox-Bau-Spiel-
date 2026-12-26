--!strict
-- Alle Kreaturen. Eigene Figuren und eigene Namen, nichts aus bekannten Memes oder Spielen.
-- Rund vier Studs hoch, vorne ist -Z.
local Build = require(script.Parent.Build)
type B = Build.Build
type Make = (b: B) -> ()

local rgb = Color3.fromRGB
local R = CFrame.Angles
local WHITE, BLACK, CREAM = rgb(255, 255, 255), rgb(30, 26, 36), rgb(255, 240, 212)
local GREEN, DARKGREEN, RED, ORANGE, YELLOW = rgb(104, 200, 92), rgb(48, 134, 66), rgb(232, 62, 62), rgb(255, 146, 44), rgb(255, 212, 66)
local BROWN, DOUGH, CRUST, PINK = rgb(130, 82, 50), rgb(246, 200, 128), rgb(196, 122, 56), rgb(255, 140, 176)
local METAL, NEON = Build.Metal, Build.Neon

local C: { [string]: Make } = {}

---------------------------------------------------------------- Wiesen-Ei

function C.pilzetto(b) -- Pilz-Hund
	b:legs(4, 1, 0.6, 0.7, 0.55, CREAM, WHITE)
	b:ball(0, 1.5, 0.2, 2, 1.5, 2.6, CREAM)
	b:ball(0, 2.2, -0.9, 1.9, 1.7, 1.7, CREAM)
	b:ball(0, 1.95, -1.75, 0.9, 0.65, 0.7, WHITE)
	b:ball(0, 2.18, -2.08, 0.4, 0.28, 0.25, BLACK)
	b:eyes(2.45, -1.6, 0.42, 0.55)
	b:ball(0, 3.4, -0.6, 3, 1.35, 3, RED, R(0.12, 0, 0))
	for _, p in { { 0, 4.05, -0.9, 0.7 }, { -0.95, 3.75, -0.95, 0.55 }, { 0.95, 3.75, -1.05, 0.5 }, { 0.6, 3.9, 0.15, 0.6 }, { -0.6, 3.9, 0.05, 0.5 }, { 0, 3.72, -1.75, 0.5 } } do
		b:ball(p[1], p[2], p[3], p[4], p[4] * 0.6, p[4], WHITE)
	end
	b:ball(0, 2.2, 1.55, 0.35, 1.1, 0.35, CREAM, R(0.6, 0, 0))
end

function C.fiorello(b) -- Blumen-Schnecke
	b:ball(0, 0.45, 0.1, 1.4, 0.9, 4, rgb(190, 222, 120))
	b:ball(0, 1.3, -1.45, 1.15, 1.9, 1.1, rgb(190, 222, 120))
	b:eyes(2.85, -1.6, 0.42, 0.6)
	b:cyl(-0.42, 2.35, -1.5, 0.9, 0.18, rgb(190, 222, 120))
	b:cyl(0.42, 2.35, -1.5, 0.9, 0.18, rgb(190, 222, 120))
	b:mouth(1.45, -1.98, 0.5, 0.3)
	b:cheeks(1.6, -1.85, 0.42, 0.3)
	for i = 0, 7 do
		local a = i * math.pi / 4
		b:ball(0, 1.95 + math.sin(a) * 1.15, 0.6 + math.cos(a) * 1.15, 0.8, 1.05, 1.05, if i % 2 == 0 then PINK else rgb(255, 176, 206))
	end
	b:ball(0, 1.95, 0.6, 1.35, 1.6, 1.6, YELLOW)
	b:ball(0, 1.95, 0.6, 1.5, 0.8, 0.8, ORANGE)
end

function C.cavolfrogo(b) -- Blumenkohl-Frosch
	for _, s in { -1, 1 } do
		b:ball(s * 1.05, 0.65, 0.4, 0.9, 1.2, 1.7, GREEN, R(0, 0, s * 0.25))
		b:ball(s * 0.95, 0.18, -0.75, 0.95, 0.35, 1.1, GREEN)
	end
	b:ball(0, 1.15, 0, 2.3, 1.8, 2.1, GREEN)
	b:ball(0, 0.95, -0.5, 1.6, 1.3, 1.3, rgb(214, 240, 170))
	b:mouth(1.25, -1.12, 1.2, 0.35)
	b:eyes(2.05, -0.75, 0.6, 0.75)
	for _, p in { { 0, 2.6, 0.4, 1.5 }, { -0.8, 2.35, 0.5, 1.15 }, { 0.8, 2.35, 0.5, 1.15 }, { 0, 2.2, 1.05, 1.2 }, { 0.45, 3, 0.2, 0.9 }, { -0.45, 3, 0.3, 0.95 }, { 0, 3.1, 0.7, 0.9 } } do
		b:ball(p[1], p[2], p[3], p[4], p[4] * 0.9, p[4], CREAM)
	end
	for _, s in { -1, 1 } do
		b:ball(s * 1.25, 2, 0.6, 0.25, 1.3, 1.2, DARKGREEN, R(0, 0, s * -0.6))
	end
end

function C.muccarello(b) -- Kuh auf Rollen
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			b:cyl(x * 0.75, 0.85, z * 0.85, 0.7, 0.4, WHITE)
			b:cyl(x * 0.75, 0.35, z * 0.85, 0.4, 0.7, RED, R(0, 0, math.pi / 2))
			b:cyl(x * 0.75, 0.35, z * 0.85, 0.44, 0.3, YELLOW, R(0, 0, math.pi / 2))
		end
	end
	b:ball(0, 1.8, 0.2, 2.1, 1.7, 3, WHITE)
	b:ball(0.6, 2.2, 0.5, 1.1, 0.9, 1.2, BLACK)
	b:ball(-0.7, 1.9, 1, 0.9, 0.9, 0.9, BLACK)
	b:ball(0, 2.7, -1.3, 1.6, 1.6, 1.4, WHITE)
	b:ball(0.45, 2.95, -1.4, 0.95, 1, 1.15, BLACK)
	b:ball(0, 2.3, -1.9, 1.3, 0.85, 0.7, PINK)
	b:ball(-0.28, 2.4, -2.22, 0.2, 0.26, 0.12, rgb(170, 70, 100))
	b:ball(0.28, 2.4, -2.22, 0.2, 0.26, 0.12, rgb(170, 70, 100))
	b:eyes(3, -1.85, 0.4, 0.55)
	for _, s in { -1, 1 } do
		b:ball(s * 1, 3, -1.15, 0.9, 0.4, 0.3, BLACK, R(0, 0, s * -0.3))
		b:cone(s * 0.5, 3.35, -1.2, 0.65, 0.32, CREAM, R(0, 0, s * -0.35))
	end
	b:cyl(0, 1.75, -1.35, 0.25, 0.9, RED)
	b:ball(0, 1.5, -1.75, 0.45, 0.5, 0.45, YELLOW, nil, METAL)
end

function C.quaccheron(b) -- Enten-König
	for _, s in { -1, 1 } do
		b:ball(s * 0.55, 0.14, -0.4, 0.85, 0.28, 1.2, ORANGE)
		b:cyl(s * 0.55, 0.4, -0.1, 0.6, 0.25, ORANGE)
	end
	b:ball(0, 1.4, 0.25, 2.3, 1.8, 2.8, YELLOW)
	b:ball(0, 1.8, 1.6, 1.1, 0.9, 1, YELLOW, R(-0.6, 0, 0))
	b:ball(0, 2.8, -0.75, 1.75, 1.7, 1.65, YELLOW)
	b:ball(0, 2.5, -1.7, 1.15, 0.3, 1.05, ORANGE)
	b:ball(0, 2.36, -1.6, 0.9, 0.2, 0.85, rgb(224, 108, 30))
	b:eyes(3.02, -1.35, 0.45, 0.58)
	b:crown(3.75, 1.15, -0.7)
	b:ball(0, 1.5, 0.95, 2.5, 2.3, 2.2, rgb(150, 32, 70), R(0.35, 0, 0))
	b:cyl(0, 2.1, -0.4, 0.42, 1.6, WHITE, R(-0.25, 0, 0))
	for _, s in { -1, 1 } do
		b:ball(s * 1.2, 1.4, 0, 0.45, 1.1, 1.6, rgb(255, 194, 40), R(0.2, 0, s * 0.2))
	end
end

---------------------------------------------------------------- Frühstücks-Ei

function C.toastino(b) -- Toast-Flamingo
	b:cyl(0.35, 0.95, 0, 1.9, 0.18, PINK)
	b:cyl(-0.35, 1.25, 0.25, 1.2, 0.18, PINK)
	b:cyl(-0.35, 0.95, 0.65, 0.9, 0.18, PINK, R(1.35, 0, 0))
	b:ball(0.35, 0.08, -0.2, 0.6, 0.18, 0.8, rgb(240, 96, 140))
	b:box(0, 2.45, 0, 2.2, 1.7, 0.75, CRUST)
	b:cyl(-0.6, 3.2, 0, 0.75, 1.1, CRUST, R(math.pi / 2, 0, 0))
	b:cyl(0.6, 3.2, 0, 0.75, 1.1, CRUST, R(math.pi / 2, 0, 0))
	b:box(0, 2.5, 0, 1.9, 1.5, 0.82, DOUGH)
	b:cyl(-0.52, 3.15, 0, 0.82, 0.9, DOUGH, R(math.pi / 2, 0, 0))
	b:cyl(0.52, 3.15, 0, 0.82, 0.9, DOUGH, R(math.pi / 2, 0, 0))
	b:eyes(2.95, -0.48, 0.42, 0.6)
	b:cheeks(2.45, -0.45, 0.72, 0.36)
	b:ball(0, 2.5, -0.8, 0.45, 0.42, 0.95, PINK, R(0.25, 0, 0))
	b:ball(0, 2.3, -1.25, 0.36, 0.5, 0.4, BLACK, R(0.4, 0, 0))
	b:box(0.1, 3.72, 0, 0.75, 0.22, 0.75, rgb(255, 238, 130), R(0, 0.4, 0))
	for _, s in { -1, 1 } do
		b:ball(s * 1.35, 2.45, 0.15, 0.4, 1.1, 1.2, PINK, R(0.4, 0, s * 0.35))
		b:ball(s * 1.45, 2.15, 0.55, 0.3, 0.7, 0.9, rgb(240, 96, 140), R(0.5, 0, s * 0.35))
	end
end

function C.cornetto(b) -- Croissant-Katze
	b:legs(4, 0.8, 0.55, 0.85, 0.42, CRUST, DOUGH)
	for i = -3, 3 do
		local size = 2 - math.abs(i) * 0.26
		b:ball(0, 1.45 + math.abs(i) * 0.06, i * 0.48 + 0.2, size, size * 0.86, 0.85, if i % 2 == 0 then rgb(222, 150, 72) else rgb(240, 182, 100))
	end
	b:ball(0, 2.35, -1.45, 1.9, 1.6, 1.5, rgb(240, 182, 100))
	b:ball(0, 2.05, -2.05, 0.8, 0.5, 0.5, CREAM)
	b:ball(0, 2.22, -2.3, 0.24, 0.17, 0.16, PINK)
	b:eyes(2.55, -2.02, 0.45, 0.55)
	for _, s in { -1, 1 } do
		b:cone(s * 0.6, 2.9, -1.4, 0.8, 0.75, rgb(222, 150, 72), R(0, 0, s * -0.25))
		b:box(s * 0.85, 2.1, -2.05, 0.8, 0.05, 0.05, WHITE, R(0, 0, s * 0.12))
		b:box(s * 0.85, 1.95, -2.05, 0.8, 0.05, 0.05, WHITE, R(0, 0, s * -0.12))
	end
	b:ball(0, 2.1, 2, 0.4, 1.5, 0.4, CRUST, R(0.35, 0, 0))
	b:ball(0, 2.75, 2.15, 0.45, 0.6, 0.45, rgb(110, 60, 36))
end

function C.marmellino(b) -- Marmeladenglas-Krake
	for i = 0, 5 do
		local a = i * math.pi / 3 + math.pi / 6
		local x, z = math.cos(a), math.sin(a)
		b:ball(x * 1, 0.55, z * 1, 0.6, 1.1, 0.6, rgb(170, 70, 190), R(z * 0.6, 0, -x * 0.6))
		b:ball(x * 1.45, 0.22, z * 1.45, 0.85, 0.42, 0.85, rgb(190, 92, 208))
	end
	b:cyl(0, 1.9, 0, 2, 2.2, rgb(222, 40, 74))
	b:cyl(0, 2.05, 0, 2.4, 2.36, rgb(226, 240, 255), nil, { Material = Enum.Material.Glass, Transparency = 0.72 })
	b:cyl(0, 3.35, 0, 0.45, 2.5, YELLOW, nil, METAL)
	b:ball(0, 3.55, 0, 2.3, 0.5, 2.3, RED)
	for i = 0, 5 do
		local a = i * math.pi / 3
		b:ball(math.cos(a) * 0.7, 3.72, math.sin(a) * 0.7, 0.35, 0.2, 0.35, WHITE)
	end
	b:eyes(2.35, -1.15, 0.5, 0.72)
	b:mouth(1.7, -1.2, 0.7, 0.42)
	b:box(0, 1.15, -1.13, 1.2, 0.5, 0.12, CREAM)
	b:ball(0, 1.15, -1.2, 0.32, 0.34, 0.1, RED)
end

function C.uovolino(b) -- Spiegelei-Cowboy
	b:legs(2, 0.85, 0.5, 0, 0.42, rgb(70, 104, 170), BROWN)
	b:ball(0, 1.75, 0, 3, 2.4, 0.7, WHITE)
	b:ball(-0.9, 1.2, 0, 1.4, 1.2, 0.6, WHITE)
	b:ball(1, 1.5, 0, 1.4, 1.5, 0.6, WHITE)
	b:ball(0, 1.95, -0.3, 1.75, 1.7, 0.95, rgb(255, 190, 40))
	b:eyes(2.2, -0.75, 0.38, 0.52)
	b:mouth(1.6, -0.76, 0.6, 0.34)
	for _, s in { -1, 1 } do
		b:ball(s * 0.24, 1.86, -0.86, 0.6, 0.22, 0.2, BROWN, R(0, 0, s * 0.3))
	end
	b:arms(1.6, 1.3, 0.8, 0.25, WHITE, 0.9, BROWN)
	b:ball(0, 2.95, 0, 2.9, 0.28, 1.9, BROWN)
	b:cyl(0, 3.35, 0, 0.8, 1.3, BROWN)
	b:cyl(0, 3.12, 0, 0.22, 1.36, RED)
	b:ball(0, 3.75, 0, 1.3, 0.4, 1.3, BROWN)
	b:ball(0, 1.05, -0.38, 1.3, 0.5, 0.4, RED)
	b:disc(0.62, 1.1, -0.5, 0.12, 0.42, YELLOW, METAL)
end

function C.waffolo(b) -- Waffel-Krokodil
	b:legs(4, 0.7, 0.85, 0.8, 0.5, CRUST, rgb(166, 98, 42))
	b:box(0, 1.3, 0.2, 1.9, 1.1, 2.6, rgb(236, 176, 92))
	for i = -1, 1 do
		b:box(i * 0.6, 1.9, 0.2, 0.14, 0.18, 2.6, CRUST)
	end
	for i = -2, 2 do
		b:box(0, 1.9, 0.2 + i * 0.58, 1.9, 0.18, 0.14, CRUST)
	end
	b:box(0, 1.55, -1.8, 1.55, 0.42, 1.9, rgb(236, 176, 92), R(0.12, 0, 0))
	b:box(0, 1.02, -1.7, 1.4, 0.32, 1.7, rgb(222, 158, 78), R(-0.1, 0, 0))
	b:box(0, 1.24, -1.75, 1.2, 0.2, 1.5, rgb(214, 70, 90))
	for _, s in { -1, 1 } do
		for i = 0, 3 do
			b:cone(s * 0.66, 1.42, -1.1 - i * 0.42, 0.26, 0.2, WHITE, R(math.pi, 0, 0))
		end
		b:ball(s * 0.45, 1.95, -2.55, 0.3, 0.25, 0.3, CRUST)
	end
	b:eyes(2.35, -1.1, 0.48, 0.72)
	b:box(0, 1.25, 1.9, 1.3, 0.8, 1, rgb(236, 176, 92))
	b:box(0, 1.2, 2.7, 0.8, 0.5, 0.9, rgb(222, 158, 78))
	b:ball(0, 2.05, 0.35, 1.5, 0.35, 1.5, rgb(150, 78, 24), nil, { Reflectance = 0.1 })
	b:ball(0.85, 1.6, 0.2, 0.4, 1, 0.5, rgb(150, 78, 24))
	b:box(0, 2.35, 0.35, 0.7, 0.35, 0.7, rgb(255, 238, 130), R(0, 0.5, 0))
	b:ball(-0.65, 2.25, 0.75, 0.5, 0.55, 0.5, RED)
end

---------------------------------------------------------------- Tropen-Ei

function C.ananasso(b) -- Ananas-Pinguin
	for _, s in { -1, 1 } do
		b:ball(s * 0.5, 0.15, -0.3, 0.8, 0.3, 1.1, ORANGE)
		b:ball(s * 1.15, 1.6, 0, 0.35, 1.5, 0.9, rgb(204, 132, 34), R(0, 0, s * 0.35))
	end
	b:ball(0, 1.6, 0, 2.2, 2.8, 2, rgb(248, 184, 48))
	for row = 0, 3 do
		for i = 0, 6 do
			local a = i * math.pi * 2 / 7 + row * 0.45 + 0.4
			if math.sin(a) > -0.45 then
				local ring = math.sqrt(1 - ((row - 1.4) * 0.6 / 1.4) ^ 2)
				b:ball(math.cos(a) * 1.05 * ring, 0.8 + row * 0.6, math.sin(a) * 0.95 * ring, 0.3, 0.3, 0.3, rgb(204, 132, 34))
			end
		end
	end
	b:ball(0, 1.4, -0.45, 1.6, 2, 1.3, CREAM)
	b:eyes(2.25, -0.85, 0.4, 0.62)
	b:ball(0, 1.85, -1.1, 0.6, 0.32, 0.7, ORANGE)
	for i = 0, 6 do
		local a = i * math.pi * 2 / 7
		b:ball(math.cos(a) * 0.4, 3.35, math.sin(a) * 0.4, 0.4, 1.2, 0.2, if i % 2 == 0 then GREEN else DARKGREEN, R(0, -a + math.pi / 2, 0) * R(0.55, 0, 0))
	end
	b:ball(0, 3.6, 0, 0.4, 1.4, 0.4, GREEN)
end

function C.meloncino(b) -- Melonen-Hai
	b:ball(0, 1.75, 0, 2.3, 2, 3.8, rgb(56, 156, 74))
	for i = -2, 2 do
		b:ball(i * 0.45, 1.79, 0.05, 0.22, 2.02 - math.abs(i) * 0.2, 3.72 - math.abs(i) * 0.32, rgb(140, 214, 104))
	end
	b:ball(0, 1.45, -0.7, 1.9, 1.3, 2.6, rgb(250, 84, 96))
	b:mouth(1.25, -1.95, 1.25, 0.62)
	for i = -2, 2 do
		b:cone(i * 0.24, 1.52, -2, 0.24, 0.2, WHITE, R(math.pi, 0, 0))
	end
	b:eyes(2.2, -1.45, 0.7, 0.62)
	b:wedge(0, 3.05, 0.35, 0.3, 1.1, 1.3, rgb(38, 118, 58), R(0, math.pi, 0))
	for _, s in { -1, 1 } do
		b:ball(s * 1.45, 1.2, 0, 1.3, 0.25, 0.8, rgb(38, 118, 58), R(0, s * -0.4, s * -0.45))
		b:ball(0, 2 + s * 0.55, 2.25, 0.28, 1.3, 0.7, rgb(38, 118, 58), R(s * 0.6, 0, 0))
	end
	for _, p in { { -0.55, 0.95, -1.3 }, { 0.55, 0.95, -1.3 }, { 0, 0.85, -1 }, { -0.4, 0.85, -0.4 }, { 0.4, 0.85, -0.4 } } do
		b:ball(p[1], p[2], p[3], 0.16, 0.2, 0.26, BLACK)
	end
	b:ball(0, 0.3, 0, 1.5, 0.6, 1.7, rgb(120, 206, 255), nil, { Transparency = 0.25 })
end

function C.kiwino(b) -- Kiwi-Elefant
	local fur = rgb(140, 100, 58)
	b:legs(4, 0.9, 0.65, 0.65, 0.65, fur, rgb(110, 76, 42))
	b:ball(0, 1.75, 0.3, 2.4, 2, 2.6, fur)
	b:ball(0, 2.5, -1, 1.7, 1.6, 1.5, fur)
	for _, s in { -1, 1 } do
		b:disc(s * 1.3, 2.7, -0.7, 0.2, 1.8, fur)
		b:disc(s * 1.3, 2.7, -0.8, 0.2, 1.55, rgb(142, 208, 70))
		b:disc(s * 1.3, 2.7, -0.86, 0.2, 0.55, CREAM)
		for i = 0, 6 do
			local a = i * math.pi * 2 / 7
			b:ball(s * 1.3 + math.cos(a) * 0.45, 2.7 + math.sin(a) * 0.45, -0.96, 0.12, 0.16, 0.08, BLACK)
		end
		b:cone(s * 0.45, 2.05, -1.6, 0.6, 0.22, WHITE, R(-1.9, 0, 0))
	end
	for i = 0, 4 do
		b:ball(0, 2.2 - i * 0.3, -1.75 - math.sin(i * 0.8) * 0.28, 0.6 - i * 0.05, 0.5, 0.6 - i * 0.05, fur)
	end
	b:eyes(2.8, -1.6, 0.42, 0.52)
	b:ball(0, 3.35, -0.9, 0.5, 0.5, 0.5, GREEN)
end

function C.cocconuto(b) -- Kokosnuss-Krabbe
	local claw = rgb(240, 90, 60)
	for _, s in { -1, 1 } do
		for i = -1, 1 do
			b:ball(s * 1.35, 0.5, i * 0.55 + 0.2, 1.1, 0.28, 0.3, claw, R(0, 0, s * -0.6))
		end
		b:ball(s * 1.6, 1.5, -0.7, 0.4, 1.1, 0.4, claw, R(0, 0, s * -0.6))
		b:ball(s * 2, 2.25, -0.8, 1, 1.1, 0.6, claw)
		b:ball(s * 1.72, 2.75, -0.8, 0.35, 0.8, 0.45, claw, R(0, 0, s * 0.35))
		b:ball(s * 2.3, 2.75, -0.8, 0.35, 0.8, 0.45, claw, R(0, 0, s * -0.35))
		b:cyl(s * 0.45, 2.75, -0.5, 0.9, 0.16, claw)
	end
	b:ball(0, 1.4, 0, 2.5, 2.2, 2.3, rgb(112, 70, 44))
	b:ball(0, 1.95, 0, 2.3, 1.3, 2.1, WHITE)
	b:cyl(0, 2.42, 0, 0.2, 1.5, rgb(190, 236, 255))
	b:eyes(3.2, -0.55, 0.45, 0.7)
	b:mouth(1.35, -1.12, 0.8, 0.45)
	b:cheeks(1.55, -1.05, 0.72, 0.36)
	b:cyl(0.25, 3, 0.45, 1.5, 0.16, RED, R(0.2, 0, -0.3))
	b:cyl(-0.6, 3.05, 0.5, 1.2, 0.08, BROWN)
	b:cone(-0.6, 3.4, 0.5, 0.5, 1.5, YELLOW)
end

function C.ciliegia(b) -- Kirsch-Zwillinge
	for _, s in { -1, 1 } do
		local x = s * 1.05
		for _, f in { -1, 1 } do
			b:cyl(x + f * 0.32, 0.4, 0, 0.7, 0.22, BLACK)
			b:ball(x + f * 0.32, 0.14, -0.18, 0.45, 0.28, 0.65, YELLOW)
		end
		b:ball(x, 1.55, 0, 1.95, 1.9, 1.85, if s == 1 then rgb(214, 26, 60) else rgb(240, 48, 78), nil, { Reflectance = 0.08 })
		b:ball(x - 0.4, 2.1, -0.6, 0.4, 0.3, 0.2, rgb(255, 190, 200))
		for _, e in { -1, 1 } do
			b:ball(x + e * 0.35, 1.8, -0.8, 0.52, 0.6, 0.35, WHITE)
			b:ball(x + e * 0.35 - s * 0.08, 1.78, -0.93, 0.28, 0.34, 0.18, BLACK)
			b:ball(x + e * 0.35, 1.88, -1.01, 0.1, 0.1, 0.06, WHITE)
		end
		b:ball(x, 1.25, -0.9, 0.55, 0.3, 0.16, rgb(96, 10, 34))
		b:cyl(s * 0.6, 3.05, 0, 1.5, 0.16, DARKGREEN, R(0, 0, s * 0.62))
	end
	b:ball(0.55, 3.75, 0, 1.4, 0.2, 0.8, GREEN, R(0, 0, 0.3))
	b:ball(-0.55, 3.75, 0, 1.4, 0.2, 0.8, GREEN, R(0, 0, -0.3))
end

---------------------------------------------------------------- Eis-Ei

function C.gelatone(b) -- Eistüten-Bär
	b:legs(2, 0.7, 0.42, 0, 0.42, rgb(226, 164, 88), CRUST)
	b:cone(0, 2.3, 0, 1.9, 2, rgb(236, 176, 98), R(math.pi, 0, 0))
	for i = 0, 5 do
		local a = i * math.pi / 3
		b:ball(math.cos(a) * 0.8, 2.25, math.sin(a) * 0.8, 0.75, 0.6, 0.75, PINK)
	end
	b:ball(0, 2.85, 0, 2.2, 1.9, 2.1, PINK)
	for _, s in { -1, 1 } do
		b:ball(s * 0.8, 3.65, 0, 0.75, 0.75, 0.5, PINK)
		b:ball(s * 0.8, 3.65, -0.18, 0.42, 0.42, 0.3, rgb(120, 70, 50))
	end
	b:ball(0, 2.6, -0.95, 0.9, 0.65, 0.5, CREAM)
	b:ball(0, 2.75, -1.2, 0.32, 0.22, 0.2, rgb(120, 70, 50))
	b:eyes(3, -0.9, 0.48, 0.55)
	b:arms(1.9, 0.75, 0.9, 0.3, PINK, 1, PINK)
	for i, color in { YELLOW, GREEN, rgb(90, 180, 255), RED, WHITE, YELLOW } do
		local a = i * 1.05
		b:box(math.cos(a) * 0.6, 3.6 + (i % 2) * 0.08, math.sin(a) * 0.5 + 0.1, 0.1, 0.1, 0.36, color, R(0.3, a, 0))
	end
	b:ball(0, 3.95, 0.1, 0.5, 0.5, 0.5, RED)
end

function C.ghiacciolo(b) -- Eislutscher-Robbe
	b:ball(0, 0.6, 0.7, 1.8, 1.1, 2.9, rgb(90, 200, 250), nil, { Reflectance = 0.06 })
	b:ball(0, 1.6, -0.5, 1.9, 2.4, 1.7, rgb(90, 200, 250), nil, { Reflectance = 0.06 })
	b:ball(0, 2.6, -0.65, 1.75, 1.5, 1.6, rgb(255, 120, 150))
	b:ball(0, 3.05, -0.6, 1.3, 0.8, 1.2, rgb(255, 214, 90))
	for _, s in { -1, 1 } do
		b:ball(s * 1.15, 0.45, -0.6, 1.2, 0.25, 0.8, rgb(60, 160, 226), R(0, s * 0.4, s * 0.3))
		b:ball(s * 0.5, 0.55, 2.25, 0.8, 0.22, 1, rgb(60, 160, 226), R(0, s * 0.5, 0))
		b:ball(s * 0.25, 2.25, -1.45, 0.55, 0.42, 0.42, CREAM)
	end
	b:ball(0, 2.45, -1.62, 0.32, 0.22, 0.22, BLACK)
	b:eyes(2.8, -1.25, 0.46, 0.62)
	b:box(0, 1.35, 1.9, 0.4, 0.18, 1.8, rgb(224, 184, 126), R(-0.7, 0, 0))
end

function C.calzino(b) -- Socken-Yeti
	b:legs(2, 0.8, 0.6, 0, 0.75, WHITE, rgb(150, 206, 255))
	b:ball(0, 2, 0, 2.7, 2.7, 2.2, WHITE)
	for i = 0, 7 do
		local a = i * math.pi / 4
		b:ball(math.cos(a) * 1.05, 1.15, math.sin(a) * 0.85, 0.75, 0.9, 0.75, rgb(236, 246, 255))
	end
	b:ball(0, 2.35, -0.72, 1.75, 1.35, 0.95, rgb(150, 206, 255))
	b:eyes(2.6, -1.1, 0.42, 0.58)
	b:mouth(1.98, -1.13, 0.8, 0.36)
	for _, s in { -1, 1 } do
		b:cone(s * 0.2, 2.12, -1.24, 0.2, 0.16, WHITE, R(math.pi, 0, 0))
	end
	b:arms(2.4, 1.2, 1.4, 0.65, WHITE, 0.45, rgb(150, 206, 255))
	for i, color in { RED, WHITE, RED, WHITE } do
		b:cyl(0, 2.95 + i * 0.26, 0, 0.27, 2 - i * 0.1, color)
	end
	b:cyl(0.35, 4.1, 0, 0.75, 1.5, RED, R(0, 0, -0.7))
	b:ball(0.9, 4.25, 0, 0.95, 0.95, 1.2, RED)
end

function C.frigorello(b) -- Kühlschrank-Elch
	b:legs(4, 0.8, 0.65, 0.5, 0.4, BROWN, rgb(80, 50, 34))
	b:box(0, 2, 0.1, 2.1, 2.5, 1.7, rgb(156, 222, 226), nil, { Reflectance = 0.08 })
	b:box(0, 2.62, -0.8, 1.96, 1.1, 0.16, rgb(186, 238, 240))
	b:box(0, 1.36, -0.8, 1.96, 1.1, 0.16, rgb(186, 238, 240))
	b:box(-0.75, 1.6, -0.98, 0.12, 0.6, 0.16, rgb(220, 226, 236), nil, METAL)
	b:disc(0.45, 1.5, -0.92, 0.08, 0.35, RED)
	b:box(0.1, 1.15, -0.9, 0.5, 0.4, 0.06, YELLOW, R(0, 0, 0.15))
	b:ball(0, 3.4, -0.65, 1.3, 1.3, 1.4, BROWN)
	b:ball(0, 3.05, -1.4, 1.05, 0.85, 1.2, rgb(160, 108, 70))
	b:ball(0, 3.2, -1.95, 0.6, 0.36, 0.25, BLACK)
	b:eyes(3.72, -1.12, 0.4, 0.55)
	for _, s in { -1, 1 } do
		b:cyl(s * 0.95, 4.15, -0.5, 1.1, 0.22, CREAM, R(0, 0, s * -1))
		b:ball(s * 1.65, 4.6, -0.5, 1, 1.1, 0.25, CREAM, R(0, 0, s * -0.4))
		for i = 0, 2 do
			b:cone(s * (1.3 + i * 0.36), 4.95 - i * 0.12, -0.5, 0.5, 0.25, CREAM, R(0, 0, s * (0.1 - i * 0.4)))
		end
	end
end

function C.valanga(b) -- Narwal auf einer Schneewolke
	for _, p in { { 0, 0, 1.6 }, { -1.1, 0.2, 1.2 }, { 1.1, 0.2, 1.2 }, { 0, 1.2, 1.2 }, { 0, -1.1, 1.3 }, { -0.8, -0.8, 1 }, { 0.8, -0.8, 1 } } do
		b:ball(p[1], 0.5, p[2], p[3], 0.95, p[3], WHITE)
	end
	b:ball(0, 1.9, 0, 2.3, 2, 3.3, rgb(96, 128, 220))
	b:ball(0, 1.55, -0.3, 1.95, 1.4, 2.7, rgb(214, 230, 255))
	b:eyes(2.2, -1.32, 0.68, 0.62)
	b:mouth(1.6, -1.62, 0.7, 0.34)
	b:cheeks(1.85, -1.42, 0.78, 0.36)
	for i = 0, 5 do
		b:cyl(0, 2.8 + i * 0.3, -1.05 - i * 0.2, 0.36, 0.46 - i * 0.07, if i % 2 == 0 then YELLOW else rgb(255, 170, 214), R(-0.6, 0, 0), METAL)
	end
	for _, s in { -1, 1 } do
		b:ball(s * 1.3, 1.45, 0.1, 1.2, 0.26, 0.8, rgb(72, 100, 196), R(0, s * -0.3, s * -0.5))
		b:ball(s * 0.55, 2.35, 1.95, 1.1, 0.25, 0.75, rgb(72, 100, 196), R(0, s * -0.5, s * 0.3))
	end
	b:ball(0, 2.1, 1.55, 0.7, 0.7, 1, rgb(96, 128, 220))
end

---------------------------------------------------------------- Vulkan-Ei

function C.peperino(b) -- Chili-Drache
	b:legs(2, 0.75, 0.5, 0, 0.5, RED, ORANGE)
	b:ball(0, 1.6, 0.1, 1.8, 2.1, 1.7, RED, nil, { Reflectance = 0.06 })
	b:ball(0, 1.45, -0.4, 1.25, 1.6, 1.1, YELLOW)
	b:ball(0, 2.95, -0.35, 1.7, 1.5, 1.6, RED, nil, { Reflectance = 0.06 })
	b:ball(0, 2.65, -1.2, 1.1, 0.75, 0.8, rgb(250, 96, 70))
	b:ball(-0.22, 2.8, -1.55, 0.16, 0.2, 0.12, BLACK)
	b:ball(0.22, 2.8, -1.55, 0.16, 0.2, 0.12, BLACK)
	b:eyes(3.25, -0.95, 0.45, 0.6)
	b:ball(0, 3.7, -0.2, 1.2, 0.4, 1.2, DARKGREEN)
	b:cyl(0.1, 4.05, -0.1, 0.7, 0.26, DARKGREEN, R(0.25, 0, -0.3))
	for _, s in { -1, 1 } do
		b:wedge(s * 1.4, 2.2, 0.6, 0.14, 1.2, 1.5, ORANGE, R(0, s * 1.1, 0))
		b:cyl(s * 1.4, 2.8, 0.62, 1.6, 0.16, RED, R(0, 0, s * 1.35))
	end
	b:arms(1.9, 0.8, 0.6, 0.26, RED, 0.9, ORANGE)
	for i = 0, 3 do
		b:ball(math.sin(i * 0.5) * 0.4, 0.75 - i * 0.05, 0.9 + i * 0.42, 0.8 - i * 0.16, 0.75 - i * 0.14, 0.7, RED)
	end
	b:ball(0.4, 0.85, 2.45, 0.45, 0.7, 0.45, ORANGE, nil, NEON)
end

function C.pizzarello(b) -- Pizza-Rochen
	b:ball(0, 1.6, 0, 4.2, 0.6, 3, DOUGH)
	b:ball(0, 1.72, -0.05, 3.7, 0.6, 2.6, RED)
	b:ball(0, 1.8, -0.05, 3.5, 0.58, 2.4, rgb(255, 216, 98))
	for _, p in { { -1.05, 0.1 }, { 1.05, 0.15 }, { 0, 0.65 }, { -0.5, -0.35 }, { 0.6, -0.4 } } do
		b:cyl(p[1], 2.08 - math.abs(p[1]) * 0.06, p[2], 0.12, 0.6, rgb(206, 50, 44))
	end
	for _, p in { { -0.55, 0.45 }, { 0.6, 0.5 }, { 1.35, -0.2 } } do
		b:ball(p[1], 2.1, p[2], 0.45, 0.1, 0.25, GREEN, R(0, p[1], 0))
	end
	b:eyes(2.2, -1.05, 0.5, 0.72)
	b:mouth(1.55, -1.5, 1, 0.34)
	for _, s in { -1, 1 } do
		b:ball(s * 2.05, 1.85, 0.2, 1.1, 0.34, 1.7, CRUST, R(0, 0, s * 0.45))
		b:ball(s * 0.4, 1.05, -1.2, 0.2, 0.8, 0.2, rgb(255, 216, 98))
	end
	b:cyl(0, 1.6, 2.1, 1.6, 0.2, CRUST, R(math.pi / 2, 0, 0))
	b:ball(0, 1.6, 2.95, 0.5, 0.5, 0.5, RED)
	b:cyl(0, 0.55, 0, 1, 0.3, rgb(255, 255, 255), nil, { Transparency = 0.6 })
	b:cyl(0, 0.08, 0, 0.16, 2, rgb(196, 160, 110), nil, Build.Wood)
end

function C.tostapano(b) -- Toaster-Stier
	b:legs(4, 0.8, 0.8, 0.75, 0.5, rgb(90, 60, 54), BLACK)
	b:box(0, 1.8, 0.2, 2.4, 1.8, 2.3, rgb(214, 220, 232), nil, { Material = Enum.Material.Metal, Reflectance = 0.25 })
	b:box(0, 0.98, 0.2, 2.5, 0.25, 2.4, BLACK)
	b:box(-0.5, 2.7, 0.35, 0.5, 0.1, 1.7, BLACK)
	b:box(0.5, 2.7, 0.35, 0.5, 0.1, 1.7, BLACK)
	b:box(-0.5, 3, 0.35, 0.32, 0.9, 1.4, CRUST)
	b:box(0.5, 2.9, 0.35, 0.32, 0.7, 1.4, CRUST)
	b:box(-0.5, 3, 0.35, 0.36, 0.7, 1.2, DOUGH)
	b:box(0.5, 2.9, 0.35, 0.36, 0.5, 1.2, DOUGH)
	b:ball(0, 2.1, -1.3, 1.7, 1.6, 1.2, rgb(120, 74, 60))
	b:ball(0, 1.65, -1.85, 1.2, 0.8, 0.6, rgb(210, 160, 140))
	b:ball(-0.27, 1.75, -2.12, 0.2, 0.24, 0.12, BLACK)
	b:ball(0.27, 1.75, -2.12, 0.2, 0.24, 0.12, BLACK)
	b:cyl(0, 1.42, -2.15, 0.12, 0.55, YELLOW, R(math.pi / 2, 0, 0), METAL)
	b:eyes(2.42, -1.75, 0.42, 0.55, 0, rgb(96, 56, 46))
	for _, s in { -1, 1 } do
		b:cyl(s * 1.05, 2.75, -1.25, 0.8, 0.36, CREAM, R(0, 0, s * 1.2))
		b:cone(s * 1.4, 2.8, -1.25, 0.8, 0.34, CREAM, R(0, 0, s * -0.1))
	end
	b:box(1.3, 1.9, 0.4, 0.3, 0.3, 0.5, RED)
end

function C.fornello(b) -- Herd-Löwe
	b:legs(2, 0.6, 0.65, 0, 0.6, rgb(240, 176, 72), CRUST)
	b:box(0, 1.6, 0.25, 2.3, 2, 1.8, rgb(60, 64, 82))
	b:box(0, 1.35, -0.68, 1.7, 1.1, 0.12, BLACK)
	b:box(0, 1.35, -0.74, 1.45, 0.85, 0.08, ORANGE, nil, NEON)
	b:box(0, 2.05, -0.78, 1.7, 0.12, 0.2, rgb(220, 226, 236), nil, METAL)
	for i = 0, 9 do
		local a = i * math.pi / 5
		b:ball(math.cos(a) * 1.05, 3.45 + math.sin(a) * 0.95, -0.2, 0.75, 1.1, 0.6, if i % 2 == 0 then ORANGE else YELLOW, R(0, 0, a - math.pi / 2), NEON)
	end
	b:ball(0, 3.4, -0.45, 1.8, 1.65, 1.3, rgb(246, 190, 86))
	b:ball(-0.24, 3.08, -1.02, 0.52, 0.42, 0.4, CREAM)
	b:ball(0.24, 3.08, -1.02, 0.52, 0.42, 0.4, CREAM)
	b:ball(0, 3.3, -1.16, 0.34, 0.24, 0.2, BROWN)
	b:eyes(3.62, -0.95, 0.42, 0.55)
	b:arms(2.2, 1.15, 0.9, 0.42, rgb(246, 190, 86), 0.8, CRUST)
	b:ball(0, 1.9, 1.6, 0.25, 1.4, 0.25, rgb(246, 190, 86), R(0.7, 0, 0))
	b:ball(0, 2.5, 2.05, 0.6, 0.7, 0.6, ORANGE, nil, NEON)
end

function C.magmalone(b) -- Lava-Riese
	local rock = rgb(70, 58, 70)
	for _, s in { -1, 1 } do
		b:box(s * 0.65, 0.5, 0, 0.9, 1, 1, rock, R(0, s * 0.15, 0), { Material = Enum.Material.Slate })
		b:box(s * 1.75, 1.75, -0.15, 0.95, 1.1, 1, rock, R(0, 0, s * 0.2), { Material = Enum.Material.Slate })
		b:box(s * 1.9, 0.85, -0.3, 1.15, 1.1, 1.2, rock, R(0.1, 0, s * -0.1), { Material = Enum.Material.Slate })
		b:ball(s * 1.75, 2.35, -0.1, 0.9, 0.7, 0.9, ORANGE, nil, NEON)
	end
	b:box(0, 2, 0, 2.4, 1.9, 1.7, rock, nil, { Material = Enum.Material.Slate })
	b:ball(0, 2, -0.7, 1.4, 1.2, 0.6, ORANGE, nil, NEON)
	b:ball(0, 2, -0.8, 0.8, 0.7, 0.6, YELLOW, nil, NEON)
	b:box(0, 3.45, -0.15, 1.7, 1.3, 1.5, rock, R(0, 0, 0.04), { Material = Enum.Material.Slate })
	b:eyes(3.6, -0.92, 0.4, 0.58, 0, rock)
	b:box(0, 3.05, -0.92, 0.9, 0.2, 0.1, ORANGE, nil, NEON)
	b:cone(0, 4.05, 0, 0.7, 1.5, rock)
	b:ball(0, 4.75, 0, 0.7, 0.5, 0.7, ORANGE, nil, NEON)
	b:ball(0.35, 4.45, -0.35, 0.3, 0.8, 0.3, ORANGE, R(0.4, 0, -0.4), NEON)
	b:ball(-0.3, 4.4, -0.42, 0.26, 0.7, 0.26, YELLOW, R(0.4, 0, 0.4), NEON)
end

---------------------------------------------------------------- Galaxie-Ei

function C.satellino(b) -- Satelliten-Eule
	local gray = rgb(206, 214, 230)
	for _, s in { -1, 1 } do
		b:cone(s * 0.4, 0, -0.3, 0.45, 0.45, ORANGE)
		b:box(s * 1.35, 1.9, 0.1, 0.5, 0.15, 0.15, gray, nil, METAL)
		b:box(s * 2.25, 1.9, 0.1, 1.4, 1.3, 0.12, rgb(40, 70, 170), nil, { Reflectance = 0.2 })
		for i = -1, 1 do
			b:box(s * 2.25 + i * 0.42, 1.9, 0.02, 0.05, 1.3, 0.05, gray)
		end
		b:box(s * 2.25, 1.9, 0.02, 1.4, 0.05, 0.05, gray)
	end
	b:ball(0, 1.65, 0.1, 2.1, 2.5, 1.9, gray, nil, { Reflectance = 0.12 })
	b:ball(0, 1.3, -0.45, 1.4, 1.6, 1.2, rgb(126, 100, 214))
	b:disc(-0.5, 2.3, -0.8, 0.2, 1.05, YELLOW, METAL)
	b:disc(0.5, 2.3, -0.8, 0.2, 1.05, YELLOW, METAL)
	b:eyes(2.3, -0.95, 0.5, 0.8)
	b:cone(0, 2, -1, 0.45, 0.32, ORANGE, R(-2.4, 0, 0))
	b:cyl(0, 3.05, 0.1, 0.7, 0.14, gray, nil, METAL)
	b:ball(0, 3.55, 0.1, 1.5, 0.4, 1.5, gray, R(-0.4, 0, 0))
	b:ball(0, 3.62, 0, 1.25, 0.3, 1.25, rgb(126, 100, 214), R(-0.4, 0, 0))
	b:ball(0, 4, -0.15, 0.28, 0.28, 0.28, RED, nil, NEON)
end

function C.ciambella(b) -- Donut-Ufo mit Alien
	for i = 0, 11 do
		local a = i * math.pi / 6
		b:ball(math.cos(a) * 1.35, 1.35, math.sin(a) * 1.35, 1.25, 0.9, 1.25, DOUGH)
		b:ball(math.cos(a) * 1.35, 1.6, math.sin(a) * 1.35, 1.2, 0.7, 1.2, rgb(255, 110, 190))
	end
	local mix = { YELLOW, GREEN, rgb(90, 200, 255), WHITE, RED }
	for i = 0, 14 do
		local a = i * 0.84
		local r = 1.2 + (i % 3) * 0.22
		b:box(math.cos(a) * r, 1.96, math.sin(a) * r, 0.1, 0.1, 0.34, mix[i % 5 + 1], R(0, i * 1.3, 0))
	end
	b:ball(0, 2.1, 0, 1.1, 1.5, 1, rgb(130, 232, 120))
	b:ball(0, 3, 0, 1.8, 1.35, 1.4, rgb(130, 232, 120))
	for _, s in { -1, 1 } do
		b:ball(s * 0.42, 3.05, -0.55, 0.62, 0.8, 0.4, BLACK, R(0, 0, s * 0.35), { Reflectance = 0.15 })
		b:ball(s * 0.5, 3.25, -0.72, 0.18, 0.2, 0.1, WHITE)
		b:cyl(s * 0.4, 3.8, 0, 0.7, 0.1, rgb(130, 232, 120), R(0, 0, s * -0.3))
		b:ball(s * 0.52, 4.18, 0, 0.32, 0.32, 0.32, YELLOW, nil, NEON)
	end
	b:mouth(2.6, -0.6, 0.45, 0.2)
	b:cone(0, 0, 0, 1.1, 2.2, rgb(150, 255, 190), nil, { Material = Enum.Material.Neon, Transparency = 0.6 })
end

function C.astronello(b) -- Astronauten-Hamster
	b:legs(2, 0.7, 0.5, 0, 0.65, WHITE, rgb(90, 130, 230))
	b:ball(0, 1.55, 0, 2, 1.8, 1.7, WHITE)
	b:box(0, 1.6, 0.95, 1.5, 1.5, 0.7, rgb(190, 200, 220), nil, METAL)
	b:box(0, 1.5, -0.8, 0.9, 0.5, 0.25, rgb(70, 80, 110))
	b:ball(-0.25, 1.5, -0.95, 0.2, 0.2, 0.12, RED, nil, NEON)
	b:ball(0.05, 1.5, -0.95, 0.2, 0.2, 0.12, GREEN, nil, NEON)
	b:arms(2, 0.9, 1, 0.5, WHITE, 0.7, rgb(90, 130, 230))
	b:ball(0, 3.05, -0.1, 1.75, 1.5, 1.5, rgb(236, 170, 92))
	b:ball(-0.42, 2.8, -0.65, 0.75, 0.62, 0.55, CREAM)
	b:ball(0.42, 2.8, -0.65, 0.75, 0.62, 0.55, CREAM)
	b:box(0, 2.6, -0.85, 0.26, 0.26, 0.08, WHITE)
	b:ball(0, 2.98, -0.86, 0.24, 0.18, 0.16, PINK)
	b:eyes(3.3, -0.68, 0.38, 0.48)
	b:ball(-0.6, 3.75, 0, 0.5, 0.5, 0.3, rgb(236, 170, 92))
	b:ball(0.6, 3.75, 0, 0.5, 0.5, 0.3, rgb(236, 170, 92))
	b:cyl(0, 2.3, -0.05, 0.24, 1.9, ORANGE)
	b:ball(0, 3.15, -0.05, 2.5, 2.2, 2.3, rgb(190, 230, 255), nil, { Material = Enum.Material.Glass, Transparency = 0.75 })
end

function C.razzolo(b) -- Raketen-Giraffe
	local coat, spot = rgb(255, 206, 88), rgb(206, 124, 44)
	for i = 0, 2 do
		local a = i * math.pi * 2 / 3 + math.pi / 2
		b:wedge(math.cos(a) * 1.05, 0.9, math.sin(a) * 1.05, 0.2, 1.2, 0.9, RED, R(0, -a + math.pi / 2 + math.pi, 0))
	end
	b:cone(0, 0.65, 0, 0.6, 0.95, ORANGE, R(math.pi, 0, 0), NEON)
	b:cyl(0, 0.75, 0, 0.35, 1.2, rgb(90, 96, 120), nil, METAL)
	b:cyl(0, 1.7, 0, 1.6, 1.7, WHITE)
	b:cyl(0, 1.05, 0, 0.3, 1.74, RED)
	b:disc(0, 1.8, -0.82, 0.15, 0.7, rgb(90, 96, 120), METAL)
	b:disc(0, 1.8, -0.87, 0.15, 0.5, rgb(120, 214, 255))
	b:cyl(0, 2.55, 0, 0.25, 1.4, RED)
	b:cyl(0, 3.4, 0, 1.6, 0.8, coat)
	for _, p in { { 0.3, 2.95, -0.25 }, { -0.32, 3.25, -0.18 }, { 0.32, 3.6, 0.1 }, { -0.1, 3.7, -0.35 }, { 0.05, 3.1, 0.35 } } do
		b:ball(p[1], p[2], p[3], 0.34, 0.4, 0.34, spot)
	end
	b:ball(0, 4.5, -0.25, 1.2, 1.1, 1.3, coat)
	b:ball(0, 4.25, -0.95, 0.9, 0.7, 0.9, CREAM)
	b:ball(-0.2, 4.38, -1.35, 0.13, 0.17, 0.1, BROWN)
	b:ball(0.2, 4.38, -1.35, 0.13, 0.17, 0.1, BROWN)
	b:eyes(4.75, -0.7, 0.38, 0.5)
	for _, s in { -1, 1 } do
		b:cyl(s * 0.28, 5.2, -0.1, 0.5, 0.13, spot)
		b:ball(s * 0.28, 5.5, -0.1, 0.28, 0.28, 0.28, RED, nil, NEON)
		b:ball(s * 0.75, 4.75, -0.05, 0.65, 0.3, 0.2, coat, R(0, 0, s * 0.3))
	end
end

function C.buconero(b) -- Wal mit schwarzem Loch
	local deep = rgb(44, 30, 96)
	b:ball(0, 2, 0, 2.9, 2.4, 3.8, deep, nil, { Reflectance = 0.05 })
	b:ball(0, 1.55, -0.45, 2.5, 1.5, 3.1, rgb(154, 120, 240))
	b:eyes(2.2, -1.5, 0.95, 0.6)
	b:mouth(1.55, -1.95, 1.2, 0.4)
	for _, s in { -1, 1 } do
		b:ball(s * 1.7, 1.4, 0, 1.4, 0.3, 0.9, deep, R(0, s * -0.3, s * -0.5))
		b:ball(s * 0.7, 2.7, 2.25, 1.4, 0.3, 0.9, deep, R(0, s * -0.5, s * 0.35))
	end
	b:ball(0, 2.35, 1.8, 0.9, 0.9, 1.2, deep)
	for _, p in { { -0.8, 2.85, 0.3 }, { 0.9, 2.8, -0.2 }, { 0.3, 3.05, 0.9 }, { -1.15, 2.4, -0.5 }, { 1.2, 2.3, 0.8 }, { -0.3, 3.1, -0.6 } } do
		b:ball(p[1], p[2], p[3], 0.2, 0.2, 0.2, rgb(255, 244, 180), nil, NEON)
	end
	b:cyl(0, 3.9, 0, 0.1, 2.6, rgb(255, 150, 60), R(0.35, 0, 0.1), { Material = Enum.Material.Neon, Transparency = 0.25 })
	b:cyl(0, 3.9, 0, 0.14, 2, rgb(255, 224, 140), R(0.35, 0, 0.1), NEON)
	b:ball(0, 3.92, 0, 1.25, 1.25, 1.25, rgb(6, 4, 12))
	b:ball(0, 0.35, 0, 1.6, 0.7, 2, rgb(180, 120, 255), nil, { Material = Enum.Material.Neon, Transparency = 0.5 })
end

---------------------------------------------------------------- Traum-Ei

function C.cuscino(b) -- Kissen-Schaf
	b:legs(4, 0.8, 0.7, 0.6, 0.42, rgb(80, 70, 90), BLACK)
	b:ball(0, 1.75, 0.2, 2.9, 1.6, 3, rgb(196, 214, 255))
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			b:ball(x * 1.1, 1.75, 0.2 + z * 1.15, 0.9, 0.7, 0.9, rgb(196, 214, 255))
			b:ball(x * 1.5, 1.75, 0.2 + z * 1.55, 0.32, 0.32, 0.32, YELLOW)
		end
	end
	b:cyl(0, 1.75, 0.2, 0.12, 3.02, WHITE)
	b:ball(0, 2.55, -1.35, 1.25, 1.35, 1.1, rgb(80, 70, 90))
	for _, p in { { 0, 3.25, 0.9 }, { -0.5, 3.1, 0.75 }, { 0.5, 3.1, 0.75 } } do
		b:ball(p[1], p[2], -1.25, p[3], p[3] * 0.8, p[3], WHITE)
	end
	b:eyes(2.68, -1.82, 0.34, 0.5, 0, rgb(110, 98, 124))
	b:ball(0, 2.25, -1.88, 0.3, 0.18, 0.14, PINK)
	for _, s in { -1, 1 } do
		b:ball(s * 0.85, 2.65, -1.25, 0.8, 0.32, 0.3, rgb(80, 70, 90), R(0, 0, s * -0.4))
	end
	b:cone(0.25, 3.4, -1.15, 1.1, 0.9, rgb(120, 90, 220), R(0.2, 0, -0.4))
	b:ball(0.75, 4.4, -0.95, 0.42, 0.42, 0.42, WHITE)
end

function C.nuvoletta(b) -- Wolken-Einhorn
	for _, p in { { 0, 1.7, 0.3, 1.9 }, { -0.7, 1.5, 0.6, 1.4 }, { 0.7, 1.5, 0.6, 1.4 }, { 0, 1.6, 1.3, 1.4 }, { 0, 2.15, 0.5, 1.4 }, { -0.5, 1.5, -0.3, 1.3 }, { 0.5, 1.5, -0.3, 1.3 } } do
		b:ball(p[1], p[2], p[3], p[4], p[4] * 0.85, p[4], WHITE)
	end
	b:legs(4, 0.9, 0.55, 0.65, 0.42, WHITE, rgb(214, 160, 255))
	b:ball(0, 2.6, -0.85, 1, 1.6, 1, WHITE, R(0.35, 0, 0))
	b:ball(0, 3.25, -1.2, 1.4, 1.3, 1.4, WHITE)
	b:ball(0, 2.95, -1.8, 0.95, 0.75, 0.75, rgb(255, 214, 234))
	b:eyes(3.45, -1.75, 0.4, 0.55)
	b:cheeks(3.08, -1.82, 0.56, 0.3)
	for i = 0, 3 do
		b:cyl(0, 3.95 + i * 0.26, -1.45 - i * 0.1, 0.28, 0.4 - i * 0.09, if i % 2 == 0 then YELLOW else rgb(255, 240, 170), R(-0.35, 0, 0), NEON)
	end
	local rainbow = { RED, ORANGE, YELLOW, GREEN, rgb(90, 170, 255), rgb(180, 110, 255) }
	for i, color in rainbow do
		b:ball(0, 3.95 - i * 0.3, -0.75 + i * 0.12, 0.42, 0.55, 0.6, color)
		b:ball(-0.45 + i * 0.13, 1.7 - i * 0.04, 1.95 + (i % 2) * 0.12, 0.28, 1.6, 0.4, color, R(-0.5, 0, 0))
	end
	for _, s in { -1, 1 } do
		b:cone(s * 0.45, 3.75, -1.05, 0.45, 0.32, WHITE, R(0, 0, s * -0.3))
	end
end

function C.orologio(b) -- Uhren-Schildkröte
	local skin = rgb(122, 204, 150)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			b:ball(x * 1.05, 0.45, z * 0.95 + 0.2, 0.85, 0.9, 0.95, skin)
		end
	end
	b:ball(0, 1.2, 0.2, 3, 1.5, 3, rgb(150, 100, 60))
	b:cyl(0, 1.55, 0.2, 0.3, 3, YELLOW, nil, METAL)
	b:ball(0, 1.75, 0.2, 2.7, 1.5, 2.7, rgb(186, 128, 76))
	b:cyl(0, 2.35, 0.2, 0.5, 2, YELLOW, R(-0.3, 0, 0), METAL)
	b:cyl(0, 2.42, 0.18, 0.5, 1.75, CREAM, R(-0.3, 0, 0))
	for i = 0, 11 do
		local a = i * math.pi / 6
		local cf = CFrame.new(0, 2.42, 0.18) * R(-0.3, 0, 0) * CFrame.new(math.cos(a) * 0.72, 0.27, math.sin(a) * 0.72)
		b:ball(cf.X, cf.Y, cf.Z, 0.13, 0.1, 0.13, BLACK)
	end
	local face = CFrame.new(0, 2.42, 0.18) * R(-0.3, 0, 0) * CFrame.new(0, 0.29, 0)
	local h = face * R(0, 0.9, 0) * CFrame.new(0, 0, -0.22)
	b:box(h.X, h.Y, h.Z, 0.12, 0.06, 0.5, BLACK, h.Rotation)
	local m = face * R(0, -0.7, 0) * CFrame.new(0, 0, -0.3)
	b:box(m.X, m.Y, m.Z, 0.08, 0.06, 0.68, RED, m.Rotation)
	b:ball(0, 1.85, -1.75, 1.4, 1.35, 1.35, skin)
	b:eyes(2.12, -2.25, 0.38, 0.55)
	b:mouth(1.6, -2.36, 0.6, 0.28)
	b:cyl(0, 2.7, -1.7, 0.7, 1, BLACK)
	b:cyl(0, 2.45, -1.7, 0.12, 1.5, BLACK)
	b:cyl(0, 2.58, -1.7, 0.15, 1.03, RED)
	b:ball(0, 0.75, 1.9, 0.4, 0.4, 0.8, skin)
end

function C.discobollo(b) -- Discokugel-Fuchs
	local fox = rgb(255, 126, 50)
	b:legs(2, 0.8, 0.5, 0, 0.42, fox, BLACK)
	b:ball(0, 1.85, 0.1, 2.3, 2.3, 2.3, rgb(196, 206, 230), nil, { Material = Enum.Material.Metal, Reflectance = 0.45 })
	local lights = { rgb(255, 90, 180), rgb(90, 220, 255), YELLOW, rgb(170, 120, 255) }
	for row = -2, 2 do
		local count = 9 - math.abs(row) * 2
		for i = 0, count - 1 do
			local a = i * math.pi * 2 / count + row * 0.3
			local up = row * 0.42
			local r = math.cos(up) * 1.13
			b:box(math.cos(a) * r, 1.85 + math.sin(up) * 1.13, 0.1 + math.sin(a) * r, 0.36, 0.36, 0.1, lights[(i + row) % 4 + 1], R(0, -a + math.pi / 2, 0) * R(up, 0, 0), if (i + row) % 2 == 0 then NEON else METAL)
		end
	end
	b:ball(0, 3.45, -0.35, 1.8, 1.4, 1.5, fox)
	b:ball(0, 3.15, -1.05, 0.85, 0.6, 1, WHITE)
	b:ball(0, 3.28, -1.52, 0.28, 0.24, 0.22, BLACK)
	for _, s in { -1, 1 } do
		b:cone(s * 0.6, 3.9, -0.25, 0.95, 0.75, fox, R(0, 0, s * -0.2))
		b:box(s * 0.42, 3.6, -1.02, 0.72, 0.42, 0.14, rgb(255, 60, 170), R(0, 0, s * 0.12), NEON)
	end
	b:box(0, 3.62, -1.03, 0.3, 0.1, 0.12, WHITE)
	b:arms(2.4, 1.05, 1, 0.3, fox, 2.4, BLACK)
	b:ball(0.2, 1.5, 1.7, 0.95, 0.95, 1.8, fox, R(0.5, 0, 0))
	b:ball(0.2, 2.05, 2.4, 0.7, 0.7, 0.9, WHITE, R(0.5, 0, 0))
end

function C.imperatore(b) -- Kaiser aller Eier
	b:legs(2, 0.7, 0.55, 0, 0.45, YELLOW, RED)
	b:ball(0, 1.75, 0, 2.5, 2.5, 2.4, CREAM, nil, { Reflectance = 0.05 })
	b:ball(0, 2.25, 0, 2.34, 2.8, 2.24, CREAM, nil, { Reflectance = 0.05 })
	b:cyl(0, 1.4, 0, 0.35, 2.52, rgb(150, 60, 220))
	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		b:ball(math.cos(a) * 1.24, 1.4, math.sin(a) * 1.2, 0.3, 0.3, 0.3, if i % 2 == 0 then rgb(90, 220, 255) else rgb(255, 80, 150), nil, NEON)
	end
	b:eyes(2.7, -1, 0.45, 0.68)
	b:mouth(2, -1.17, 0.7, 0.34)
	for _, s in { -1, 1 } do
		b:ball(s * 0.36, 2.28, -1.16, 0.8, 0.26, 0.24, WHITE, R(0, 0, s * 0.35))
		for i = 0, 3 do
			b:ball(s * (1.7 + i * 0.32), 2.5 + i * 0.28, 0.55, 0.5, 1.8 - i * 0.22, 0.25, if i % 2 == 0 then WHITE else rgb(255, 226, 130), R(0, 0, s * (-0.35 - i * 0.22)))
		end
	end
	b:crown(3.8, 1.5)
	b:arms(1.9, 1.15, 0.75, 0.3, CREAM, 0.9, WHITE)
	b:cyl(1.95, 1.75, -0.3, 2.4, 0.14, YELLOW, nil, METAL)
	b:ball(1.95, 3.1, -0.3, 0.5, 0.65, 0.5, rgb(255, 80, 150), nil, NEON)
end

local Creatures = {}

local function rainbow(_: Color3, index: number): (Color3, Enum.Material?, number?)
	return Color3.fromHSV(index * 0.071 % 1, 0.62, 1), nil, 0.12
end

-- Augen bleiben in jeder Mutation Augen
local function keepEyes(paint: Build.Paint): Build.Paint
	return function(color, index)
		if color == WHITE or color == BLACK or color == rgb(28, 24, 34) then
			return color
		end
		return paint(color, index)
	end
end

local PAINTS: { [string]: Build.Paint } = {
	gold = keepEyes(function(color)
		local _, _, v = color:ToHSV()
		return rgb(255, 196, 40):Lerp(rgb(150, 92, 10), (1 - v) * 0.8), Enum.Material.Metal, 0.25
	end),
	diamond = keepEyes(function(color)
		local _, _, v = color:ToHSV()
		return rgb(170, 240, 255):Lerp(rgb(40, 120, 200), (1 - v) * 0.8), Enum.Material.Glass, 0.3
	end),
	rainbow = keepEyes(rainbow),
	shadow = function()
		return rgb(74, 62, 112), Enum.Material.SmoothPlastic, 0
	end,
}

function Creatures.make(id: string, scale: number?, mutation: string?): Model
	local b = Build.new(id, scale, if mutation then PAINTS[mutation] else nil)
	C[id](b)
	return b:finish()
end

function Creatures.has(id: string): boolean
	return C[id] ~= nil
end

return Creatures
