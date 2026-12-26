--!strict
-- Alle Zahlen, Namen und Positionen des Spiels.
local rgb = Color3.fromRGB
local Config = {}

export type Pair = { de: string, en: string }
export type Egg = { id: string, name: Pair, price: number, time: number, income: number, weight: number, color: Color3, creatures: { string } }
export type Creature = { id: string, name: string, egg: number, slot: number, rarity: number, income: number, chance: number }

Config.PlotsPerSide = 4
Config.MaxPlayers = 8
Config.PlotSpacing = 76
Config.PlotOffset = 58 -- Abstand der Hofmitte zum Fließband
Config.PlotSize = Vector3.new(66, 1, 76)

Config.Rarities = {
	{ name = { de = "Gewöhnlich", en = "Common" }, color = rgb(190, 200, 214) },
	{ name = { de = "Ungewöhnlich", en = "Uncommon" }, color = rgb(108, 214, 106) },
	{ name = { de = "Selten", en = "Rare" }, color = rgb(76, 170, 255) },
	{ name = { de = "Episch", en = "Epic" }, color = rgb(184, 104, 255) },
	{ name = { de = "Legendär", en = "Legendary" }, color = rgb(255, 182, 48) },
	{ name = { de = "Mythisch", en = "Mythic" }, color = rgb(255, 78, 108) },
	{ name = { de = "Göttlich", en = "Divine" }, color = rgb(255, 120, 232) },
}

-- Innerhalb eines Eis: Chance und Verdienst der fünf Kreaturen
Config.SlotChance = { 0.50, 0.28, 0.15, 0.06, 0.01 }
Config.SlotIncome = { 1, 1.8, 3.6, 8, 25 }

-- weight = Häufigkeit auf dem Fließband
Config.Eggs = {
	{ id = "meadow", name = { de = "Wiesen-Ei", en = "Meadow Egg" }, price = 15, time = 10, income = 1, weight = 30, color = rgb(126, 212, 104), creatures = { "pilzetto", "fiorello", "cavolfrogo", "muccarello", "quaccheron" } },
	{ id = "breakfast", name = { de = "Frühstücks-Ei", en = "Breakfast Egg" }, price = 200, time = 25, income = 5, weight = 24, color = rgb(240, 180, 100), creatures = { "toastino", "cornetto", "marmellino", "uovolino", "waffolo" } },
	{ id = "tropical", name = { de = "Tropen-Ei", en = "Tropical Egg" }, price = 3500, time = 50, income = 24, weight = 17, color = rgb(255, 196, 56), creatures = { "ananasso", "meloncino", "kiwino", "cocconuto", "ciliegia" } },
	{ id = "ice", name = { de = "Eis-Ei", en = "Frost Egg" }, price = 60000, time = 100, income = 120, weight = 12, color = rgb(120, 206, 255), creatures = { "gelatone", "ghiacciolo", "calzino", "frigorello", "valanga" } },
	{ id = "lava", name = { de = "Vulkan-Ei", en = "Volcano Egg" }, price = 1e6, time = 200, income = 620, weight = 9, color = rgb(255, 110, 50), creatures = { "peperino", "pizzarello", "tostapano", "fornello", "magmalone" } },
	{ id = "galaxy", name = { de = "Galaxie-Ei", en = "Galaxy Egg" }, price = 18e6, time = 360, income = 3400, weight = 5, color = rgb(150, 90, 255), creatures = { "satellino", "ciambella", "astronello", "razzolo", "buconero" } },
	{ id = "dream", name = { de = "Traum-Ei", en = "Dream Egg" }, price = 350e6, time = 600, income = 20000, weight = 3, color = rgb(255, 130, 220), creatures = { "cuscino", "nuvoletta", "orologio", "discobollo", "imperatore" } },
} :: { Egg }

