-- Szenen für Symbol und Vorschaubild: lune run tests/poster.luau <ordner>
local env = require("./env")
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local CFrame, Color3 = env.roblox.CFrame, env.roblox.Color3
local Build, Creatures, Eggs, Props = env.shared("Build"), env.shared("Creatures"), env.shared("Eggs"), env.shared("Props")
local rgb, R = Color3.fromRGB, CFrame.Angles

-- eigene Figur im Klötzchenstil, sitzt mit angewinkelten Beinen
local function kid(shirt, pants, hair)
	local b = Build.new("Kind")
	local skin = rgb(255, 214, 170)
	b:box(0, 1, 0, 2, 2, 1, shirt)
	for _, s in { -1, 1 } do
		local leg = R(0, s * -0.3, 0) * R(-0.35, 0, 0)
		b:box(s * 0.75, -0.25, -0.75, 0.9, 0.9, 1.9, pants, leg)
		b:box(s * 1.05, -0.55, -1.75, 0.95, 1.1, 0.5, rgb(255, 255, 255), leg)
	end
	for _, s in { -1, 1 } do
		b:box(s * 1.75, 2.35, -0.1, 0.9, 1.9, 0.9, skin, R(0, 0, s * -0.7))
		b:box(s * 1.35, 1.75, 0, 0.95, 0.9, 0.95, shirt, R(0, 0, s * -0.7))
	end
	b:cyl(0, 2.65, 0, 1.25, 1.3, skin)
	b:ball(0, 3.15, 0.08, 1.6, 0.95, 1.6, hair)
	b:ball(-0.35, 3.3, -0.4, 0.8, 0.5, 0.8, hair)
	b:ball(0.4, 3.25, -0.35, 0.8, 0.5, 0.8, hair)
	for _, s in { -1, 1 } do
		b:ball(s * 0.25, 2.75, -0.62, 0.17, 0.32, 0.12, rgb(30, 26, 36))
	end
	b:mouth(2.4, -0.62, 0.55, 0.3)
	return b:finish()
end
local function put(out, model, cf) env.dump(model, out, cf) end
local function save(name, out) fs.writeFile(process.args[1] .. "/" .. name .. ".json", serde.encode("json", out)) end

local icon = {}
put(icon, Eggs.nest(), CFrame.new())
put(icon, Eggs.make("tropical", 1.02), CFrame.new(0, 0.3, 0))
put(icon, kid(rgb(70, 160, 255), rgb(60, 64, 120), rgb(110, 62, 34)), CFrame.new(0, 5.1, 0) * R(0, -0.15, 0))
put(icon, Creatures.make("meloncino", 0.95), CFrame.new(-4.2, 0.2, -1.4) * R(0, -0.35, 0))
put(icon, Creatures.make("toastino", 1), CFrame.new(4, 0.2, -1) * R(0, 0.35, 0))
save("icon", icon)

local wide = {}
local eggs = { "galaxy", "tropical", "dream" }
local shirts = { rgb(255, 96, 140), rgb(70, 160, 255), rgb(110, 210, 90) }
local hairs = { rgb(255, 200, 70), rgb(110, 62, 34), rgb(60, 44, 50) }
for i, id in eggs do
	local at = CFrame.new((i - 2) * 7.6, 0, if i == 2 then -1.5 else 1.5) * R(0, (i - 2) * 0.2, 0)
	put(wide, Eggs.nest(), at)
	put(wide, Eggs.make(id), at * CFrame.new(0, 0.3, 0))
	put(wide, kid(shirts[i], rgb(60, 64, 120), hairs[i]), at * CFrame.new(0, if id == "dream" then 5.5 else 5, 0))
end
for i, entry in { { "imperatore", -17.5, 1 }, { "pilzetto", -12.6, -3.5 }, { "meloncino", -4.4, -5 }, { "toastino", 4.2, -5 }, { "ciambella", 12.6, -3.5 }, { "waffolo", 17.8, 0.5 }, { "frigorello", -14.5, 7 }, { "magmalone", 14.8, 7 } } do
	put(wide, Creatures.make(entry[1], if i == 1 then 1.35 else 1.1), CFrame.new(entry[2], 0, entry[3]) * R(0, entry[2] * 0.02, 0))
end
local ground = Build.new("Boden")
ground:box(0, -1, 40, 300, 2, 240, rgb(126, 206, 104))
for i = 0, 8 do ground:ball(-72 + i * 18, -3, 62 + i % 2 * 8, 34, 26 + i % 3 * 8, 30, if i % 2 == 0 then rgb(108, 190, 96) else rgb(140, 216, 116)) end
for i = -9, 9 do
	ground:box(i * 4.5, 1.6, 16, 0.8, 3.4, 0.8, rgb(255, 255, 255))
	ground:ball(i * 4.5, 3.6, 16, 1, 1, 1, rgb(255, 104, 128))
end
ground:box(0, 1.2, 16, 84, 0.5, 0.35, rgb(255, 255, 255))
ground:box(0, 2.4, 16, 84, 0.5, 0.35, rgb(255, 255, 255))
put(wide, ground:finish(), CFrame.new())
put(wide, Props.decor("tree"), CFrame.new(-26, 0, 13))
put(wide, Props.decor("windmill"), CFrame.new(25, 0, 14) * R(0, 0.3, 0))
put(wide, Props.decor("balloon"), CFrame.new(-19, 9, 26))
save("wide", wide)
process.exit(0)
