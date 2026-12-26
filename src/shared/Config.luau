--!strict
-- Alle Spielwerte an einer Stelle: Preise, Einnahmen, Positionen, Texte.
-- Positionen sind relativ zum Grundstück: x = links/rechts, z = Tiefe, floor = Etage.
-- z = 0 ist die Eingangstür, negativ geht es ins Gebäude, positiv zur Straße.

export type StationType = {
	name: string,
	fee: number, -- fester Betrag, den ein Gast pro Runde bezahlt
	playTime: number, -- Sekunden pro Runde
	seats: { Vector2 }, -- (seitlich, Abstand) vor dem Gerät
	sit: boolean, -- Gäste sitzen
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
	small: boolean?, -- günstige Kleinigkeit mit kleiner Kaufplatte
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

Config.StartCash = 100 -- erster Automat und gleich danach die ersten Kleinigkeiten
Config.SmallBonus = 0.02 -- jede Kleinigkeit bringt +2 % Einnahmen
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
Config.RegisterSpot = Vector3.new(13, 0.2, -7.4) -- Leuchtkreis vor der Kasse, hier holt man das Geld ab
Config.RegisterRadius = 4.5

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
	{ text = "Kaufe deinen ersten Automaten", kind = "item", id = "arcade1", target = 1, reward = 60 },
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
	{ text = "Baue die Galaxie-Lounge", kind = "item", id = "floor4", target = 1, reward = 100000 },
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

local THREE = { Vector2.new(-4.5, 5.2), Vector2.new(0, 5.2), Vector2.new(4.5, 5.2) }

Config.Stations = {
	arcade = { name = "Videospiel", fee = 25, playTime = 5, sit = true, seats = { Vector2.new(0, 3.6) } },
	hockey = { name = "Airhockey", fee = 170, playTime = 8, sit = false, seats = THREE },
	dance = { name = "Tanzbühne", fee = 300, playTime = 8, sit = false, seats = THREE },
	racing = { name = "Rennsimulator", fee = 1000, playTime = 8, sit = true, seats = THREE },
	pinball = { name = "Flipper-Ecke", fee = 2000, playTime = 10, sit = false, seats = THREE },
	retro = { name = "Goldener Klassiker", fee = 8000, playTime = 5, sit = true, seats = { Vector2.new(0, 4.3) } },
	vr = { name = "VR-Welten", fee = 11000, playTime = 9, sit = false, seats = THREE },
	space = { name = "Galaxie-Flug", fee = 16000, playTime = 8, sit = true, seats = THREE },
} :: { [string]: StationType }

local GAME, CROWN, UP, STAR = "🕹️", "👑", "🏢", "⭐"

-- Reihenfolge = empfohlene Kaufreihenfolge
Config.Items = {
	-- Etage 1: Videospiele, dazwischen viele günstige Kleinigkeiten
	{ id = "arcade1", icon = GAME, name = "Sternenjäger", kind = "station", station = "arcade", price = 50, x = -25, z = -9 },
	{ id = "trash", icon = "🗑️", name = "Mülleimer", kind = "decor", small = true, price = 10, requires = "arcade1", x = -8, z = -2.6, padX = -8, padZ = -6, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "mat", icon = "🚪", name = "Fußmatte", kind = "decor", small = true, price = 15, requires = "arcade1", x = 0, z = 4, padX = 0, padZ = 4, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "plant", icon = "🪴", name = "Topfpflanze", kind = "decor", small = true, price = 20, requires = "arcade1", x = -17, z = -13.5, padX = -12, padZ = -13.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "lamp", icon = "💡", name = "Stehlampe", kind = "decor", small = true, price = 25, requires = "arcade1", x = 17, z = -13.5, padX = 12, padZ = -13.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "rug", icon = "⭐", name = "Sternteppich", kind = "decor", small = true, price = 30, requires = "arcade1", x = 12, z = -22.5, padX = 12, padZ = -22.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "arcade2", icon = GAME, name = "Turbo Rallye", kind = "station", station = "arcade", price = 100, requires = "arcade1", x = 25, z = -9 },
	{ id = "bench", icon = "🛋️", name = "Sitzbank", kind = "decor", small = true, price = 40, requires = "arcade2", x = -16, z = -22.5, padX = -10.5, padZ = -22.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "water", icon = "💧", name = "Wasserspender", kind = "decor", small = true, price = 45, requires = "arcade2", x = 17, z = -31.5, padX = 12, padZ = -31.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "balloons", icon = "🎈", name = "Luftballons", kind = "decor", small = true, price = 50, requires = "arcade2", x = -10, z = 2.6, padX = -10, padZ = 6.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "beanbag", icon = "🟣", name = "Sitzsäcke", kind = "decor", small = true, price = 60, requires = "arcade2", x = -15, z = -31.5, padX = -9.5, padZ = -31.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "sign", icon = "🪧", name = "Aufsteller", kind = "decor", small = true, price = 70, requires = "arcade2", x = 9, z = 28, padX = 9, padZ = 24, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "tubs", icon = "🌷", name = "Blumenkübel", kind = "decor", small = true, price = 80, requires = "arcade2", x = -27, z = 4, padX = -27, padZ = 8.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "arcade3", icon = GAME, name = "Monster Mix", kind = "station", station = "arcade", price = 250, requires = "arcade2", x = -25, z = -18 },
	{ id = "lights", icon = "✨", name = "Lichterkette", kind = "decor", small = true, price = 90, requires = "arcade3", x = 0, z = -22, padX = 9.5, padZ = -40.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "comics", icon = "📚", name = "Comicregal", kind = "decor", small = true, price = 100, requires = "arcade3", x = -28, z = -13.5, padX = -22.5, padZ = -13.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "drinks", icon = "🥤", name = "Getränkeautomat", kind = "decor", small = true, price = 120, requires = "arcade3", x = -28, z = -22.5, padX = -22.5, padZ = -22.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "flags", icon = "🚩", name = "Fahnen", kind = "decor", small = true, price = 140, requires = "arcade3", x = 29, z = 4, padX = 29, padZ = 8.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "billboard", icon = "📣", name = "Werbetafel", kind = "decor", price = 400, requires = "arcade3", x = 26, z = 23, padX = 14, padZ = 22, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "arcade4", icon = GAME, name = "Dino Sprung", kind = "station", station = "arcade", price = 600, requires = "arcade3", x = 25, z = -18 },
	{ id = "tv", icon = "📺", name = "Retro-Fernseher", kind = "decor", small = true, price = 160, requires = "arcade4", x = 28, z = -31.5, padX = 22.5, padZ = -31.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "speaker", icon = "🔊", name = "Lautsprecher", kind = "decor", small = true, price = 180, requires = "arcade4", x = 28, z = -13.5, padX = 22.5, padZ = -13.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "trophies", icon = "🏆", name = "Pokalregal", kind = "decor", small = true, price = 200, requires = "arcade4", x = -28, z = -31.5, padX = -22.5, padZ = -31.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "pixel", icon = "👾", name = "Pixel-Figur", kind = "decor", small = true, price = 220, requires = "arcade4", x = 27.5, z = -22.5, padX = 22, padZ = -22.5, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "bikes", icon = "🚲", name = "Fahrradständer", kind = "decor", small = true, price = 250, requires = "arcade4", x = -32, z = 16, padX = -28, padZ = 16, incomeBonus = Config.SmallBonus, hint = "+2 % Einnahmen" },
	{ id = "arcade5", icon = GAME, name = "Block Party", kind = "station", station = "arcade", price = 800, requires = "arcade4", x = -25, z = -27 },
	{ id = "cashier", icon = "💵", name = "Kassierer", kind = "decor", price = 1000, requires = "arcade4", x = 13, z = -2.6, padX = 13, padZ = -7.4, hint = "Alles Geld an einer Kasse" },
	{ id = "arcade6", icon = GAME, name = "Ninja Lauf", kind = "station", station = "arcade", price = 1300, requires = "arcade5", x = 25, z = -27 },
	{ id = "arcade7", icon = GAME, name = "Tiefsee", kind = "station", station = "arcade", price = 1600, requires = "arcade6", x = -25, z = -36 },
	{ id = "arcade8", icon = GAME, name = "Robo Boxen", kind = "station", station = "arcade", price = 2000, requires = "arcade7", x = 25, z = -36 },

	-- Etage 2: Airhockey und Tanzen
	{ id = "floor2", icon = UP, name = "2. Etage", kind = "floor", price = 2500, requires = "arcade8", x = 0, z = -32, hint = "Airhockey und Tanzen" },
	{ id = "hockey1", icon = "🏒", name = "Airhockey", kind = "station", station = "hockey", price = 3000, requires = "floor2", floor = 2, x = -17, z = -12 },
	{ id = "neon", icon = "💡", name = "Neon-Fassade", kind = "decor", price = 6500, requires = "hockey1", x = 0, z = 0, padX = 14, padZ = 6, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "car", icon = "🚗", name = "Stadtflitzer", kind = "car", price = 5000, requires = "hockey1", x = 33.6, z = 13, hint = "Dein erstes Auto", keep = true },
	{ id = "hockey2", icon = "🏒", name = "Airhockey", kind = "station", station = "hockey", price = 9000, requires = "hockey1", floor = 2, x = 17, z = -12 },
	{ id = "dance1", icon = "🕺", name = "Tanzbühne", kind = "station", station = "dance", price = 13000, requires = "hockey2", floor = 2, x = -17, z = -31 },
	{ id = "snacks", icon = "🍿", name = "Snackbar", kind = "decor", price = 16000, requires = "neon", x = -21, z = 12, padX = -12, padZ = 14, incomeBonus = 0.15, hint = "+15 % Einnahmen" },
	{ id = "garage", icon = "🏠", name = "Garage", kind = "decor", price = 18000, requires = "car", x = 44, z = -12, padX = 44, padZ = 22, hint = "Fahrten bringen doppelt", keep = true },
	{ id = "dance2", icon = "🕺", name = "Tanzbühne", kind = "station", station = "dance", price = 20000, requires = "dance1", floor = 2, x = 17, z = -31 },

	-- Etage 3: Rennen und Flipper
	{ id = "floor3", icon = UP, name = "3. Etage", kind = "floor", price = 32000, requires = "dance2", floor = 2, x = 0, z = -32, hint = "Rennen und Flipper" },
	{ id = "racing1", icon = "🏁", name = "Rennsimulator", kind = "station", station = "racing", price = 45000, requires = "floor3", floor = 3, x = -17, z = -12 },
	{ id = "limo", icon = "🚘", name = "Limousinen-Service", kind = "decor", price = 60000, requires = "racing1", x = -20, z = 25, padX = -7.5, padZ = 24, guestFactor = 0.75, hint = "Mehr Gäste" },
	{ id = "racing2", icon = "🏁", name = "Rennsimulator", kind = "station", station = "racing", price = 80000, requires = "racing1", floor = 3, x = 17, z = -12 },
	{ id = "car2", icon = "🏎️", name = "Sportwagen", kind = "car", price = 100000, requires = "garage", x = 33.6, z = 13, hint = "Viel schneller", keep = true },
	{ id = "pinball1", icon = "🌟", name = "Flipper-Ecke", kind = "station", station = "pinball", price = 120000, requires = "racing2", floor = 3, x = -17, z = -31 },
	{ id = "fountain", icon = "⛲", name = "Springbrunnen", kind = "decor", price = 150000, requires = "limo", x = 21, z = 12, padX = 10.5, padZ = 14, incomeBonus = 0.2, hint = "+20 % Einnahmen" },
	{ id = "pinball2", icon = "🌟", name = "Flipper-Ecke", kind = "station", station = "pinball", price = 180000, requires = "pinball1", floor = 3, x = 17, z = -31 },

	-- Etage 4: Galaxie-Lounge
	{ id = "floor4", icon = UP, name = "Galaxie-Lounge", kind = "floor", price = 260000, requires = "pinball2", floor = 3, x = 0, z = -32, hint = "4. Etage" },
	{ id = "retro1", icon = "🐲", name = "Goldener Klassiker", kind = "station", station = "retro", price = 350000, requires = "floor4", floor = 4, x = -25, z = -31 },
	{ id = "vip", icon = STAR, name = "VIP-Eingang", kind = "decor", price = 450000, requires = "retro1", x = 0, z = 0, padX = -14, padZ = 6, hint = "VIP-Gäste zahlen dreifach" },
	{ id = "retro2", icon = "🐲", name = "Goldener Klassiker", kind = "station", station = "retro", price = 480000, requires = "retro1", floor = 4, x = 25, z = -31 },
	{ id = "vr", icon = "🥽", name = "VR-Welten", kind = "station", station = "vr", price = 700000, requires = "retro2", floor = 4, x = -17, z = -12 },
	{ id = "car3", icon = "🏆", name = "Goldener Supersportwagen", kind = "car", price = 900000, requires = "car2", x = 33.6, z = 13, hint = "Schnellstes Auto", keep = true },
	{ id = "space", icon = "🚀", name = "Galaxie-Flug", kind = "station", station = "space", price = 1000000, requires = "vr", floor = 4, x = 17, z = -12 },
	{ id = "gold", icon = CROWN, name = "Goldene Fassade", kind = "decor", price = 1800000, requires = "space", x = 0, z = 0, padX = 0, padZ = 16, guestFactor = 0.8, incomeBonus = 0.25, hint = "Mehr Gäste, +25 %" },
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
