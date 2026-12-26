--!strict
-- Die sieben Eier, das Nest und die Schalenstücke beim Aufknacken.
local Build = require(script.Parent.Build)
type B = Build.Build

local rgb = Color3.fromRGB
local R = CFrame.Angles
local NEON = Build.Neon
local WHITE = rgb(255, 255, 255)

local Eggs = {}

Eggs.Height = 4.4 -- bei Größe 1

local RADIUS, LOW, MID, HIGH = 1.6, 1.7, 2.05, 2.4

local function radius(y: number): number
	local function at(center: number, half: number, r: number): number
		return r * math.sqrt(math.max(0, 1 - ((y - center) / half) ^ 2))
	end
	return math.max(at(LOW, 1.7, RADIUS), at(MID, 1.9, 1.588), at(HIGH, 2, 1.55))
end

-- Punkt auf der Schale, -Z zeigt nach außen: Winkel rundherum, Höhe von 0 bis 1
local function surface(angle: number, h: number): CFrame
	local y = h * Eggs.Height
	local r = radius(y)
	local slope = (radius(y - 0.05) - radius(y + 0.05)) / 0.1
	local at = Vector3.new(math.cos(angle) * r, y, math.sin(angle) * r)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(angle), slope, math.sin(angle)))
end

local function shell(b: B, color: Color3, extra: Build.Extra?)
	b:ball(0, LOW, 0, RADIUS * 2, 3.4, RADIUS * 2, color, nil, extra)
	b:ball(0, MID, 0, 3.176, 3.8, 3.176, color, nil, extra)
	b:ball(0, HIGH, 0, 3.1, 4, 3.1, color, nil, extra)
end

local function spot(b: B, angle: number, h: number, w: number, tall: number, color: Color3, extra: Build.Extra?)
	local cf = surface(angle, h)
	b:ball(cf.X, cf.Y, cf.Z, w, tall, 0.34, color, cf.Rotation, extra)
end

local function ring(b: B, h: number, height: number, color: Color3, extra: Build.Extra?)
	local r = radius(h * Eggs.Height)
	b:cyl(0, h * Eggs.Height, 0, height, r * 2 + 0.1, color, nil, extra)
end

local M: { [string]: (b: B) -> () } = {}

function M.meadow(b)
	shell(b, rgb(255, 244, 214))
	for i = 0, 6 do
		local a = i * 0.9
		spot(b, a, 0.25 + (i * 0.37 % 0.5), 0.85, 0.85, if i % 2 == 0 then rgb(126, 212, 104) else rgb(255, 150, 176))
	end
	for i = 0, 3 do
		local a = i * math.pi / 2 + 0.4
		b:ball(math.cos(a) * 1.35, 0.35, math.sin(a) * 1.35, 0.4, 1.1, 0.2, rgb(88, 184, 80), R(0, -a, 0.4))
	end
end

function M.breakfast(b)
	shell(b, rgb(240, 180, 100))
	b:ball(0, 3.35, 0, 2.6, 2.15, 2.6, rgb(120, 66, 34), nil, { Reflectance = 0.06 })
	for i = 0, 6 do
		spot(b, i * math.pi * 2 / 7, 0.62 - (i % 3) * 0.05, 0.75, 1.3, rgb(120, 66, 34), { Reflectance = 0.06 })
	end
	local mix = { rgb(255, 90, 120), rgb(255, 226, 90), rgb(110, 214, 255), WHITE }
	for i = 0, 11 do
		local cf = surface(i * 1.9, 0.72 + (i * 0.31 % 0.2))
		b:box(cf.X, cf.Y, cf.Z, 0.14, 0.42, 0.4, mix[i % 4 + 1], cf.Rotation * R(0, 0, i))
	end
end

function M.tropical(b)
	shell(b, rgb(255, 196, 56))
	ring(b, 0.3, 0.42, rgb(250, 92, 92))
	ring(b, 0.55, 0.42, rgb(62, 190, 130))
	for i = 0, 5 do
		spot(b, i * math.pi / 3, 0.43, 0.42, 0.42, WHITE)
	end
	for i = 0, 5 do
		local a = i * math.pi / 3
		b:ball(math.cos(a) * 0.75, 4.3, math.sin(a) * 0.75, 0.6, 0.18, 1.7, rgb(58, 170, 84), R(0, -a + math.pi / 2, 0) * R(-0.35, 0, 0))
	end
