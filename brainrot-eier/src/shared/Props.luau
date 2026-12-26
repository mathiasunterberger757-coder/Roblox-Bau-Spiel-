--!strict
-- Podeste, Sparschwein und die 16 kleinen Dinge, die den Hof schöner machen.
local Build = require(script.Parent.Build)
type B = Build.Build

local rgb = Color3.fromRGB
local R = CFrame.Angles
local NEON, METAL, WOOD = Build.Neon, Build.Metal, Build.Wood
local WHITE, GREEN, DARKGREEN, BROWN = rgb(255, 255, 255), rgb(104, 200, 92), rgb(52, 146, 70), rgb(140, 92, 56)
local RED, YELLOW, PINK, BLUE = rgb(238, 76, 76), rgb(255, 212, 66), rgb(255, 140, 190), rgb(90, 180, 255)
local STONE = { Material = Enum.Material.Slate }
local GRASS = { Material = Enum.Material.Grass }

local Props = {}
local D: { [string]: (b: B) -> () } = {}

function D.flowers(b)
	b:box(0, 0.3, 0, 4, 0.6, 1.6, BROWN, nil, WOOD)
	b:box(0, 0.62, 0, 3.7, 0.1, 1.3, rgb(92, 62, 44))
	for i = 0, 4 do
		local x = -1.5 + i * 0.75
		local color = ({ RED, YELLOW, PINK, BLUE, WHITE })[i + 1]
		b:cyl(x, 1.1, 0, 1, 0.14, DARKGREEN)
		for k = 0, 4 do
			local a = k * math.pi * 2 / 5
			b:ball(x + math.cos(a) * 0.26, 1.75 + math.sin(a) * 0.26, -0.05, 0.36, 0.36, 0.2, color)
		end
		b:ball(x, 1.75, -0.14, 0.3, 0.3, 0.24, YELLOW)
	end
end

function D.lamp(b)
	b:cyl(0, 0.2, 0, 0.4, 1.3, rgb(70, 74, 100), nil, METAL)
	b:cyl(0, 2.6, 0, 5, 0.32, rgb(70, 74, 100), nil, METAL)
	local bulb = b:ball(0, 5.4, 0, 1.5, 1.8, 1.5, rgb(255, 236, 170), nil, NEON)
	b:cyl(0, 6.3, 0, 0.3, 1.2, rgb(70, 74, 100), nil, METAL)
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 226, 160)
	light.Range = 14
	light.Brightness = 0.8
	light.Parent = bulb
end

function D.bench(b)
	for _, x in { -1.5, 1.5 } do
		b:box(x, 0.6, 0, 0.3, 1.2, 1.4, rgb(70, 74, 100), nil, METAL)
	end
	for i = -1, 1 do
		b:box(0, 1.25, i * 0.46, 4, 0.2, 0.4, rgb(255, 170, 90), nil, WOOD)
		b:box(0, 2.1 + i * 0.42, 0.85, 4, 0.34, 0.2, rgb(255, 170, 90), R(0.15, 0, 0), WOOD)
	end
end

function D.mushrooms(b)
	for _, p in { { 0, 0, 1.5, RED }, { 1.4, 0.4, 0.9, PINK }, { -1.3, 0.5, 1.1, YELLOW }, { 0.7, -1.1, 0.7, BLUE } } do
		local x, z, s, color = p[1] :: number, p[2] :: number, p[3] :: number, p[4] :: any
		b:cyl(x, s * 0.8, z, s * 1.6, s * 0.6, rgb(255, 244, 220))
		b:ball(x, s * 1.75, z, s * 2, s * 1.2, s * 2, color)
		for k = 0, 3 do
			local a = k * math.pi / 2 + 0.5
			b:ball(x + math.cos(a) * s * 0.6, s * 2.1, z + math.sin(a) * s * 0.6, s * 0.36, s * 0.24, s * 0.36, WHITE)
		end
	end
end

function D.signpost(b)
	b:box(0, 2, 0, 0.4, 4, 0.4, BROWN, nil, WOOD)
	for i, color in { PINK, YELLOW, BLUE } do
		local s = if i % 2 == 0 then -1 else 1
		b:box(s * 0.6, 4.1 - i * 0.85, -0.25, 2.6, 0.6, 0.2, color, R(0, s * 0.15, s * 0.05))
		b:box(s * 1.95, 4.1 - i * 0.85, -0.25 + 0.2 * -1, 0.45, 0.45, 0.2, color, R(0, s * 0.15, math.pi / 4))
	end