local NAMES = {
	pilzetto = "Pilzetto Wuffo", fiorello = "Fiorello Lumacone", cavolfrogo = "Cavolfrogo Quaqua", muccarello = "Muccarello Rollalà", quaccheron = "Re Quaccheron",
	toastino = "Toastino Flamingo", cornetto = "Cornetto Gattone", marmellino = "Marmellino Ottopuso", uovolino = "Uovolino Cowboyo", waffolo = "Waffolo Krokolone",
	ananasso = "Ananasso Pinguinno", meloncino = "Meloncino Squaletto", kiwino = "Kiwino Elefantuzzo", cocconuto = "Cocconuto Granchietto", ciliegia = "Ciliegia Gemellini",
	gelatone = "Gelatone Orsacchio", ghiacciolo = "Ghiacciolo Focamoca", calzino = "Calzino Yetissimo", frigorello = "Frigorello Alcione", valanga = "Valanga Narvalina",
	peperino = "Peperino Dragolino", pizzarello = "Pizzarello Raggioso", tostapano = "Tostapano Toroso", fornello = "Fornello Leonissimo", magmalone = "Magmalone Titanotto",
	satellino = "Satellino Gufetto", ciambella = "Ciambella Alienotta", astronello = "Astronello Criceto", razzolo = "Razzolo Giraffone", buconero = "Buconero Balenone",
	cuscino = "Cuscino Pecorella", nuvoletta = "Nuvoletta Unicornola", orologio = "Orologio Tartarughe", discobollo = "Discobollo Volpino", imperatore = "Imperatore Uovissimo",
}

-- Seltenheit je Ei und Platz: gute Eier fangen höher an
local RARITY = {
	{ 1, 1, 2, 3, 5 }, { 1, 2, 2, 3, 5 }, { 1, 2, 3, 4, 5 }, { 2, 2, 3, 4, 5 }, { 2, 3, 4, 5, 6 }, { 3, 3, 4, 5, 6 }, { 3, 4, 5, 6, 7 },
}

Config.Creatures = {} :: { [string]: Creature }
Config.CreatureOrder = {} :: { string }
for e, egg in Config.Eggs do
	for slot, id in egg.creatures do
		Config.Creatures[id] = {
			id = id, name = NAMES[id], egg = e, slot = slot, rarity = RARITY[e][slot],
			income = egg.income * Config.SlotIncome[slot], chance = Config.SlotChance[slot],
		}
		table.insert(Config.CreatureOrder, id)
	end
end

Config.Mutations = {
	gold = { name = { de = "Gold", en = "Gold" }, chance = 0.05, factor = 2, color = rgb(255, 206, 64), order = 1 },
	diamond = { name = { de = "Diamant", en = "Diamond" }, chance = 0.015, factor = 4, color = rgb(120, 226, 255), order = 2 },
	rainbow = { name = { de = "Regenbogen", en = "Rainbow" }, chance = 0.004, factor = 10, color = rgb(255, 130, 230), order = 3 },
}
Config.MutationOrder = { "rainbow", "diamond", "gold" }

-- drei Gleiche werden zu einer mit mehr Sternen
Config.FuseCount = 3
Config.MaxStars = 3
Config.StarFactor = 3.3

Config.StartEggTime = 40 -- das erste Ei braucht länger, damit man das Draufsitzen kennenlernt
Config.StartCoins = 20
Config.StartStands = 5
Config.StandPrices = { 25, 70, 180, 500, 1500, 5000, 17000, 60000, 200000, 700000, 2.5e6, 9e6, 35e6, 140e6, 600e6 }
Config.StartNests = 1
Config.NestPrices = { 40, 1200, 40000, 1.2e6, 40e6 }
Config.BasketStart = 1
Config.MaxItems = 100