end

function M.ice(b)
	shell(b, rgb(170, 230, 255), { Reflectance = 0.12 })
	for i = 0, 7 do
		spot(b, i * math.pi / 4, 0.76, 1.05, 1.1 + (i % 2) * 0.8, WHITE)
	end
	b:ball(0, 3.7, 0, 2.1, 1.6, 2.1, WHITE)
	for i = 0, 4 do
		local a = i * math.pi * 2 / 5
		b:cone(math.cos(a) * 1.35, 0.1, math.sin(a) * 1.35, 1.3 + (i % 2) * 0.5, 0.5, rgb(110, 196, 250), R(math.sin(a) * 0.35, 0, -math.cos(a) * 0.35), { Material = Enum.Material.Glass, Transparency = 0.15 })
	end
end

function M.lava(b)
	shell(b, rgb(66, 52, 62), { Material = Enum.Material.Slate })
	for i = 0, 9 do
		local a = i * math.pi / 5
		local cf = surface(a, 0.3 + (i % 3) * 0.17)
		b:box(cf.X, cf.Y, cf.Z, 0.17, 1.25, 0.16, if i % 2 == 0 then rgb(255, 120, 30) else rgb(255, 190, 50), cf.Rotation * R(0, 0, if i % 2 == 0 then 0.6 else -0.6), NEON)
	end
	b:ball(0, 4.25, 0, 0.9, 0.5, 0.9, rgb(255, 150, 40), nil, NEON)
end

function M.galaxy(b)
	shell(b, rgb(62, 36, 132), { Reflectance = 0.08 })
	for i = 0, 4 do
		spot(b, i * 1.26, 0.35 + (i % 3) * 0.14, 1.3, 0.8, if i % 2 == 0 then rgb(120, 66, 220) else rgb(220, 80, 200))
	end
	for i = 0, 13 do
		spot(b, i * 2.4, 0.15 + (i * 0.618 % 1) * 0.72, 0.2, 0.2, rgb(255, 246, 190), NEON)
	end
	b:cyl(0, 2.1, 0, 0.12, 4.9, rgb(255, 170, 230), R(0.25, 0, 0.2), { Material = Enum.Material.Neon, Transparency = 0.35 })
end

function M.dream(b)
	shell(b, rgb(255, 236, 250), { Reflectance = 0.1 })
	local colors = { rgb(255, 110, 130), rgb(255, 180, 80), rgb(255, 236, 110), rgb(120, 226, 140), rgb(110, 196, 255), rgb(190, 130, 255) }
	for i, color in colors do
		ring(b, 0.2 + i * 0.075, 0.33, color)
	end
	for i = 0, 5 do
		spot(b, i * math.pi / 3, 0.8, 0.36, 0.36, rgb(255, 224, 110), NEON)
	end
	b:crown(4.45, 1.2)
end

function Eggs.make(id: string, scale: number?): Model
	local b = Build.new(id, scale)
	M[id](b)
	return b:finish()
end

-- Farben für Schalenstücke
Eggs.Colors = {
	meadow = rgb(255, 244, 214), breakfast = rgb(240, 180, 100), tropical = rgb(255, 196, 56), ice = rgb(170, 230, 255),
	lava = rgb(66, 52, 62), galaxy = rgb(62, 36, 132), dream = rgb(255, 236, 250),
}

function Eggs.nest(scale: number?): Model
	local b = Build.new("Nest", scale, nil, true)
	local straw = { rgb(232, 190, 98), rgb(210, 160, 70), rgb(246, 212, 128) }
	b:cyl(0, 0.2, 0, 0.4, 5, rgb(196, 146, 66), nil, { Material = Enum.Material.Grass })
	for layer = 0, 2 do
		for i = 0, 11 do
			local a = i * math.pi / 6 + layer * 0.3
			local r = 2.55 + layer * 0.13
			b:box(math.cos(a) * r, 0.35 + layer * 0.33, math.sin(a) * r, 0.42, 0.42, 1.75, straw[(i + layer) % 3 + 1], R(0, -a + (i % 3 - 1) * 0.2, 0) * R((i % 2) * 0.24 - 0.12, 0, 0), { Material = Enum.Material.Grass })
		end
	end
	return b:finish()
end

return Eggs
