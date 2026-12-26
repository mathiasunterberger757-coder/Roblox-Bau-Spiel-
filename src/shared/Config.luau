--!strict
-- Alle Spielwerte an einer Stelle: Preise, Einnahmen, Positionen, Texte.
-- Positionen sind relativ zum Grundstück: x = links/rechts, z = Tiefe, floor = Etage.
-- z = 0 ist die Eingangstür, negativ geht es ins Gebäude, positiv zur Straße.

export type StationType = {
	name: string,
	fee: number, -- fester Betrag, den ein Gast pro Runde bezahlt
	playTime: number, -- Sekunden pro Runde
	seats: { Vector2 }, -- (seitlich, Abstand) vor dem Gerät
	sit: boolean, -- Gäste sitzen auf Hockern
}

export type Item = {
	id: string,
	name: string,
	kind: "station" | "floor" | "decor" | "car",
	price: number,
	requires: string?,
	station: string?,
	x: number,
	z: number,
	floor: number?, -- Etage, ohne Angabe 1
	icon: string,
	padX: number?,
	padZ: number?,
	guestFactor: number?, -- < 1: Gäste kommen schneller
	incomeBonus: number?, -- 0.1 = +10 % Einnahmen
	hint: string?,
	keep: boolean?, -- bleibt bei einer Neueröffnung erhalten
}

export type Quest = {
	text: string,
	kind: "item" | "stations" | "level" | "guests" | "rides" | "upgrades" | "rebirths",
	id: string?,
	target: number,
	reward: number,
}

local Config = {}

Config.StartCash = 50
Config.MaxLevel = 10

Config.HallWidth = 60
Config.RoomDepth = 44
Config.StairDepth = 18 -- Treppenhaus dahinter, ab zwei Etagen
Config.FloorHeight = 16
Config.LiftZ = -40.5

Config.GuestSpeed = 14
Config.GuestBaseInterval = 4
Config.GuestStops = 3 -- so viele Geräte besucht ein Gast
Config.TillPlays = 15 -- so viele Runden pro Platz passen in eine Gerätekasse
Config.CollectRadius = 10
Config.CashierInterval = 4

Config.VipEvery = 6 -- jeder sechste Gast ist VIP, sobald der VIP-Eingang steht
Config.VipFactor = 3

Config.RebirthCost = 4_000_000
Config.RebirthBonus = 0.5 -- +50 % Einnahmen je Neueröffnung

Config.OfflineShare = 0.2
Config.OfflineMaxSeconds = 4 * 3600

-- Goldene Minute: alle zehn Minuten zahlen Gäste eine Minute lang doppelt
Config.RushEvery = 600
Config.RushSeconds = 60
Config.RushFactor = 2

Config.Cars = {
	car = { name = "Stadtflitzer", speed = 60 },
	car2 = { name = "Sportwagen", speed = 85 },
	car3 = { name = "Goldener Supersportwagen", speed = 110 },
}
Config.CarOrder = { "car3", "car2", "car" } -- das beste Auto zuerst
Config.GarageX = 44
Config.CarHome = -12 -- z in der Garage
Config.CarHomeOutside = 7 -- z in der Einfahrt, solange es keine Garage gibt

-- Gästefahrt: am Straßenende abholen, vor der eigenen Einfahrt absetzen
Config.RideCooldown = 45
Config.RideRadius = 11
Config.RideMinutes = 0.75 -- Lohn in Minuten-Einnahmen, mit Garage doppelt
Config.RideBase = 600

-- Tagesbonus: fester Betrag oder so viele Minuten-Einnahmen, was mehr ist
Config.Daily = {
	{ cash = 100, minutes = 2 },
	{ cash = 500, minutes = 3 },
	{ cash = 2000, minutes = 4 },
	{ cash = 5000, minutes = 5 },
	{ cash = 10000, minutes = 6 },
	{ cash = 25000, minutes = 8 },
	{ cash = 50000, minutes = 15 },
}

