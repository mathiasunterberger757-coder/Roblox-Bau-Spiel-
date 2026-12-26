--!strict
-- Käufe rund um die Arcade: Werbung, Personal, Limousine und mehr
local Shared = game:GetService("ReplicatedStorage").Shared
local Figure = require(Shared.Figure)
local Theme = require(Shared.Theme)
local Kit = require(script.Parent.Kit)
local SmallDecor = require(script.Parent.SmallDecor)

local Decor = {}

local SOFT = { CanCollide = false }
local HAIR = Color3.fromRGB(44, 30, 26)

local function staff(m: Model, cf: CFrame, top: Color3, hairStyle: number, suit: boolean, angles: { number }?)
	Figure.static(m, cf, { skin = Color3.fromRGB(226, 178, 140), top = top, bottom = Theme.black, hair = HAIR, hairStyle = hairStyle, suit = suit }, angles)
end

local BUILD: { [string]: (Model, CFrame) -> () } = {
	billboard = function(m, cf)
		for _, x in { -3.6, 3.6 } do
			Kit.cylinder(m, cf * CFrame.new(x, 4.5, 0), 9, 0.8, Theme.black, Kit.Metal)
			Kit.cylinder(m, cf * CFrame.new(x, 0.4, 0), 0.8, 1.8, Theme.marbleDark, Kit.Marble)
		end
		Kit.rounded(m, cf * CFrame.new(0, 11.5, 0), Vector3.new(14, 8, 1.2), 0.5, Theme.plumLight, Kit.Metal)
		for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
			local back = face == Enum.NormalId.Back
			local screen = Kit.box(m, cf * CFrame.new(0, 11.5, if back then 0.6 else -0.6), Vector3.new(12.8, 6.8, 0.2), Theme.night)
			local gui = Kit.surface(screen, face, 25)
			Kit.gradient(Kit.frame(gui, Color3.new(1, 1, 1), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)), Color3.fromRGB(190, 40, 120), Theme.night, 45)
			Kit.neonText(gui, "MEGA ARCADE", UDim2.fromScale(0.06, 0.1), UDim2.fromScale(0.88, 0.4))
			Kit.label(gui, "HEUTE GEÖFFNET", Theme.white, UDim2.fromScale(0.15, 0.52), UDim2.fromScale(0.7, 0.2))
			Kit.neonText(gui, "🕹️ 👾 🏁 🚀", UDim2.fromScale(0.25, 0.74), UDim2.fromScale(0.5, 0.2))
		end
		for i = 0, 9 do
			for _, y in { 7.6, 15.4 } do
				Kit.ball(m, cf * CFrame.new(-6.3 + i * 1.4, y, 0.65), 0.45, Theme.warm, Kit.with(Kit.Neon, { Name = "Birne" }))
			end
		end
	end,
	cashier = function(m, cf)
		Kit.rounded(m, cf * CFrame.new(0, 1.7, -1.4), Vector3.new(9, 3.4, 1.8), 0.6, Theme.woodDark, Kit.Wood)
		Kit.rounded(m, cf * CFrame.new(0, 3.5, -1.4), Vector3.new(9.6, 0.3, 2.4), 0.8, Theme.marble, Kit.Marble)
		Kit.box(m, cf * CFrame.new(0, 1.8, -2.33), Vector3.new(6.6, 2, 0.1), Theme.gold, Kit.Metal)
		Kit.neonText(Kit.surface(Kit.box(m, cf * CFrame.new(0, 1.8, -2.4), Vector3.new(6.2, 1.6, 0.08), Theme.night), Enum.NormalId.Front, 30), "KASSE")
		for x = -4, 4, 0.8 do -- goldenes Gitter
			Kit.cylinder(m, cf * CFrame.new(x, 5.6, -1.4), 4, 0.14, Theme.gold, Kit.with(Kit.Metal, SOFT))
		end
		Kit.box(m, cf * CFrame.new(0, 7.7, -1.4), Vector3.new(9.2, 0.4, 0.6), Theme.gold, Kit.Metal)
		Kit.box(m, cf * CFrame.new(3, 4.2, -1), Vector3.new(1.4, 1.1, 1), Theme.black, Kit.with(Kit.Metal, SOFT))
		for i = 0, 3 do -- Geldbündel
			Kit.box(m, cf * CFrame.new(-3.2 + i % 2 * 0.9, 3.8 + math.floor(i / 2) * 0.35, -0.9), Vector3.new(0.8, 0.32, 1.1), Color3.fromRGB(96, 168, 104), SOFT)
		end
		staff(m, cf * CFrame.new(0, 0.2, 0.6), Color3.fromRGB(30, 150, 110), 3, true)
		-- Leuchtkreis davor: hier holt der Besitzer sein Geld ab
		Kit.cylinder(m, cf * CFrame.new(0, 0.26, -4.8), 0.2, 7.6, Theme.goldLight, Kit.Neon)
		Kit.cylinder(m, cf * CFrame.new(0, 0.3, -4.8), 0.2, 7, Color3.fromRGB(24, 92, 62), SOFT)
		Kit.cylinder(m, cf * CFrame.new(0, 0.34, -4.8), 0.2, 5, Theme.green, Kit.with(Kit.Neon, { Transparency = 0.2, Name = "Abholkreis" }))
	end,
	snacks = function(m, cf)
		Kit.rounded(m, cf * CFrame.new(0, 1.7, 0), Vector3.new(4.4, 3.4, 10), 0.8, Theme.wood, Kit.Wood)
		Kit.rounded(m, cf * CFrame.new(0, 3.5, 0), Vector3.new(5, 0.3, 10.6), 1, Theme.marble, Kit.Marble)
		for _, z in { -4.6, 4.6 } do
			Kit.cylinder(m, cf * CFrame.new(-1.9, 5.2, z), 10.4, 0.35, Theme.gold, Kit.Metal)
		end
		for i = 0, 7 do
			Kit.box(m, cf * CFrame.new(0.4, 10, -4.9 + i * 1.4) * CFrame.Angles(0, 0, -0.2), Vector3.new(7.4, 0.25, 1.4), if i % 2 == 0 then Theme.red else Theme.white, Kit.Fabric)
			Kit.disc(m, cf * CFrame.new(4, 9.2, -4.9 + i * 1.4) * CFrame.Angles(0, math.pi / 2, 0), 0.2, 1.4, if i % 2 == 0 then Theme.red else Theme.white, Kit.with(Kit.Fabric, SOFT))
		end
		local sign = Kit.box(m, cf * CFrame.new(2.3, 1.9, 0), Vector3.new(0.2, 1.8, 7), Theme.night)
		Kit.neonText(Kit.surface(sign, Enum.NormalId.Right, 30), "SAFT & POPCORN")
		for i, z in { -3.6, -2.4, -1.2 } do -- Säfte mit Strohhalm
			Kit.cylinder(m, cf * CFrame.new(1.2, 4.3, z), 1.2, 0.8, ({ Color3.fromRGB(255, 150, 40), Theme.green, Theme.pink })[i], { Transparency = 0.15, CanCollide = false })
			Kit.cylinder(m, cf * CFrame.new(1.3, 5.2, z) * CFrame.Angles(0.15, 0, 0), 1, 0.1, Theme.white, SOFT)
		end
		for _, z in { 1.6, 3 } do -- Popcorntüten
			Kit.box(m, cf * CFrame.new(1, 4.3, z), Vector3.new(0.9, 1.2, 0.9), Theme.red, SOFT)
			for i = 0, 4 do
				Kit.ball(m, cf * CFrame.new(1 + math.cos(i * 1.3) * 0.28, 5, z + math.sin(i * 1.3) * 0.28), 0.5, Color3.fromRGB(255, 240, 190), SOFT)
			end
		end
		staff(m, cf * CFrame.new(-3.3, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0), Theme.white, 2, false)
	end,
	limo = function(m, cf)
		local paint = Kit.with(Kit.Metal, { Reflectance = 0.2 })
		Kit.rounded(m, cf * CFrame.new(0, 1.75, 0), Vector3.new(20, 1.5, 5.4), 1.2, Theme.black, paint)
		Kit.rounded(m, cf * CFrame.new(-1, 3.2, 0), Vector3.new(13.5, 1.6, 4.8), 1, Color3.fromRGB(60, 70, 96), { Material = Enum.Material.Glass, Transparency = 0.25, Reflectance = 0.2 })
		Kit.rounded(m, cf * CFrame.new(-1, 4.1, 0), Vector3.new(12.8, 0.3, 4.5), 1, Theme.black, paint)
		for _, z in { -2.72, 2.72 } do
			Kit.box(m, cf * CFrame.new(0, 1.6, z), Vector3.new(17, 0.16, 0.08), Theme.gold, Kit.with(Kit.Metal, SOFT))
			for _, x in { -6.6, 6.6 } do
				Kit.disc(m, cf * CFrame.new(x, 1, z * 0.92), 0.9, 2.1, Color3.fromRGB(18, 18, 22))
				Kit.disc(m, cf * CFrame.new(x, 1, z * 1.08), 0.1, 1.3, Theme.silver, Kit.with(Kit.Metal, SOFT))
			end
		end
		Kit.box(m, cf * CFrame.new(10.05, 1.7, 0), Vector3.new(0.15, 0.9, 2.2), Theme.silver, Kit.with(Kit.Metal, SOFT))
		for _, z in { -1.8, 1.8 } do
			Kit.disc(m, cf * CFrame.new(9.95, 1.85, z) * CFrame.Angles(0, math.pi / 2, 0), 0.2, 0.9, Theme.warm, Kit.Neon)
			Kit.box(m, cf * CFrame.new(-10, 1.9, z), Vector3.new(0.15, 0.5, 1.1), Theme.red, Kit.Neon)
		end
		staff(m, cf * CFrame.new(3, 0, -4), Theme.black, 4, true)
	end,
	fountain = function(m, cf)
		Kit.cylinder(m, cf * CFrame.new(0, 0.7, 0), 1.4, 14, Theme.marble, Kit.Marble)
		Kit.cylinder(m, cf * CFrame.new(0, 1.42, 0), 0.2, 14.4, Theme.gold, Kit.Metal)
		local water = Kit.with(SOFT, { Material = Enum.Material.Glass, Transparency = 0.25, Reflectance = 0.15 })
		Kit.cylinder(m, cf * CFrame.new(0, 1.5, 0), 0.16, 12.8, Theme.cyan, water)
		Kit.cylinder(m, cf * CFrame.new(0, 2.8, 0), 3, 1.8, Theme.marble, Kit.Marble)
		Kit.cylinder(m, cf * CFrame.new(0, 4.4, 0), 0.6, 6.6, Theme.marble, Kit.Marble)
		Kit.cylinder(m, cf * CFrame.new(0, 4.75, 0), 0.12, 6, Theme.cyan, water)
		Kit.cylinder(m, cf * CFrame.new(0, 5.8, 0), 2, 1, Theme.marble, Kit.Marble)
		Kit.cylinder(m, cf * CFrame.new(0, 6.9, 0), 0.4, 3, Theme.gold, Kit.Metal)
		local jet = Kit.ball(m, cf * CFrame.new(0, 7.3, 0), 0.8, Theme.cyan, Kit.Neon)
		Kit.light(jet, Theme.cyan, 22, 0.6)
		local spray = Instance.new("ParticleEmitter")
		spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		spray.Color = ColorSequence.new(Theme.cyan, Theme.white)
		spray.LightEmission = 0.7
		spray.Size = NumberSequence.new(0.5)
		spray.Rate = 60
		spray.Lifetime = NumberRange.new(1, 1.4)
		spray.Speed = NumberRange.new(13, 16)
		spray.SpreadAngle = Vector2.new(22, 22)
		spray.Acceleration = Vector3.new(0, -30, 0)
		spray.EmissionDirection = Enum.NormalId.Top
		spray.Parent = jet
		for i = 0, 5 do
			Kit.ball(m, cf * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 1.7, 5.6), 0.7, Theme.pink, Kit.Neon)
		end
	end,
	garage = function(m, cf) -- offen zur Straße (+z)
		local wall = { Material = Enum.Material.Brick }
		local paint = Color3.fromRGB(96, 60, 112)
		for x = -3, 3 do -- Schachbrettboden
			for z = -4, 4 do
				Kit.box(m, cf * CFrame.new(x * 2.4, -0.02, z * 2.4), Vector3.new(2.4, 0.12, 2.4), if (x + z) % 2 == 0 then Theme.marble else Theme.marbleDark, Kit.Marble)
			end
		end
		for _, x in { -8.8, 8.8 } do
			Kit.box(m, cf * CFrame.new(x, 5.5, 0), Vector3.new(0.8, 11, 22), paint, wall)
			Kit.box(m, cf * CFrame.new(x * 0.98, 5.5, 11.1), Vector3.new(1.4, 11, 0.8), Theme.marble, Kit.Marble)
			Kit.box(m, cf * CFrame.new(x * 0.93, 9.6, 0), Vector3.new(0.12, 0.25, 19), Theme.cyan, Kit.Neon)
		end
		Kit.box(m, cf * CFrame.new(0, 5.5, -10.8), Vector3.new(18.4, 11, 0.6), paint, wall)
		Kit.box(m, cf * CFrame.new(0, 11.3, 0), Vector3.new(19.4, 0.8, 23.4), Theme.plum, { Material = Enum.Material.Slate })
		Kit.box(m, cf * CFrame.new(0, 11.8, 0), Vector3.new(19.8, 0.3, 23.8), Theme.gold, Kit.Metal)
		for i = 0, 3 do -- aufgerolltes Tor
			Kit.box(m, cf * CFrame.new(0, 10.4 - i * 0.42, 10.6), Vector3.new(16.2, 0.36, 0.3), if i % 2 == 0 then Theme.silver else Theme.stone, Kit.with(Kit.Metal, SOFT))
		end
		local sign = Kit.box(m, cf * CFrame.new(0, 13.3, 11), Vector3.new(11, 2.6, 0.5), Theme.night)
		Kit.neonText(Kit.surface(sign, Enum.NormalId.Back, 30), "GARAGE")
		for _, y in { 11.95, 14.7 } do
			Kit.box(m, cf * CFrame.new(0, y, 11), Vector3.new(11.6, 0.22, 0.8), Theme.goldLight, Kit.Neon)
		end
		local lamp = Kit.box(m, cf * CFrame.new(0, 10.8, 0), Vector3.new(10, 0.2, 1), Theme.warm, Kit.Neon)
		Kit.light(lamp, Theme.lamp, 24, 1)
		-- Werkbank, Werkzeugwand, Reifenstapel
		Kit.box(m, cf * CFrame.new(-3.4, 1.6, -9.4), Vector3.new(8, 3.2, 1.8), Theme.red, Kit.Metal)
		Kit.box(m, cf * CFrame.new(-3.4, 3.3, -9.4), Vector3.new(8.4, 0.25, 2), Theme.wood, Kit.Wood)
		for i = 0, 3 do
			Kit.box(m, cf * CFrame.new(-6.4 + i * 2, 2, -8.45), Vector3.new(1.6, 0.16, 0.1), Theme.silver, Kit.Metal)
		end
		Kit.box(m, cf * CFrame.new(-3.4, 6.4, -10.4), Vector3.new(8, 3.6, 0.2), Theme.marbleDark)
		for i = 0, 5 do
			Kit.box(m, cf * CFrame.new(-6.4 + i * 1.2, 6.5, -10.2), Vector3.new(0.24, 1.6 + i % 3 * 0.4, 0.14), Theme.silver, Kit.Metal)
			Kit.box(m, cf * CFrame.new(-6.4 + i * 1.2, 7.4 + i % 3 * 0.2, -10.2), Vector3.new(0.7, 0.4, 0.16), if i % 2 == 0 then Theme.red else Theme.gold, Kit.Metal)
		end
		for i = 0, 3 do
			Kit.cylinder(m, cf * CFrame.new(6, 0.5 + i * 0.9, -9), 0.85, 2.6, Theme.black)
			Kit.cylinder(m, cf * CFrame.new(6, 0.5 + i * 0.9, -9), 0.88, 1.3, Theme.silver, Kit.Metal)
		end
	end,
	vip = function(m, cf)
		for _, x in { -6.6, 6.6 } do
			for _, z in { 5, 9, 13 } do
				Kit.cylinder(m, cf * CFrame.new(x, 0.15, z), 0.3, 1.5, Theme.gold, Kit.Metal)
				Kit.cylinder(m, cf * CFrame.new(x, 1.7, z), 3.2, 0.32, Theme.gold, Kit.Metal)
				Kit.ball(m, cf * CFrame.new(x, 3.5, z), 0.7, Theme.gold, Kit.Metal)
			end
			for _, z in { 7, 11 } do -- durchhängende Samtkordel
				for i = -2, 2 do
					Kit.disc(m, cf * CFrame.new(x, 2.45 + i * i * 0.15, z + i * 0.8) * CFrame.Angles(-i * 0.32, 0, 0), 0.95, 0.36, Theme.red, Kit.with(Kit.Fabric, SOFT))
				end
			end
			staff(m, cf * CFrame.new(x * 1.4, 0, 10) * CFrame.Angles(0, math.pi, 0), Theme.black, 1, true, { 0, 0, 0.15, 0.15 })
		end
		local arch = Kit.box(m, cf * CFrame.new(0, 13.3, 8.3), Vector3.new(8, 1.7, 0.4), Theme.night)
		Kit.neonText(Kit.surface(arch, Enum.NormalId.Back, 30), "★ VIP ★")
		Kit.box(m, cf * CFrame.new(0, 14.3, 8.3), Vector3.new(9.6, 0.25, 0.7), Theme.goldLight, Kit.Neon)
		Kit.box(m, cf * CFrame.new(0, 12.35, 8.3), Vector3.new(9.6, 0.25, 0.7), Theme.goldLight, Kit.Neon)
	end,
}

-- nil bei Käufen, die nur das Gebäude verändern (Neon, Gold)
function Decor.build(id: string, cf: CFrame): Model?
	local build = BUILD[id] or SmallDecor[id]
	if not build then
		return nil
	end
	local m = Kit.model(id)
	build(m, cf)
	return m
end

return Decor