export type Upgrade = { id: string, icon: string, name: Pair, text: Pair, max: number, price: number, growth: number }
Config.Upgrades = {
	{ id = "warmth", icon = "🔥", name = { de = "Kuschelwärme", en = "Cozy Heat" }, text = { de = "Eier brüten 15 % schneller", en = "Eggs hatch 15% faster" }, max = 20, price = 30, growth = 2.2 },
	{ id = "luck", icon = "🍀", name = { de = "Glücksklee", en = "Lucky Clover" }, text = { de = "Seltene Kreaturen schlüpfen öfter", en = "Rare creatures hatch more often" }, max = 20, price = 60, growth = 2.4 },
	{ id = "income", icon = "💰", name = { de = "Futterregal", en = "Snack Shelf" }, text = { de = "10 % mehr Münzen", en = "10% more coins" }, max = 20, price = 80, growth = 2.4 },
	{ id = "speed", icon = "👟", name = { de = "Flinke Schuhe", en = "Swift Shoes" }, text = { de = "Du läufst schneller", en = "You run faster" }, max = 10, price = 20, growth = 2 },
	{ id = "basket", icon = "🧺", name = { de = "Eierkorb", en = "Egg Basket" }, text = { de = "Ein Ei mehr auf Vorrat", en = "Store one more egg" }, max = 6, price = 50, growth = 4 },
	{ id = "auto", icon = "🔨", name = { de = "Knack-Hammer", en = "Auto Cracker" }, text = { de = "Fertige Eier knacken von allein", en = "Finished eggs crack on their own" }, max = 1, price = 75000, growth = 1 },
} :: { Upgrade }
Config.UpgradeById = {} :: { [string]: Upgrade }
for _, u in Config.Upgrades do
	Config.UpgradeById[u.id] = u
end
Config.WarmthPerLevel = 0.15
Config.LuckPerLevel = 0.05
Config.IncomePerLevel = 0.1
Config.WalkSpeed = 20
Config.SpeedPerLevel = 1.5

-- Brüten: Grundtempo 1, jeder in der Nähe +1, wer auf dem Ei sitzt +3
Config.NearRadius = 9
Config.NearBonus = 1
Config.SitBonus = 3
Config.MaxNear = 5
Config.HelperShare = 0.2 -- Helfer verdienen so viel vom eigenen Einkommen zusätzlich

-- Kleinigkeiten für den Hof: x, z im Hof, Drehung
Config.DecorBonus = 0.03
Config.Decor = {
	{ id = "flowers", name = { de = "Blumenkasten", en = "Flower Box" }, price = 10, x = -14, z = -33, turn = 0 },
	{ id = "lamp", name = { de = "Laterne", en = "Lantern" }, price = 18, x = 29, z = -33, turn = 0 },
	{ id = "bench", name = { de = "Bank", en = "Bench" }, price = 30, x = 15, z = -33, turn = 180 },
	{ id = "mushrooms", name = { de = "Pilze", en = "Mushrooms" }, price = 50, x = -29, z = -32, turn = 0 },
	{ id = "signpost", name = { de = "Wegweiser", en = "Signpost" }, price = 85, x = -22, z = -33, turn = 0 },
	{ id = "haystack", name = { de = "Strohballen", en = "Hay Bales" }, price = 150, x = -29, z = -3, turn = 90 },
	{ id = "scarecrow", name = { de = "Vogelscheuche", en = "Scarecrow" }, price = 260, x = 29, z = -3, turn = 0 },
	{ id = "swing", name = { de = "Schaukel", en = "Swing" }, price = 500, x = -29, z = 6, turn = 90 },
	{ id = "tree", name = { de = "Kirschbaum", en = "Cherry Tree" }, price = 1500, x = 29, z = 7, turn = 0 },
	{ id = "pond", name = { de = "Ententeich", en = "Duck Pond" }, price = 6000, x = -28.5, z = 16, turn = 0 },
	{ id = "fountain", name = { de = "Eierbrunnen", en = "Egg Fountain" }, price = 30000, x = 28.5, z = 17, turn = 0 },
	{ id = "windmill", name = { de = "Windmühle", en = "Windmill" }, price = 150000, x = -27, z = 30, turn = 0 },
	{ id = "balloon", name = { de = "Heißluftballon", en = "Hot Air Balloon" }, price = 900000, x = 27, z = 30, turn = 0 },
	{ id = "carousel", name = { de = "Eierkarussell", en = "Egg Carousel" }, price = 6e6, x = -14, z = 31, turn = 0 },
	{ id = "rocket", name = { de = "Rakete", en = "Rocket" }, price = 50e6, x = 14, z = 31, turn = 0 },
	{ id = "statue", name = { de = "Goldene Eierstatue", en = "Golden Egg Statue" }, price = 400e6, x = 0, z = 31, turn = 0 },
}

