--!strict
-- Alle Spielwerte an einer Stelle: Preise, Einnahmen, Positionen, Texte.
-- Positionen sind relativ zum Grundstück: x = links/rechts, z = Tiefe.
-- z = 0 ist die Eingangstür, negativ geht es ins Gebäude, positiv zur Straße.

export type StationType = {
	name: string,
	fee: number, -- fester Betrag, den ein Gast pro Runde bezahlt
	playTime: number, -- Sekunden pro Runde
	seats: { Vector2 }, -- (seitlich, Abstand) vor dem Gerät
}

export type Item = {
	id: string,
	name: string,
	kind: "station" | "hall" | "decor",
	price: number,
	requires: string?,
	station: string?,
	x: number,
	z: number,
	padX: number?,
	padZ: number?,
	guestFactor: number?, -- < 1: Gäste kommen schneller
	incomeBonus: number?, -- 0.1 = +10 % Einnahmen
	hint: string?,
}

local Config = {}

Config.StartCash = 50
Config.MaxLevel = 10

Config.HallWidth = 56
Config.FirstHallDepth = 32
Config.HallDepth = 28

Config.GuestSpeed = 12
Config.GuestBaseInterval = 4
Config.GuestStops = 3 -- so viele Geräte besucht ein Gast
Config.TillPlays = 15 -- so viele Runden pro Platz passen in eine Gerätekasse
Config.CollectRadius = 10
Config.CashierInterval = 4

Config.VipEvery = 6 -- jeder sechste Gast ist VIP, sobald der VIP-Eingang steht
Config.VipFactor = 3

Config.RebirthCost = 3_000_000
Config.RebirthBonus = 0.5 -- +50 % Einnahmen je Neueröffnung

Config.OfflineShare = 0.2
Config.OfflineMaxSeconds = 4 * 3600

local TABLE_SEATS = { Vector2.new(-4.5, 7.5), Vector2.new(0, 7.5), Vector2.new(4.5, 7.5) }

Config.Stations = {
	slot = { name = "Spielautomat", fee = 20, playTime = 5, seats = { Vector2.new(0, 4.5) } },
	roulette = { name = "Roulette-Tisch", fee = 130, playTime = 8, seats = TABLE_SEATS },
	blackjack = { name = "Blackjack-Tisch", fee = 800, playTime = 8, seats = TABLE_SEATS },
	poker = { name = "Poker-Tisch", fee = 4500, playTime = 10, seats = TABLE_SEATS },
	wheel = { name = "Glücksrad", fee = 8000, playTime = 8, seats = TABLE_SEATS },
} :: { [string]: StationType }

-- Reihenfolge = empfohlene Kaufreihenfolge
Config.Items = {
	{ id = "slot1", name = "Spielautomat", kind = "station", station = "slot", price = 50, x = -23, z = -8.5 },
	{ id = "slot2", name = "Spielautomat", kind = "station", station = "slot", price = 100, requires = "slot1", x = 23, z = -8.5 },
	{ id = "slot3", name = "Spielautomat", kind = "station", station = "slot", price = 250, requires = "slot2", x = -23, z = -17 },
	{ id = "billboard", name = "Werbetafel", kind = "decor", price = 400, requires = "slot3", x = 27, z = 23, padX = 18, padZ = 23, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "slot4", name = "Spielautomat", kind = "station", station = "slot", price = 700, requires = "slot3", x = 23, z = -17 },
	{ id = "slot5", name = "Spielautomat", kind = "station", station = "slot", price = 1100, requires = "slot4", x = -23, z = -25.5 },
	{ id = "cashier", name = "Kassierer", kind = "decor", price = 1600, requires = "slot4", x = 15, z = -2.8, padX = 10, padZ = -5, hint = "Sammelt automatisch ein" },
	{ id = "slot6", name = "Spielautomat", kind = "station", station = "slot", price = 2000, requires = "slot5", x = 23, z = -25.5 },

	{ id = "hall2", name = "Roulette-Saal", kind = "hall", price = 3000, requires = "slot6", x = 0, z = -28, hint = "Größeres Gebäude" },
	{ id = "roulette1", name = "Roulette-Tisch", kind = "station", station = "roulette", price = 5000, requires = "hall2", x = -16, z = -46 },
	{ id = "neon", name = "Neon-Schild", kind = "decor", price = 9000, requires = "roulette1", x = 0, z = 0, padX = 11, padZ = 5, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "roulette2", name = "Roulette-Tisch", kind = "station", station = "roulette", price = 14000, requires = "roulette1", x = 16, z = -46 },
	{ id = "snacks", name = "Snackbar", kind = "decor", price = 20000, requires = "neon", x = -19, z = 12, padX = -10, padZ = 12, incomeBonus = 0.15, hint = "+15 % Einnahmen" },

	{ id = "hall3", name = "Blackjack-Saal", kind = "hall", price = 28000, requires = "roulette2", x = 0, z = -56, hint = "Größeres Gebäude" },
	{ id = "blackjack1", name = "Blackjack-Tisch", kind = "station", station = "blackjack", price = 40000, requires = "hall3", x = -16, z = -74 },
	{ id = "limo", name = "Limousinen-Service", kind = "decor", price = 60000, requires = "blackjack1", x = -20, z = 25, padX = -8, padZ = 25, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "blackjack2", name = "Blackjack-Tisch", kind = "station", station = "blackjack", price = 90000, requires = "blackjack1", x = 16, z = -74 },
	{ id = "fountain", name = "Springbrunnen", kind = "decor", price = 130000, requires = "limo", x = 19, z = 12, padX = 9, padZ = 12, incomeBonus = 0.2, hint = "+20 % Einnahmen" },

	{ id = "hall4", name = "VIP-Saal", kind = "hall", price = 200000, requires = "blackjack2", x = 0, z = -84, hint = "Größeres Gebäude" },
	{ id = "poker", name = "Poker-Tisch", kind = "station", station = "poker", price = 300000, requires = "hall4", x = -16, z = -102 },
	{ id = "vip", name = "VIP-Eingang", kind = "decor", price = 450000, requires = "poker", x = 0, z = 6, padX = -11, padZ = 5, hint = "VIP-Gäste zahlen dreifach" },
	{ id = "wheel", name = "Glücksrad", kind = "station", station = "wheel", price = 700000, requires = "poker", x = 16, z = -102 },
	{ id = "gold", name = "Goldene Fassade", kind = "decor", price = 1400000, requires = "wheel", x = 0, z = 0, padX = 0, padZ = 10, guestFactor = 0.75, incomeBonus = 0.25, hint = "Mehr Gäste, +25 % Einnahmen" },
} :: { Item }

-- Zehn Grundstücke, fünf nebeneinander auf jeder Straßenseite.
-- Die Serverhöchstzahl in den Roblox-Spieleinstellungen muss auch 10 sein.
Config.PlotsPerSide = 5
Config.PlotSpacing = 84
Config.StreetOffset = 48 -- Abstand Eingangstür bis Straßenmitte
Config.SidewalkZ = 33

return Config
