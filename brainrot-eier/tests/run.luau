-- Regeln: Chancen, Verschmelzen, Umzug, Geschenke, Spielstände reparieren.
local env = require("./env")
local process = require("@lune/process")
env.preload()
local Config, Economy, Format, Text = env.shared("Config"), env.shared("Economy"), env.shared("Format"), env.shared("Text")
local Farm, World, DataService = env.server("Farm"), env.server("World"), env.server("DataService")
local function close(a, b) return math.abs(a - b) < 1e-9 end

-- die angezeigten Chancen stimmen mit dem überein, was gezogen wird
for _, luck in { 0, 0.5, 1, 1.5 } do
	local odds, sum, hits = Economy.odds(luck), 0, { 0, 0, 0, 0, 0 }
	for _, chance in odds do sum += chance end
	assert(close(sum, 1), "Chancen ergeben nicht 100 %")
	for i = 0, 99999 do hits[Economy.pickSlot(luck, i / 100000)] += 1 end
	for slot, n in hits do assert(math.abs(n / 100000 - odds[slot]) < 2e-5, "Ziehung passt nicht zur Anzeige") end
end
for _, event in { "", "gold", "rainbow", "heat" } do
	local hits = {}
	for i = 0, 99999 do local m = Economy.pickMutation(event, i / 100000) if m then hits[m] = (hits[m] or 0) + 1 end end
	for id in Config.Mutations do assert(math.abs(hits[id] / 100000 - Economy.mutationChance(id, event)) < 2e-5, id) end
end

-- jede Kreatur hat Modell und Namen, alles in jeder Farbe
assert(#Config.CreatureOrder == 35)
for _, id in Config.CreatureOrder do
	assert(Config.Creatures[id].name, id)
	for _, look in { "gold", "diamond", "rainbow", "shadow" } do env.shared("Creatures").make(id, 1, look) end
end

local toasts = {}
local function new(data)
	local _, plot = World.plot(1)
	return Farm.new({ DisplayName = "T", UserId = 1 }, plot.folder, plot.cf, data or Farm.newData(), {
		toast = function(kind) table.insert(toasts, kind) end, hatched = function() end, announce = function() end, dirty = function() end,
		friends = function() return 0 end, random = function() return 0.3 end,
	})
end

-- Verschmelzen: drei gleiche werden eine, die aufgestellte bleibt stehen, geschützte zählen nicht
local farm = new()
for _ = 1, 6 do farm:addItem("pilzetto", nil, 0) end
farm:lock(1)
farm:fuse(1)
assert(#farm.data.items == 6, "geschützte verschmolzen")
farm:lock(1)
farm:fuse(6)
assert(#farm.data.items == 4 and farm.data.items[1].s == 1 and farm.data.items[1].p == 1, "Verschmelzen")
-- eine bessere ersetzt die schwächste auf dem Podest, wenn alles voll ist
farm = new()
for _ = 1, 5 do farm:addItem("pilzetto", nil, 0) end
local king = farm:addItem("quaccheron", nil, 0)
assert(king.p, "bessere Kreatur nicht aufgestellt")
farm:sellRest()
assert(#farm.data.items == 5, "Rest verkaufen")
for _ = 1, 150 do farm:addItem("pilzetto", nil, 0) end
assert(#farm.data.items == Config.MaxItems, "Tasche läuft über")

-- Umzug behält Kreaturen und Deko
farm.data.coins, farm.data.decor, farm.data.stands = 15e6, 4, 12
farm:rebirth(0)
assert(farm.data.rebirths == 1 and farm.data.decor == 4 and farm.data.stands == 5 and farm.data.coins == Config.StartCoins and #farm.data.items == Config.MaxItems, "Umzug")
local standing = 0
for _, item in farm.data.items do if item.p then standing += 1 end end
assert(standing == 5 and farm.data.items[1].p, "Podeste nach dem Umzug")
farm:rebirth(0)
assert(farm.data.rebirths == 1, "Umzug ohne Geld")

-- Tagesbonus: einmal am Tag, Reihe reißt nach einem verpassten Tag
farm = new()
farm:daily(100, 0) farm:daily(100, 0)
assert(farm.data.streak == 1)
farm:daily(101, 0)
assert(farm.data.streak == 2)
farm:daily(105, 0)
assert(farm.data.streak == 1, "verpasster Tag")
-- Geschenke erst nach der Zeit und nur einmal
local coins = farm.data.coins
farm:gift(1, 0)
assert(farm.data.coins == coins)
farm.played = 121
farm:gift(1, 0) farm:gift(1, 0)
assert(farm.data.coins == coins + farm:minutes(2), "Geschenk doppelt")

-- offline: Eier brüten weiter, höchstens acht Stunden Münzen
local data = Farm.newData()
data.items = { { u = 1, c = "pilzetto", s = 0, p = 1 } }
data.lastSeen = 1000
farm = new(data)
assert(farm:offline(1000 + 48 * 3600, 0) == 8 * 3600 * 0.5)
assert(farm.data.nests["1"].left == 0)

-- kaputte Spielstände
for _, raw in { false, 5, {}, { coins = 0 / 0, items = 3, nests = { ["1"] = { e = 99 } }, up = { luck = 999 }, stands = 1e9, quest = -4 }, { items = { { c = "gibtsnicht" }, { c = "pilzetto", p = 1, s = 99 }, { c = "pilzetto", p = 1, m = "nix" } }, basket = { 1, "x", 50 } } } do
	local clean = DataService.clean(raw)
	new(clean)
	assert(clean.coins == clean.coins and clean.stands <= 20 and (clean.up.luck or 0) <= 20 and clean.quest >= 1)
end
local clean = DataService.clean({ items = { { c = "pilzetto", p = 1, s = 99 }, { c = "pilzetto", p = 1 } } })
assert(clean.items[1].s == 3 and clean.items[2].p == nil, "doppeltes Podest")
assert(DataService.clean({ coins = 0, nests = {} }).coins >= Config.Eggs[1].price, "festgefahren")

-- Zahlen runden nie auf
Text.german = true
assert(Format.number(999) == "999" and Format.number(1999) == "1,99K" and Format.number(999999) == "999K" and Format.number(1e6) == "1M")
print("Regeln bestanden")
process.exit(0)