-- Umzug: Münzen, Podeste, Nester und Verbesserungen beginnen neu, Kreaturen und Deko bleiben
Config.RebirthPrice = 15e6
Config.RebirthGrowth = 12
Config.RebirthBonus = 0.5
Config.RebirthLuck = 0.05
Config.SetBonus = 0.1 -- je vollständig entdecktem Ei
Config.FriendBonus = 0.1

Config.OfflineShare = 0.5
Config.OfflineHours = 8

-- Fließband
Config.BeltLength = 330
Config.BeltSpeed = 7
Config.BeltEvery = 2.2
Config.BuyRadius = 22

-- Ereignisse für den ganzen Server
Config.EventEvery = 300
Config.EventLength = 75
Config.Events = {
	{ id = "gold", icon = "🌟", name = { de = "Goldregen", en = "Golden Rain" }, text = { de = "Gold-Kreaturen 5× so oft", en = "Gold creatures 5× as often" }, color = rgb(255, 206, 64) },
	{ id = "heat", icon = "☀️", name = { de = "Hitzewelle", en = "Heat Wave" }, text = { de = "Eier brüten doppelt so schnell", en = "Eggs hatch twice as fast" }, color = rgb(255, 128, 60) },
	{ id = "rainbow", icon = "🌈", name = { de = "Regenbogenzeit", en = "Rainbow Time" }, text = { de = "Regenbogen- und Diamant-Kreaturen 6× so oft", en = "Rainbow and diamond creatures 6× as often" }, color = rgb(255, 130, 230) },
	{ id = "parade", icon = "🥚", name = { de = "Eierparade", en = "Egg Parade" }, text = { de = "Viel mehr seltene Eier auf dem Band", en = "Far more rare eggs on the belt" }, color = rgb(120, 206, 255) },
}

-- Aufgaben der Reihe nach. stat zählt ab Beginn der Aufgabe, have ist ein Stand.
export type Quest = { text: Pair, stat: string?, have: string?, n: number, reward: number, target: string? }
local function q(de: string, en: string, kind: string, key: string, n: number, reward: number, target: string?): Quest
	return { text = { de = de, en = en }, stat = if kind == "stat" then key else nil, have = if kind == "have" then key else nil, n = n, reward = reward, target = target }
