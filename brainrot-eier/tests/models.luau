-- Schreibt alle Figuren, Eier und Deko als JSON für die Vorschau: lune run tests/models.luau out.json
local env = require("./env")
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local CFrame = env.roblox.CFrame
local which = process.args[2] or "creatures"
local out = {}
if which == "creatures" then
	local order = { "pilzetto", "fiorello", "cavolfrogo", "muccarello", "quaccheron", "toastino", "cornetto", "marmellino", "uovolino", "waffolo", "ananasso", "meloncino", "kiwino", "cocconuto", "ciliegia", "gelatone", "ghiacciolo", "calzino", "frigorello", "valanga", "peperino", "pizzarello", "tostapano", "fornello", "magmalone", "satellino", "ciambella", "astronello", "razzolo", "buconero", "cuscino", "nuvoletta", "orologio", "discobollo", "imperatore" }
	for i, id in order do
		local col, row = (i - 1) % 5, math.floor((i - 1) / 5)
		local cell = { x = col, y = row, parts = env.dump(env.shared("Creatures").make(id, 1, process.args[3]), {}, CFrame.Angles(0, 0.45, 0)) }
		table.insert(out, cell)
	end
elseif which == "eggs" then
	for i, id in { "meadow", "breakfast", "tropical", "ice", "lava", "galaxy", "dream" } do
		local parts = env.dump(env.shared("Eggs").make(id), {}, CFrame.new(0, 0.4, 0))
		env.dump(env.shared("Eggs").nest(), parts)
		table.insert(out, { x = (i - 1) % 5, y = (i - 1) // 5, parts = parts })
	end
	table.insert(out, { x = 2, y = 1, parts = env.dump(env.shared("Props").piggy(), {}, CFrame.Angles(0, 0.4, 0)) })
	table.insert(out, { x = 3, y = 1, parts = env.dump(env.shared("Props").stand(env.roblox.Color3.fromRGB(90, 200, 90)), {}) })
else
	for i, id in { "flowers", "lamp", "bench", "mushrooms", "signpost", "pond", "scarecrow", "swing", "haystack", "tree", "fountain", "windmill", "balloon", "rocket", "carousel", "statue" } do
		table.insert(out, { x = (i - 1) % 5, y = (i - 1) // 5, parts = env.dump(env.shared("Props").decor(id), {}, CFrame.Angles(0, 0.4, 0)) })
	end
end
fs.writeFile(process.args[1], serde.encode("json", out))