end

function D.pond(b)
	b:cyl(0, 0.12, 0, 0.24, 6.4, rgb(168, 166, 180), nil, STONE)
	b:cyl(0, 0.2, 0, 0.2, 5.6, rgb(80, 190, 240), nil, { Material = Enum.Material.Glass, Reflectance = 0.15 })
	for i = 0, 10 do
		local a = i * math.pi * 2 / 11
		b:ball(math.cos(a) * 3, 0.3, math.sin(a) * 3, 1.3, 0.8, 1, rgb(150 + i % 3 * 16, 150 + i % 3 * 14, 170), R(0, a, 0), STONE)
	end
	b:cyl(1, 0.34, 0.8, 0.08, 1.4, GREEN)
	b:ball(1, 0.55, 0.8, 0.6, 0.45, 0.6, PINK)
	b:ball(-0.9, 0.55, -0.3, 1, 0.75, 1.3, YELLOW)
	b:ball(-0.9, 1.1, -0.75, 0.75, 0.7, 0.7, YELLOW)
	b:ball(-0.9, 1, -1.15, 0.4, 0.15, 0.4, rgb(255, 146, 44))
end

function D.scarecrow(b)
	b:box(0, 2, 0, 0.3, 4, 0.3, BROWN, nil, WOOD)
	b:box(0, 2.9, 0, 4.4, 0.3, 0.3, BROWN, nil, WOOD)
	b:box(0, 2.4, 0, 1.7, 1.8, 0.9, rgb(70, 120, 200))
	b:box(-1.4, 2.9, 0, 1.4, 0.65, 0.7, RED)
	b:box(1.4, 2.9, 0, 1.4, 0.65, 0.7, RED)
	b:ball(0, 4.1, 0, 1.6, 1.5, 1.5, rgb(236, 200, 130))
	b:eyes(4.25, -0.65, 0.34, 0.45)
	b:cone(0, 4, -0.7, 0.8, 0.3, rgb(255, 146, 44), R(-math.pi / 2, 0, 0))
	b:cyl(0, 4.7, 0, 0.14, 2.4, rgb(210, 160, 70))
	b:cone(0, 4.75, 0, 1.3, 1.4, rgb(210, 160, 70))
end

function D.swing(b)
	for _, x in { -2.2, 2.2 } do
		for _, z in { -1, 1 } do
			b:cyl(x, 2.5, z * 0.8, 5.2, 0.28, RED, R(z * -0.3, 0, 0))
		end
	end
	b:cyl(0, 4.95, 0, 4.9, 0.28, YELLOW, R(0, 0, math.pi / 2))
	for _, x in { -0.8, 0.8 } do
		b:cyl(x, 3.1, 0, 3.5, 0.1, rgb(220, 224, 236), nil, METAL)
	end
	b:box(0, 1.35, 0, 2.1, 0.2, 0.9, BLUE, nil, WOOD)
end

function D.haystack(b)
	local straw = rgb(238, 196, 96)
	b:cyl(-1.1, 1.1, 0, 2.4, 2.2, straw, R(math.pi / 2, 0, 0), GRASS)
	b:cyl(1.2, 1.1, 0, 2.4, 2.2, straw, R(math.pi / 2, 0, 0), GRASS)
	b:cyl(0, 2.95, 0, 2.4, 2.1, straw, R(math.pi / 2, 0, 0), GRASS)
	for _, p in { { -1.1, 1.1 }, { 1.2, 1.1 }, { 0, 2.95 } } do
		b:disc(p[1], p[2], 0, 2.5, 1.5, rgb(214, 164, 72), GRASS)
		b:disc(p[1], p[2], 0, 2.6, 0.6, straw, GRASS)
	end
end

function D.tree(b)
	b:cyl(0, 2, 0, 4, 1.1, BROWN, nil, { Material = Enum.Material.Wood })
	for _, p in { { 0, 5.4, 0, 4.4 }, { -1.5, 4.6, 0.3, 3 }, { 1.5, 4.6, -0.3, 3 }, { 0, 4.6, -1.4, 2.8 }, { 0, 4.6, 1.4, 2.8 } } do
		b:ball(p[1], p[2], p[3], p[4], p[4] * 0.85, p[4], if p[4] > 4 then rgb(255, 170, 206) else rgb(255, 148, 190))
	end
	for i = 0, 5 do
		local a = i * math.pi / 3
		b:ball(math.cos(a) * 2.1, 4.4 + (i % 2) * 1.2, math.sin(a) * 2.1, 0.5, 0.5, 0.5, WHITE)
	end
