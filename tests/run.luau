local env = require("./env")
local process = require("@lune/process")
local roblox = env.roblox
local CFrame, Vector3, Instance = roblox.CFrame, roblox.Vector3, roblox.Instance

local Config = env.shared("Config")
local Economy = env.shared("Economy")
local Format = env.shared("Format")
local GuestPath = env.shared("GuestPath")
local World = env.server("World")
local Tycoon = env.server("Tycoon")

local passed, failed = 0, 0
local function test(name, run)
	local ok, err = pcall(run)
	if ok then
		passed += 1
		print("ok    " .. name)
	else
		failed += 1
		print("FEHLER " .. name .. "\n      " .. tostring(err))
	end
end
local function eq(a, b, note)
	if a ~= b then
		error(`{note or ""} erwartet {b}, bekommen {a}`, 2)
	end
end

local nextId = 0
local function newArcade(data, cf)
	nextId += 1
	local player = { UserId = nextId, DisplayName = "Test", attributes = {}, Character = nil }
	function player:SetAttribute(name, value) self.attributes[name] = value end
	local log = { notes = {}, collected = 0, registers = 0 }
	local arcade = Tycoon.new(player, cf or CFrame.new(84, 0, 48) * CFrame.Angles(0, math.pi, 0), data or Tycoon.newData(), {
		notify = function(kind, text) table.insert(log.notes, { kind, text }) end,
		collected = function(_, amount, register) log.collected += amount; if register then log.registers += 1 end end,
		now = function() return 1000 end,
	})
	return arcade, player, log
end

local function everything()
	local data = Tycoon.newData()
	for _, item in Config.Items do data.owned[item.id] = true end
	return data
end

test("Geldanzeige", function()
	eq(Format.money(0), "0 $")
	eq(Format.money(999), "999 $")
	eq(Format.money(1000), "1K $")
	eq(Format.money(1250), "1,25K $")
	eq(Format.money(12500), "12,5K $")
	eq(Format.money(100000), "100K $")
	eq(Format.money(999999), "999K $")
	eq(Format.money(5000000), "5M $")
end)