end
Config.Quests = {
	q("Setz dich auf dein Ei!", "Sit on your egg!", "stat", "sat", 1, 5, "nest"),
	q("Knack dein erstes Ei!", "Crack your first egg!", "stat", "hatched", 1, 10, "nest"),
	q("Hol Münzen am Sparschwein", "Collect coins at the piggy bank", "stat", "collected", 1, 15, "piggy"),
	q("Kauf ein Ei am Fließband", "Buy an egg at the belt", "stat", "bought", 1, 20, "belt"),
	q("Stell etwas Schönes in deinen Hof", "Decorate your yard", "have", "decor", 1, 25, "pad"),
	q("Kauf ein zweites Nest", "Buy a second nest", "have", "nests", 2, 40, "pad"),
	q("Brüte 3 Eier aus", "Hatch 3 eggs", "stat", "hatched", 3, 60),
	q("Kauf eine Verbesserung", "Buy an upgrade", "stat", "upgraded", 1, 60),
	q("Hab 7 Podeste", "Own 7 stands", "have", "stands", 7, 100, "pad"),
	q("Kauf ein Frühstücks-Ei", "Buy a Breakfast Egg", "stat", "egg2", 1, 150, "belt"),
	q("Verschmelze 3 gleiche Kreaturen", "Fuse 3 matching creatures", "stat", "fused", 1, 300),
	q("Entdecke 8 Kreaturen", "Discover 8 creatures", "have", "found", 8, 500),
	q("Sitz 45 Sekunden lang auf Eiern", "Sit on eggs for 45 seconds", "stat", "sitTime", 45, 600),
	q("Hab 6 Dinge im Hof", "Own 6 decorations", "have", "decor", 6, 700, "pad"),
	q("Kauf 3 Tropen-Eier", "Buy 3 Tropical Eggs", "stat", "egg3", 3, 4000, "belt"),
	q("Hab 3 Nester", "Own 3 nests", "have", "nests", 3, 2500, "pad"),
	q("Brüte 25 Eier aus", "Hatch 25 eggs", "stat", "hatched", 25, 6000),
	q("Entdecke 14 Kreaturen", "Discover 14 creatures", "have", "found", 14, 10000),
	q("Kauf 3 Eis-Eier", "Buy 3 Frost Eggs", "stat", "egg4", 3, 40000, "belt"),
	q("Brüte eine Gold-, Diamant- oder Regenbogen-Kreatur aus", "Hatch a gold, diamond or rainbow creature", "stat", "mutated", 1, 50000),
	q("Hab 12 Podeste", "Own 12 stands", "have", "stands", 12, 60000, "pad"),
	q("Kauf 3 Vulkan-Eier", "Buy 3 Volcano Eggs", "stat", "egg5", 3, 350000, "belt"),
	q("Entdecke 20 Kreaturen", "Discover 20 creatures", "have", "found", 20, 500000),
	q("Zieh zum ersten Mal um", "Move house for the first time", "have", "rebirths", 1, 1000),
	q("Kauf ein Galaxie-Ei", "Buy a Galaxy Egg", "stat", "egg6", 1, 4e6, "belt"),
	q("Brüte 100 Eier aus", "Hatch 100 eggs", "stat", "hatched", 100, 5e6),
	q("Entdecke 28 Kreaturen", "Discover 28 creatures", "have", "found", 28, 15e6),
	q("Kauf ein Traum-Ei", "Buy a Dream Egg", "stat", "egg7", 1, 50e6, "belt"),
	q("Zieh dreimal um", "Move house three times", "have", "rebirths", 3, 1e6),
	q("Entdecke alle 35 Kreaturen", "Discover all 35 creatures", "have", "found", 35, 1e9),
} :: { Quest }

-- Geschenke fürs Dabeibleiben (Minuten je Besuch) und Tagesbonus. Ohne Robux, alles gratis.
Config.Gifts = { 2, 5, 10, 18, 30, 45 }
Config.Daily = {
	{ minutes = 2 }, { egg = 1 }, { minutes = 5 }, { egg = 1 }, { minutes = 10 }, { egg = 2 }, { egg = 3 },
} :: { { minutes: number?, egg: number? } }

Config.TradeSlots = 4

-- Höfe 1 bis 4 auf der einen, 5 bis 8 auf der anderen Seite; vorne (-Z) schaut immer zum Band
function Config.plotAt(i: number): CFrame
	local n = Config.PlotsPerSide
	local x = ((i - 1) % n - (n - 1) / 2) * Config.PlotSpacing
	return if i <= n then CFrame.new(x, 0, Config.PlotOffset) else CFrame.new(x, 0, -Config.PlotOffset) * CFrame.Angles(0, math.pi, 0)
end
Config.PlotColors = {
	rgb(255, 104, 128), rgb(255, 164, 60), rgb(120, 210, 90), rgb(70, 180, 255),
	rgb(170, 116, 255), rgb(255, 122, 210), rgb(50, 206, 180), rgb(240, 200, 50),
}

-- Positionen im Hof (Mitte = 0, vorne zum Band = -Z)
local NEST_X = { -3, -11, 5, -19, 13, -27 }
function Config.nestAt(i: number): Vector3
	return Vector3.new(NEST_X[i], 0.5, -17)
end
function Config.standAt(i: number): Vector3
	local row, col = (i - 1) // 5, (i - 1) % 5
	return Vector3.new(-16 + col * 8, 0.5, -4 + row * 8.5)
end
Config.PiggyAt = Vector3.new(24.5, 0.5, -19)
Config.SpawnAt = Vector3.new(0, 0.5, -28)

return Config