end

function D.fountain(b)
	b:cyl(0, 0.5, 0, 1, 5.4, rgb(214, 208, 224), nil, STONE)
	b:cyl(0, 0.95, 0, 0.3, 4.8, BLUE, nil, { Material = Enum.Material.Glass, Reflectance = 0.15 })
	b:cyl(0, 1.7, 0, 2.6, 0.8, rgb(214, 208, 224), nil, STONE)
	b:cyl(0, 3, 0, 0.4, 2.6, rgb(214, 208, 224), nil, STONE)
	b:cyl(0, 3.2, 0, 0.12, 2.2, BLUE, nil, { Material = Enum.Material.Glass })
	b:ball(0, 4, 0, 1.1, 1.5, 1.1, rgb(255, 244, 214))
	for i = 0, 5 do
		local a = i * math.pi / 3
		b:ball(math.cos(a) * 1.3, 2.1, math.sin(a) * 1.3, 0.24, 1.9, 0.24, rgb(170, 226, 255), nil, { Transparency = 0.3 })
	end
end

function D.windmill(b)
	b:cone(0, 0, 0, 9, 4, rgb(255, 246, 226))
	b:cyl(0, 3.4, 0, 6.8, 2.4, rgb(255, 246, 226))
	b:cone(0, 6.8, 0, 2.2, 3.2, RED)
	b:box(0, 1.1, -1.9, 1.3, 2.2, 0.4, BROWN, nil, WOOD)
	b:disc(0, 4.4, -1.2, 0.3, 1, BLUE)
	b:disc(0, 6.4, -1.6, 0.8, 0.8, YELLOW)
	for i = 0, 3 do
		local rot = R(0, 0, i * math.pi / 2 + 0.4)
		local cf = CFrame.new(0, 6.4, -1.8) * rot * CFrame.new(0, 2, 0)
		b:box(cf.X, cf.Y, cf.Z, 0.2, 3.6, 0.2, BROWN, rot)
		local sail = cf * CFrame.new(0.5, 0.3, 0)
		b:box(sail.X, sail.Y, sail.Z, 0.9, 2.8, 0.1, if i % 2 == 0 then WHITE else PINK, rot)
	end
end

function D.balloon(b)
	b:box(0, 1, 0, 1.8, 1.4, 1.8, rgb(206, 150, 84), nil, WOOD)
	for _, x in { -0.8, 0.8 } do
		for _, z in { -0.8, 0.8 } do
			b:cyl(x, 2.7, z, 2.2, 0.1, BROWN)
		end
	end
	b:ball(0, 6.2, 0, 5.4, 6, 5.4, RED)
	for i = 0, 2 do
		b:ball(0, 6.2, 0, 5.46, 6.02, 1.3, if i == 0 then YELLOW elseif i == 1 then WHITE else BLUE, R(0, i * math.pi / 3, 0))
	end
	b:cyl(0, 3.6, 0, 0.5, 2, YELLOW)
end

function D.rocket(b)
	b:cyl(0, 0.2, 0, 0.4, 4.4, rgb(120, 124, 150), nil, METAL)
	b:cyl(0, 3.6, 0, 5, 2.4, WHITE, nil, { Reflectance = 0.08 })
	b:cone(0, 6.1, 0, 2.6, 2.4, RED)
	b:cyl(0, 5.2, 0, 0.4, 2.46, BLUE)
	b:disc(0, 4.2, -1.15, 0.3, 1.1, YELLOW, METAL)
	b:disc(0, 4.2, -1.22, 0.3, 0.8, rgb(140, 220, 255))
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		b:wedge(math.cos(a) * 1.6, 1.7, math.sin(a) * 1.6, 0.3, 2.2, 1.4, RED, R(0, -a - math.pi / 2, 0))
	end
	b:cone(0, 1.2, 0, 0.9, 1.4, rgb(255, 170, 50), R(math.pi, 0, 0), NEON)
end