test("Kaufkette: alles ist erreichbar, Vorgänger stehen davor", function()
	local seen, owned = {}, {}
	for _, item in Config.Items do
		assert(not seen[item.id], "doppelte id " .. item.id)
		if item.requires then assert(seen[item.requires], item.id .. " vor Vorgänger") end
		seen[item.id] = true
		assert(Economy.isAvailable(owned, item.id), item.id)
		owned[item.id] = true
	end
	eq(#Economy.available(owned), 0)
	eq(#Economy.available({}), 1, "Start nur mit einem Automaten")
	assert(Economy.available({})[1].price <= Config.StartCash)
end)

test("Nichts überlappt, jede Etage wird vor ihren Geräten gekauft", function()
	local floors, taken = 1, {}
	for _, item in Config.Items do
		assert((item.floor or 1) <= floors, item.id .. " steht auf einer Etage, die es noch nicht gibt")
		if item.kind == "floor" then
			eq(item.floor or 1, floors, "Kaufplatte der nächsten Etage")
			floors += 1
		end
		if item.kind == "station" then
			assert(-item.z + 7 <= Config.RoomDepth, item.id .. " steckt in der Rückwand")
			for _, other in taken do
				if other.floor == item.floor then
					assert(math.abs(other.x - item.x) > 12 or math.abs(other.z - item.z) >= 8.5, item.id .. " überlappt " .. other.id)
				end
			end
			table.insert(taken, item)
		end
	end
	eq(floors, 4)
end)

test("Weg kodieren, dekodieren, ablaufen", function()
	local points = { Vector3.new(0, 0, 0), Vector3.new(10, 0, 0), Vector3.new(10, 0, -20) }
	local move = GuestPath.decode(GuestPath.encode(100, 10, Vector3.new(1, 2, 3), true, points))
	eq(GuestPath.duration(points, 10), 3); eq(move.sit, true)
	local p, _, walking = GuestPath.sample(move, 102)
	eq(p, Vector3.new(10, 0, -10)); eq(walking, true)
	p, _, walking = GuestPath.sample(move, 200)
	eq(p, Vector3.new(10, 0, -20)); eq(walking, false)
end)

test("Kaufen zieht Geld ab, baut auf und lehnt Unerlaubtes ab", function()
	local arcade = newArcade()
	eq(arcade:buy("arcade2"), false, "Vorgänger fehlt")
	eq(arcade:buy("quatsch"), false)
	eq(arcade:buy("arcade1"), true)
	eq(arcade.data.cash, 50)
	eq(arcade:buy("arcade1"), false, "doppelt")
	eq(arcade:buy("arcade2"), false, "kein Geld")
	assert(arcade.stations.arcade1)
end)

test("Preise: jeder sichtbare Kauf und jede Verbesserung hat ein Preisschild", function()
	local arcade = newArcade()
	local function count(list) local n = 0; for _ in list do n += 1 end; return n end
	eq(arcade.previews.arcade1, nil, "steht schon auf der Kaufplatte")
	assert(arcade.previews.arcade2 and arcade.previews.floor2 and not arcade.previews.hockey1)
	arcade.data.cash = 1e9
	for _, item in Config.Items do
		eq(arcade:buy(item.id), true, item.id)
		eq(arcade.previews[item.id], nil, "gekauft")
		for id in arcade.pads do eq(arcade.previews[id], nil, "doppeltes Schild") end
	end
	eq(count(arcade.previews), 0); eq(#arcade.previewFolder:GetChildren(), 0)
	local machine = arcade.stations.arcade1
	eq(machine.tag.Text, "⬆ Stufe 2: 60 $"); eq(machine.model:GetAttribute("VerbessernKosten"), 60)
	for _ = 1, 9 do arcade:upgrade("arcade1") end
	eq(machine.tag.Text, "★ Höchste Stufe ★")
end)

test("Kaufplatte: nur der Besitzer kauft durch Berühren", function()
	local arcade, player = newArcade()
	player.Character = Instance.new("Model")
	local foot, stranger = Instance.new("Part"), Instance.new("Part")
	foot.Parent = player.Character
	local plate = arcade.pads.arcade1:FindFirstChild("Platte")
	env.signal(plate, "Touched"):Fire(stranger)
	eq(arcade.data.owned.arcade1, nil)
	env.signal(plate, "Touched"):Fire(foot)
	eq(arcade.data.owned.arcade1, true)
end)

test("Verbessern: Preis, Höchststufe, fremde Spieler", function()
	local data = Tycoon.newData()
	data.owned.arcade1, data.cash = true, 1e9
	local arcade, player = newArcade(data)
	env.signal(arcade.stations.arcade1.prompt, "Triggered"):Fire({})
	eq(arcade:level("arcade1"), 1)
	env.signal(arcade.stations.arcade1.prompt, "Triggered"):Fire(player)
	eq(arcade:level("arcade1"), 2)
	for _ = 1, 20 do arcade:upgrade("arcade1") end
	eq(arcade:level("arcade1"), Config.MaxLevel)
	eq(arcade.stations.arcade1.prompt.Enabled, false)
end)

test("Gäste zahlen, Kasse läuft voll, Einsammeln leert sie", function()
	local data = Tycoon.newData()
	data.owned.arcade1 = true
	data.cash = 0
	data.quest = 11 -- Aufträge sollen hier nichts auszahlen
	local arcade, _, log = newArcade(data)
	local firstPay
	for i = 0, 4000 do
		arcade:step(i * 0.25, nil)
		if not firstPay and arcade.stations.arcade1.till > 0 then firstPay = i * 0.25 end
	end
	assert(firstPay < 20, "erstes Geld erst nach " .. firstPay)
	eq(arcade.stations.arcade1.till, 25 * Config.TillPlays)
	eq(arcade.data.cash, 0)
	arcade:step(1001, arcade.stations.arcade1.cf.Position)
	eq(arcade.data.cash, 25 * Config.TillPlays)
	eq(log.collected, 25 * Config.TillPlays)
end)

test("Volle Arcade: Plätze, Gäste und Geld bleiben eine Stunde lang stimmig", function()
	local arcade = newArcade(everything())
	arcade.data.cash = 0
	local estimate = Economy.incomePerSecond(arcade.data.owned, {}, 0)
	local most = 0
	for i = 0, 3600 * 4 do
		arcade:step(i * 0.25, nil)
		most = math.max(most, #arcade.guests)
		if i % 400 == 0 then
			local taken, seated, busy = 0, 0, 0
			for _, s in arcade.stations do
				busy += s.busy
				for _, t in s.seats do if t then taken += 1 end end
			end
			for _, g in arcade.guests do if g.station then seated += 1 end end
			eq(taken, seated, "belegte Plätze")
			assert(busy >= 0 and busy <= taken)
			eq(#arcade.guestFolder:GetChildren(), #arcade.guests)
		end
	end
	local real = (arcade:snapshot().cash) / 3600
	print(`      Anzeige {math.floor(estimate)} $/s, tatsächlich {math.floor(real)} $/s, höchstens {most} Gäste`)
	assert(math.abs(real / estimate - 1) < 0.25, "Anzeige weicht zu stark ab")
end)

test("Wege: Gäste laufen nur durch Tür und Gang", function()
	local arcade = newArcade(everything())
	for i = 0, 2400 do
		arcade:step(i * 0.25, nil)
		for _, guest in arcade.guests do
			local move = GuestPath.decode(guest.node:GetAttribute("Weg"))
			local p = arcade.cf:PointToObjectSpace((GuestPath.sample(move, i * 0.25)))
			if math.abs(p.Z) < 1.5 and math.abs(p.Y) < 8 then assert(math.abs(p.X) < 5, "läuft durch die Fassade") end
			assert(p.Y >= 0 and p.Y <= 49, "Höhe " .. p.Y)
			for _, s in arcade.stations do
				local d = s.cf:PointToObjectSpace(arcade.cf * p)
				local size = if #s.seats == 1 then Vector3.new(2, 0, 2) else Vector3.new(4.5, 0, 3.5)
				assert(math.abs(d.Y) > 8 or math.abs(d.X) > size.X or math.abs(d.Z) > size.Z, "läuft durch " .. s.id)
			end
		end
	end
end)

test("Kasse: Geld wartet dort, bis der Besitzer es abholt, einmal pro Besuch", function()
	local data = Tycoon.newData()
	data.owned.arcade1, data.owned.cashier, data.cash, data.quest = true, true, 0, 11
	local arcade, player, log = newArcade(data)
	local machine = arcade.stations.arcade1.cf.Position
	for i = 0, 400 do arcade:step(i * 0.25, machine) end
	eq(arcade.data.cash, 0, "nichts kommt von allein"); eq(log.collected, 0)
	local waiting = arcade.register
	assert(waiting > 0); eq(player.attributes.Kasse, waiting); eq(arcade.stations.arcade1.till, 0)
	eq(arcade:snapshot().cash, waiting, "wird mitgespeichert")
	local spot = arcade.cf * Config.RegisterSpot + Vector3.new(0, 3, 0)
	arcade:step(100.25, spot)
	eq(arcade.data.cash, waiting); eq(log.registers, 1)
	for i = 402, 800 do arcade:step(i * 0.25, spot) end
	eq(arcade.data.cash, waiting, "stehen bleiben bringt nichts"); assert(arcade.register > 0)
	arcade:step(201, nil)
	arcade:step(201.25, spot)
	eq(log.registers, 2); eq(arcade.register, 0)
end)

test("Kassierer kaufen: Geld aus den Geräten wandert an die Kasse", function()
	local data = Tycoon.newData()
	for _, id in { "arcade1", "arcade2", "arcade3", "arcade4" } do data.owned[id] = true end
	data.cash = 1000
	local arcade = newArcade(data)
	arcade.stations.arcade2.till = 75
	eq(arcade:buy("cashier"), true)
	eq(arcade.register, 75); eq(arcade.stations.arcade2.till, 0)
end)

test("Kleinigkeiten: viele, günstig, sofort nach dem ersten Automaten, nicht im Laufweg", function()
	local count, soon = 0, 0
	for _, item in Config.Items do
		if item.small then
			count += 1
			assert(item.price <= 250 and item.incomeBonus)
			if item.requires == "arcade1" then soon += item.price end
			if item.z < 0 and item.id ~= "lights" and item.id ~= "trash" then
				for _, lane in { -9, -18, -27, -36 } do assert(math.abs(item.z - lane) >= 4, item.id) end
			end
		end
	end
	eq(count, 20)
	assert(soon <= Config.StartCash - 50 + Config.Quests[1].reward, "die ersten fünf gehen sofort")
end)

test("Neueröffnung nur mit goldener Fassade und genug Geld", function()
	local arcade = newArcade(everything())
	eq(arcade:rebirth(), false)
	arcade.data.cash = Config.RebirthCost
	for i = 0, 200 do arcade:step(i * 0.25, nil) end
	eq(arcade:rebirth(), true)
	eq(arcade.data.cash, Config.StartCash); eq(arcade.data.rebirths, 1)
	eq(arcade.data.owned.arcade1, nil); eq(#arcade.guests, 0)
	assert(arcade.data.owned.car3 and arcade.data.owned.garage and arcade.car, "Autos bleiben")
	eq(arcade:rebirth(), false)
	eq(arcade:buy("arcade1"), true)
	eq(Economy.fee("arcade1", 1, arcade:factor()), 38)
end)

test("Autosperre vor jeder Tür hält nur die Autogruppe auf", function()
	local arcade = newArcade(everything())
	local gate = arcade.building:FindFirstChild("Autosperre")
	eq(gate.CollisionGroup, "Autosperre"); eq(gate.CanCollide, true)
	assert(gate.Size.X >= 14 and gate.Size.Y >= 10, "deckt die Tür ab")
	eq(arcade.car.root.CollisionGroup, "Autos")
	local place = arcade.cf:PointToObjectSpace(gate.CFrame.Position)
	assert(place.Z - gate.Size.Z / 2 >= 0 and place.Z < 5 and math.abs(place.X) < 0.1)
end)

test("Auto: bestes steht auf dem Parkplatz, Gästefahrt bringt Geld", function()
	local data = Tycoon.newData()
	data.owned.arcade1, data.owned.car = true, true
	local arcade, player = newArcade(data)
	eq(arcade.car.model:GetAttribute("Tempo"), Config.Cars.car.speed)
	eq(arcade.car.root.Anchored, true)
	data.owned.car2, data.owned.garage = true, true
	arcade:parkCar()
	eq(arcade.car.model:GetAttribute("Tempo"), Config.Cars.car2.speed)
	local place = arcade.cf:PointToObjectSpace(arcade.car.root.CFrame.Position)
	eq(math.round(place.X), Config.GarageX); eq(math.round(place.Z), Config.CarHome)
	assert(arcade.cf:VectorToObjectSpace(arcade.car.root.CFrame.LookVector).Z > 0.9, "Auto schaut zur Straße")

	player.Character = Instance.new("Model")
	local driver = Instance.new("Humanoid")
	driver.Parent = player.Character
	local car = { model = arcade.car.model, seat = { Occupant = nil }, root = { Position = Vector3.zero } }
	arcade.car = car
	arcade:step(100, nil)
	eq(arcade.marker, nil, "ohne Fahrer kein Auftrag")
	car.seat.Occupant = driver
	arcade:step(101, nil)
	assert(arcade.marker)
	car.root.Position = Config.stopPosition(1)
	arcade:step(102, nil)
	eq(arcade.data.rides, 0)
	local before = arcade.data.cash
	car.root.Position = arcade.cf * Vector3.new(Config.GarageX, 0, 24)
	arcade:step(103, nil)
	eq(arcade.data.rides, 1); eq(arcade.data.cash, before + Config.RideBase * 2, "Lohn mit Garage")
	arcade:step(104, nil)
	eq(arcade.marker, nil, "erst nach der Pause die nächste Fahrt")
	arcade:step(104 + Config.RideCooldown, nil)
	assert(arcade.marker)
end)

test("Aufträge: Lohn einmal, danach endlos", function()
	local arcade = newArcade()
	arcade:buy("arcade1")
	arcade:stepQuest()
	eq(arcade.data.quest, 2); eq(arcade.data.cash, 110)
	arcade:stepQuest()
	eq(arcade.data.quest, 2)
	local late = everything()
	late.quest, late.guests = #Config.Quests, 5000
	late.rebirths = 1
	local rich = newArcade(late)
	rich:stepQuest()
	local quest, value = rich:questProgress()
	eq(quest.kind, "guests"); eq(value, 0, "zählt ab jetzt")
	late.guests += 300
	rich:stepQuest()
	eq(rich:questProgress().kind, "upgrades")
end)

test("Tagesbonus: einmal pro Tag, Serie wächst und reißt", function()
	local data = Tycoon.newData()
	local arcade = newArcade(data)
	local day = 20000
	arcade.hooks.now = function() return day * 86400 + 5 end
	eq(arcade:dailyDay(), 0, "nicht gleich beim ersten Start")
	data.quest = 4
	for i = 1, 8 do
		eq(arcade:dailyDay(), (i - 1) % 7 + 1)
		eq(arcade:claimDaily(), true); eq(arcade:claimDaily(), false)
		day += 1
	end
	day += 1
	eq(arcade:dailyDay(), 1, "Tag verpasst")
end)

test("Goldene Minute", function()
	eq(Economy.rush(0), false); eq(Economy.rush(545), true); eq(Economy.rush(600), false)
end)

test("Lift: nur auf gebaute Etagen", function()
	local data = everything()
	data.owned.floor4 = nil
	local arcade, player = newArcade(data)
	local target
	player.Character = { PivotTo = function(_, cf) target = arcade.cf:PointToObjectSpace(cf.Position) end }
	arcade:lift(player, 4)
	eq(target, nil)
	arcade:lift(player, 3)
	assert(target.Y > 32 and target.Y < 38 and target.Z > -44)
end)

test("Welt mit 10 Grundstücken lässt sich bauen", function()
	eq(Config.PlotsPerSide * 2, 10)
	assert(Config.PlotSpacing > 70, "Grundstücke berühren sich")
	assert(World.build({ -84, 0, 84 }))
	local _, spawn = World.plot(CFrame.new(), 1)
	assert(spawn.CFrame.LookVector.Z < 0, "Blick zur Arcade")
end)

----------------------------------------------------------------------
local DataService = env.server("DataService")
local saved = {}
local broken = false
env.services.DataStoreService.GetDataStore = function()
	return {
		UpdateAsync = function(_, key, change)
			if broken then error("Dienst nicht erreichbar") end
			local result = change(saved[key])
			if result ~= nil then saved[key] = result end
		end,
	}
end
env.wait = function() end
local function here() return true end

test("Speichern und Laden", function()
	local first = DataService.load(1, here)
	eq(first.status, "ok"); eq(first.data.cash, Config.StartCash)
	local data = Tycoon.newData()
	data.cash, data.owned.arcade1, data.levels.arcade1, data.rebirths = 777, true, 3, 2
	eq(DataService.load(1, here).status, "locked", "zweite Sitzung")
	DataService.save(1, first.token, data, true)
	DataService.save(1, first.token, Tycoon.newData(), false) -- verspätetes Autospeichern
	local second = DataService.load(1, here)
	eq(second.status, "ok"); eq(second.data.cash, 777); eq(second.data.levels.arcade1, 3); eq(second.data.rebirths, 2)
end)

test("Abgestürzter Server blockiert nicht ewig, alter Server überschreibt nichts", function()
	local old = DataService.load(2, here)
	saved["2"].lock.time -= 1000
	local new = DataService.load(2, here)
	eq(new.status, "ok")
	local rich = Tycoon.newData(); rich.cash = 5
	DataService.save(2, old.token, rich, true)
	eq(saved["2"].lock.id, new.token)
end)

test("Ausfall: spielen ohne speichern", function()
	broken = true
	eq(DataService.load(3, here).status, "offline")
	broken = false
end)

test("Kaputte Spielstände werden bereinigt", function()
	local old = DataService.clean({ cash = 5, owned = { slot1 = true, slot8 = true, wheel = true }, levels = { slot8 = 4 } })
	assert(old.owned.arcade1 and old.owned.arcade8 and old.owned.space, "alter Spielstand"); eq(old.levels.arcade8, 4)
	local d = DataService.clean({ cash = 0 / 0, owned = { arcade1 = true, hack = true }, levels = { arcade1 = 999 }, rebirths = -4 })
	eq(d.cash, Config.StartCash); eq(d.owned.hack, nil); eq(d.levels.arcade1, Config.MaxLevel); eq(d.rebirths, 0)
	eq(DataService.clean({ cash = 0 }).cash, Config.StartCash, "nie festhängen")
end)

test("Offline-Einnahmen sind gedeckelt", function()
	local d = everything(); d.lastSeen = 1000
	eq(DataService.offline(d, 1000 + 1e7), DataService.offline(d, 1000 + Config.OfflineMaxSeconds))
	assert(DataService.offline(d, 1600) > 0); eq(DataService.offline(d, 500), 0)
	d.lastSeen = 0; eq(DataService.offline(d, 5000), 0)
end)

print(`\n{passed} bestanden, {failed} fehlgeschlagen`)
process.exit(if failed > 0 then 1 else 0)