-- Aufträge der Reihe nach, danach geht es endlos mit QuestLoop weiter
Config.Quests = {
	{ text = "Kaufe deinen ersten Automaten", kind = "item", id = "slot1", target = 1, reward = 60 },
	{ text = "Kaufe einen zweiten Automaten", kind = "stations", target = 2, reward = 60 },
	{ text = "Verbessere ein Gerät auf Stufe 2", kind = "level", target = 2, reward = 120 },
	{ text = "Empfange 10 Gäste", kind = "guests", target = 10, reward = 200 },
	{ text = "Besitze 4 Automaten", kind = "stations", target = 4, reward = 300 },
	{ text = "Stelle einen Kassierer ein", kind = "item", id = "cashier", target = 1, reward = 500 },
	{ text = "Besitze 8 Automaten", kind = "stations", target = 8, reward = 1000 },
	{ text = "Baue die 2. Etage", kind = "item", id = "floor2", target = 1, reward = 3000 },
	{ text = "Kaufe den Stadtflitzer", kind = "item", id = "car", target = 1, reward = 2500 },
	{ text = "Hole mit dem Auto Gäste ab", kind = "rides", target = 1, reward = 3000 },
	{ text = "Bringe ein Gerät auf Stufe 5", kind = "level", target = 5, reward = 4000 },
	{ text = "Baue eine Garage", kind = "item", id = "garage", target = 1, reward = 8000 },
	{ text = "Baue die 3. Etage", kind = "item", id = "floor3", target = 1, reward = 15000 },
	{ text = "Mache 5 Gästefahrten", kind = "rides", target = 5, reward = 20000 },
	{ text = "Empfange 600 Gäste", kind = "guests", target = 600, reward = 40000 },
	{ text = "Kaufe den Sportwagen", kind = "item", id = "car2", target = 1, reward = 40000 },
	{ text = "Baue die VIP-Lounge", kind = "item", id = "floor4", target = 1, reward = 100000 },
	{ text = "Bringe ein Gerät auf Stufe 10", kind = "level", target = 10, reward = 120000 },
	{ text = "Besitze alle 20 Geräte", kind = "stations", target = 20, reward = 400000 },
	{ text = "Baue die goldene Fassade", kind = "item", id = "gold", target = 1, reward = 500000 },
	{ text = "Feiere eine Neueröffnung", kind = "rebirths", target = 1, reward = 1000 },
} :: { Quest }
Config.QuestLoop = {
	{ text = "Empfange 300 weitere Gäste", kind = "guests", target = 300, reward = 1000 },
	{ text = "Verbessere 15-mal ein Gerät", kind = "upgrades", target = 15, reward = 1000 },
	{ text = "Mache 4 Gästefahrten", kind = "rides", target = 4, reward = 1000 },
} :: { Quest }
Config.QuestLoopMinutes = 5 -- Lohn der Endlos-Aufträge in Minuten-Einnahmen

local TABLE_SEATS = { Vector2.new(-4.5, 5.2), Vector2.new(0, 5.2), Vector2.new(4.5, 5.2) }
local ROUND_SEATS = { Vector2.new(-5.2, 5), Vector2.new(0, 6.7), Vector2.new(5.2, 5) }

Config.Stations = {
	slot = { name = "Spielautomat", fee = 25, playTime = 5, sit = true, seats = { Vector2.new(0, 3.6) } },
	roulette = { name = "Roulette-Tisch", fee = 170, playTime = 8, sit = true, seats = TABLE_SEATS },
	dice = { name = "Würfeltisch", fee = 300, playTime = 8, sit = false, seats = TABLE_SEATS },
	blackjack = { name = "Blackjack-Tisch", fee = 1000, playTime = 8, sit = true, seats = ROUND_SEATS },
	poker = { name = "Poker-Tisch", fee = 2000, playTime = 10, sit = true, seats = TABLE_SEATS },
	goldslot = { name = "Goldautomat", fee = 8000, playTime = 5, sit = true, seats = { Vector2.new(0, 4.3) } },
	baccarat = { name = "Baccarat-Tisch", fee = 11000, playTime = 9, sit = true, seats = TABLE_SEATS },
	wheel = { name = "Glücksrad", fee = 16000, playTime = 8, sit = false, seats = TABLE_SEATS },
} :: { [string]: StationType }