function D.carousel(b)
	b:cyl(0, 0.3, 0, 0.6, 7, PINK)
	b:cyl(0, 0.65, 0, 0.12, 6.4, WHITE)
	b:cyl(0, 2.9, 0, 4.6, 0.9, YELLOW, nil, METAL)
	for i = 0, 5 do
		local a = i * math.pi / 3
		local x, z = math.cos(a) * 2.4, math.sin(a) * 2.4
		b:cyl(x, 2.9, z, 4.4, 0.14, YELLOW, nil, METAL)
		local egg = ({ RED, BLUE, YELLOW, GREEN, PINK, WHITE })[i + 1]
		b:ball(x, 1.9 + (i % 2) * 0.6, z, 1.1, 1.5, 1.1, egg)
	end
	b:cyl(0, 5.2, 0, 0.4, 7, RED)
	b:cone(0, 5.4, 0, 2, 6.6, WHITE)
	b:ball(0, 7.6, 0, 0.8, 0.8, 0.8, YELLOW, nil, NEON)
end

function D.statue(b)
	b:box(0, 0.6, 0, 4.4, 1.2, 4.4, rgb(120, 90, 190), nil, STONE)
	b:box(0, 1.5, 0, 3.4, 0.6, 3.4, rgb(150, 116, 220), nil, STONE)
	b:ball(0, 3.7, 0, 3, 3.6, 3, YELLOW, nil, METAL)
	b:ball(0, 4.5, 0, 2.9, 3.8, 2.9, YELLOW, nil, METAL)
	b:eyes(4.9, -1.25, 0.5, 0.75)
	b:mouth(4, -1.5, 0.9, 0.4)
	b:crown(6.4, 1.7)
end

function Props.decor(id: string): Model
	local b = Build.new(id, 1, nil, true)
	D[id](b)
	return b:finish()
end

-- Podest für eine Kreatur, Farbe nach Seltenheit
function Props.stand(color: Color3): Model
	local b = Build.new("Podest", 1, nil, true)
	b:cyl(0, 0.35, 0, 0.7, 5.6, rgb(255, 250, 240))
	b:cyl(0, 0.75, 0, 0.3, 5.1, color)
	b:cyl(0, 0.95, 0, 0.2, 4.4, rgb(255, 250, 240))
	return b:finish()
end

-- hier sammeln sich die Münzen
function Props.piggy(): Model
	local b = Build.new("Sparschwein", 1.25, nil, true)
	local pink = rgb(255, 150, 176)
	b:cyl(0, 0.15, 0, 0.3, 5.4, YELLOW, nil, METAL)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			b:cyl(x * 0.8, 0.7, z * 0.9, 1, 0.7, rgb(240, 120, 150))
		end
	end
	b:ball(0, 2.1, 0, 3, 2.5, 3.6, pink, nil, { Reflectance = 0.05 })
	b:cyl(0, 2.2, -1.8, 0.4, 1.1, rgb(240, 120, 150), R(math.pi / 2, 0, 0))
	b:ball(-0.22, 2.2, -2, 0.2, 0.34, 0.12, rgb(150, 50, 80))
	b:ball(0.22, 2.2, -2, 0.2, 0.34, 0.12, rgb(150, 50, 80))
	b:eyes(2.7, -1.42, 0.6, 0.6)
	b:cheeks(2.05, -1.55, 0.85, 0.45)
	for _, s in { -1, 1 } do
		b:cone(s * 0.8, 3, -0.8, 0.8, 0.8, rgb(240, 120, 150), R(-0.2, 0, s * -0.35))
	end
	b:box(0, 3.32, 0.1, 0.3, 0.1, 1.1, rgb(110, 40, 64))
	b:cyl(0, 3.95, 0.1, 0.2, 1.3, YELLOW, R(0, 0, math.pi / 2), METAL)
	return b:finish()
end

-- Torbogen am Eingang, der Name kommt vom Client darauf
function Props.gate(color: Color3): Model
	local b = Build.new("Tor", 1, nil, true)
	for _, s in { -1, 1 } do
		b:cyl(s * 8, 7.25, 0, 14.5, 1.5, WHITE)
		for i = 0, 5 do
			b:cyl(s * 8, 1.4 + i * 2.4, 0, 0.9, 1.56, color)
		end
		b:ball(s * 8, 15.7, 0, 1.9, 2.5, 1.9, color)
	end
	-- hoch genug, dass die Kamera am Fließband darunter durchsieht
	b:box(0, 14.5, 0, 15, 3.6, 0.8, color).Name = "Schild"
	b:box(0, 14.5, 0, 15.6, 4.2, 0.5, WHITE)
	return b:finish()
end

return Props