local SLOT, WHEEL, DICE, CARDS, GEM, CROWN, UP, STAR = "🎰", "🎡", "🎲", "🃏", "💎", "👑", "🏢", "⭐"

-- Reihenfolge = empfohlene Kaufreihenfolge
Config.Items = {
	-- Etage 1: Automaten
	{ id = "slot1", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 50, x = -25, z = -9 },
	{ id = "slot2", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 100, requires = "slot1", x = 25, z = -9 },
	{ id = "slot3", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 250, requires = "slot2", x = -25, z = -18 },
	{ id = "billboard", icon = "📣", name = "Werbetafel", kind = "decor", price = 400, requires = "slot3", x = 26, z = 23, padX = 14, padZ = 22, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "slot4", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 600, requires = "slot3", x = 25, z = -18 },
	{ id = "slot5", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 800, requires = "slot4", x = -25, z = -27 },
	{ id = "cashier", icon = "💵", name = "Kassierer", kind = "decor", price = 1000, requires = "slot4", x = 13, z = -2.6, padX = 11, padZ = -8, hint = "Sammelt automatisch ein" },
	{ id = "slot6", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 1300, requires = "slot5", x = 25, z = -27 },
	{ id = "slot7", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 1600, requires = "slot6", x = -25, z = -36 },
	{ id = "slot8", icon = SLOT, name = "Spielautomat", kind = "station", station = "slot", price = 2000, requires = "slot7", x = 25, z = -36 },

	-- Etage 2: Roulette und Würfel
	{ id = "floor2", icon = UP, name = "2. Etage", kind = "floor", price = 2500, requires = "slot8", x = 0, z = -32, hint = "Roulette und Würfel" },
	{ id = "roulette1", icon = WHEEL, name = "Roulette-Tisch", kind = "station", station = "roulette", price = 3000, requires = "floor2", floor = 2, x = -17, z = -12 },
	{ id = "neon", icon = "💡", name = "Neon-Fassade", kind = "decor", price = 6500, requires = "roulette1", x = 0, z = 0, padX = 14, padZ = 6, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "car", icon = "🚗", name = "Stadtflitzer", kind = "car", price = 5000, requires = "roulette1", x = 33.6, z = 13, hint = "Dein erstes Auto", keep = true },
	{ id = "roulette2", icon = WHEEL, name = "Roulette-Tisch", kind = "station", station = "roulette", price = 9000, requires = "roulette1", floor = 2, x = 17, z = -12 },
	{ id = "dice1", icon = DICE, name = "Würfeltisch", kind = "station", station = "dice", price = 13000, requires = "roulette2", floor = 2, x = -17, z = -31 },
	{ id = "snacks", icon = "🍿", name = "Snackbar", kind = "decor", price = 16000, requires = "neon", x = -21, z = 12, padX = -12, padZ = 14, incomeBonus = 0.15, hint = "+15 % Einnahmen" },
	{ id = "garage", icon = "🏠", name = "Garage", kind = "decor", price = 18000, requires = "car", x = 44, z = -12, padX = 44, padZ = 22, hint = "Fahrten bringen doppelt", keep = true },
	{ id = "dice2", icon = DICE, name = "Würfeltisch", kind = "station", station = "dice", price = 20000, requires = "dice1", floor = 2, x = 17, z = -31 },

	-- Etage 3: Karten
	{ id = "floor3", icon = UP, name = "3. Etage", kind = "floor", price = 32000, requires = "dice2", floor = 2, x = 0, z = -32, hint = "Blackjack und Poker" },
	{ id = "blackjack1", icon = CARDS, name = "Blackjack-Tisch", kind = "station", station = "blackjack", price = 45000, requires = "floor3", floor = 3, x = -17, z = -12 },
	{ id = "limo", icon = "🚘", name = "Limousinen-Service", kind = "decor", price = 60000, requires = "blackjack1", x = -20, z = 25, padX = -7.5, padZ = 24, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "blackjack2", icon = CARDS, name = "Blackjack-Tisch", kind = "station", station = "blackjack", price = 80000, requires = "blackjack1", floor = 3, x = 17, z = -12 },
	{ id = "car2", icon = "🏎️", name = "Sportwagen", kind = "car", price = 100000, requires = "garage", x = 33.6, z = 13, hint = "Viel schneller", keep = true },
	{ id = "poker1", icon = CARDS, name = "Poker-Tisch", kind = "station", station = "poker", price = 120000, requires = "blackjack2", floor = 3, x = -17, z = -31 },
	{ id = "fountain", icon = "⛲", name = "Springbrunnen", kind = "decor", price = 150000, requires = "limo", x = 21, z = 12, padX = 10.5, padZ = 14, incomeBonus = 0.2, hint = "+20 % Einnahmen" },
	{ id = "poker2", icon = CARDS, name = "Poker-Tisch", kind = "station", station = "poker", price = 180000, requires = "poker1", floor = 3, x = 17, z = -31 },

	-- Etage 4: VIP-Lounge
	{ id = "floor4", icon = UP, name = "VIP-Lounge", kind = "floor", price = 260000, requires = "poker2", floor = 3, x = 0, z = -32, hint = "4. Etage" },
	{ id = "goldslot1", icon = GEM, name = "Goldautomat", kind = "station", station = "goldslot", price = 350000, requires = "floor4", floor = 4, x = -25, z = -31 },
	{ id = "vip", icon = STAR, name = "VIP-Eingang", kind = "decor", price = 450000, requires = "goldslot1", x = 0, z = 0, padX = -14, padZ = 6, hint = "VIP-Gäste zahlen dreifach" },
	{ id = "goldslot2", icon = GEM, name = "Goldautomat", kind = "station", station = "goldslot", price = 480000, requires = "goldslot1", floor = 4, x = 25, z = -31 },
	{ id = "baccarat", icon = CARDS, name = "Baccarat-Tisch", kind = "station", station = "baccarat", price = 700000, requires = "goldslot2", floor = 4, x = -17, z = -12 },
	{ id = "car3", icon = "🏆", name = "Goldener Supersportwagen", kind = "car", price = 900000, requires = "car2", x = 33.6, z = 13, hint = "Schnellstes Auto", keep = true },
	{ id = "wheel", icon = WHEEL, name = "Glücksrad", kind = "station", station = "wheel", price = 1000000, requires = "baccarat", floor = 4, x = 17, z = -12 },
	{ id = "gold", icon = CROWN, name = "Goldene Fassade", kind = "decor", price = 1800000, requires = "wheel", x = 0, z = 0, padX = 0, padZ = 16, guestFactor = 0.8, incomeBonus = 0.25, hint = "Mehr Gäste, +25 %" },
} :: { Item }

-- Zehn Grundstücke, fünf nebeneinander auf jeder Straßenseite.
-- Die Serverhöchstzahl in den Roblox-Spieleinstellungen muss auch 10 sein.
Config.PlotsPerSide = 5
Config.PlotSpacing = 108 -- rechts neben dem Gebäude ist Platz für Garage und Einfahrt
Config.StreetOffset = 48 -- Abstand Eingangstür bis Straßenmitte
Config.SidewalkZ = 33

function Config.streetLength(): number
	return Config.PlotSpacing * Config.PlotsPerSide + 90
end

-- Bushaltestelle am linken (-1) oder rechten (1) Straßenende
function Config.stopPosition(side: number): Vector3
	return Vector3.new(side * (Config.streetLength() / 2 - 18), 0, 0)
end

return Config
