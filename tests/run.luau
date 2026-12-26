local env = require("./env")
local process = require("@lune/process")
local roblox = env.roblox
local CFrame, Vector3, Instance = roblox.CFrame, roblox.Vector3, roblox.Instance

local Config = env.shared("Config")
local Economy = env.shared("Economy")
local Format = env.shared("Format")
local GuestPath = env.shared("GuestPath")
local Models = env.server("Models")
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
local function newCasino(data, cf)
	nextId += 1
	local player = { UserId = nextId, DisplayName = "Test", attributes = {}, Character = nil }
	function player:SetAttribute(name, value) self.attributes[name] = value end
	local log = { notes = {}, collected = 0 }
	local casino = Tycoon.new(player, cf or CFrame.new(84, 0, 48) * CFrame.Angles(0, math.pi, 0), data or Tycoon.newData(), {
		notify = function(kind, text) table.insert(log.notes, { kind, text }) end,
		collected = function(_, amount) log.collected += amount end,
		now = function() return 1000 end,
	})
	return casino, player, log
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
	eq(Economy.available({})[1].price, Config.StartCash)
end)

test("Nichts überlappt und alles steht im richtigen Saal", function()
	local halls, taken = 1, {}
	for _, item in Config.Items do
		if item.kind == "hall" then halls += 1 end
		if item.kind == "station" then
			assert(-item.z + 4 <= Economy.hallDepth(halls), item.id .. " steckt in der Rückwand")
			for _, other in taken do
				assert(math.abs(other.x - item.x) > 8 or math.abs(other.z - item.z) >= 8, item.id .. " überlappt " .. other.id)
			end
			table.insert(taken, item)
		end
	end
end)

test("Weg kodieren, dekodieren, ablaufen", function()
	local points = { Vector3.new(0, 0, 0), Vector3.new(10, 0, 0), Vector3.new(10, 0, -20) }
	local move = GuestPath.decode(GuestPath.encode(100, 10, Vector3.new(1, 2, 3), points))
	eq(GuestPath.duration(points, 10), 3)
	local p, _, walking = GuestPath.sample(move, 102)
	eq(p, Vector3.new(10, 0, -10)); eq(walking, true)
	p, _, walking = GuestPath.sample(move, 200)
	eq(p, Vector3.new(10, 0, -20)); eq(walking, false)
end)

test("Kaufen zieht Geld ab, baut auf und lehnt Unerlaubtes ab", function()
	local casino = newCasino()
	eq(casino:buy("slot2"), false, "Vorgänger fehlt")
	eq(casino:buy("quatsch"), false)
	eq(casino:buy("slot1"), true)
	eq(casino.data.cash, 0)
	eq(casino:buy("slot1"), false, "doppelt")
	eq(casino:buy("slot2"), false, "kein Geld")
	assert(casino.stations.slot1)
end)

test("Kaufplatte: nur der Besitzer kauft durch Berühren", function()
	local casino, player = newCasino()
	player.Character = Instance.new("Model")
	local foot, stranger = Instance.new("Part"), Instance.new("Part")
	foot.Parent = player.Character
	local plate = casino.pads.slot1:FindFirstChild("Platte")
	env.signal(plate, "Touched"):Fire(stranger)
	eq(casino.data.owned.slot1, nil)
	env.signal(plate, "Touched"):Fire(foot)
	eq(casino.data.owned.slot1, true)
end)

test("Verbessern: Preis, Höchststufe, fremde Spieler", function()
	local data = Tycoon.newData()
	data.owned.slot1, data.cash = true, 1e9
	local casino, player = newCasino(data)
	env.signal(casino.stations.slot1.prompt, "Triggered"):Fire({})
	eq(casino:level("slot1"), 1)
	env.signal(casino.stations.slot1.prompt, "Triggered"):Fire(player)
	eq(casino:level("slot1"), 2)
	for _ = 1, 20 do casino:upgrade("slot1") end
	eq(casino:level("slot1"), Config.MaxLevel)
	eq(casino.stations.slot1.prompt.Enabled, false)
end)

test("Gäste zahlen, Kasse läuft voll, Einsammeln leert sie", function()
	local data = Tycoon.newData()
	data.owned.slot1 = true
	data.cash = 0
	local casino, _, log = newCasino(data)
	local firstPay
	for i = 0, 4000 do
		casino:step(i * 0.25, nil)
		if not firstPay and casino.stations.slot1.till > 0 then firstPay = i * 0.25 end
	end
	assert(firstPay < 20, "erstes Geld erst nach " .. firstPay)
	eq(casino.stations.slot1.till, 20 * Config.TillPlays)
	eq(casino.data.cash, 0)
	casino:step(1001, casino.stations.slot1.cf.Position)
	eq(casino.data.cash, 20 * Config.TillPlays)
	eq(log.collected, 20 * Config.TillPlays)
end)

test("Volles Casino: Plätze, Gäste und Geld bleiben eine Stunde lang stimmig", function()
	local casino = newCasino(everything())
	casino.data.cash = 0
	local estimate = Economy.incomePerSecond(casino.data.owned, {}, 0)
	local most = 0
	for i = 0, 3600 * 4 do
		casino:step(i * 0.25, nil)
		most = math.max(most, #casino.guests)
		if i % 400 == 0 then
			local taken, seated, busy = 0, 0, 0
			for _, s in casino.stations do
				busy += s.busy
				for _, t in s.seats do if t then taken += 1 end end
			end
			for _, g in casino.guests do if g.station then seated += 1 end end
			eq(taken, seated, "belegte Plätze")
			assert(busy >= 0 and busy <= taken)
			eq(#casino.guestFolder:GetChildren(), #casino.guests)
		end
	end
	local real = (casino:snapshot().cash) / 3600
	print(`      Anzeige {math.floor(estimate)} $/s, tatsächlich {math.floor(real)} $/s, höchstens {most} Gäste`)
	assert(math.abs(real / estimate - 1) < 0.25, "Anzeige weicht zu stark ab")
end)

test("Wege: Gäste laufen nur durch Tür und Gang", function()
	local casino = newCasino(everything())
	for i = 0, 2400 do
		casino:step(i * 0.25, nil)
		for _, guest in casino.guests do
			local move = GuestPath.decode(guest.node:GetAttribute("Weg"))
			local p = casino.cf:PointToObjectSpace((GuestPath.sample(move, i * 0.25)))
			if math.abs(p.Z) < 1.5 then assert(math.abs(p.X) < 5, "läuft durch die Fassade") end
			for _, s in casino.stations do
				local d = s.cf:PointToObjectSpace(casino.cf * p)
				local size = if s.item.station == "slot" then Vector3.new(2, 0, 1.5) else Vector3.new(7, 0, 4.5)
				assert(math.abs(d.X) > size.X or math.abs(d.Z) > size.Z, "läuft durch " .. s.id)
			end
		end
	end
end)

test("Kassierer sammelt allein ein", function()
	local data = Tycoon.newData()
	data.owned.slot1, data.owned.cashier, data.cash = true, true, 0
	local casino = newCasino(data)
	for i = 0, 400 do casino:step(i * 0.25, nil) end
	assert(casino.data.cash > 0)
end)

test("Neueröffnung nur mit goldener Fassade und genug Geld", function()
	local casino = newCasino(everything())
	eq(casino:rebirth(), false)
	casino.data.cash = Config.RebirthCost
	for i = 0, 200 do casino:step(i * 0.25, nil) end
	eq(casino:rebirth(), true)
	eq(casino.data.cash, Config.StartCash); eq(casino.data.rebirths, 1)
	eq(next(casino.data.owned), nil); eq(#casino.guests, 0)
	eq(casino:rebirth(), false)
	eq(casino:buy("slot1"), true)
	eq(Economy.fee("slot1", 1, casino:factor()), 30)
end)

test("Welt mit 10 Grundstücken lässt sich bauen", function()
	eq(Config.PlotsPerSide * 2, 10)
	assert(Config.PlotSpacing > 70, "Grundstücke berühren sich")
	assert(Models.world({ -84, 0, 84 }))
	local _, spawn = Models.plotBase(CFrame.new(), 1)
	assert(spawn.CFrame.LookVector.Z < 0, "Blick zum Casino")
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
	data.cash, data.owned.slot1, data.levels.slot1, data.rebirths = 777, true, 3, 2
	eq(DataService.load(1, here).status, "locked", "zweite Sitzung")
	DataService.save(1, first.token, data, true)
	DataService.save(1, first.token, Tycoon.newData(), false) -- verspätetes Autospeichern
	local second = DataService.load(1, here)
	eq(second.status, "ok"); eq(second.data.cash, 777); eq(second.data.levels.slot1, 3); eq(second.data.rebirths, 2)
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
	local d = DataService.clean({ cash = 0 / 0, owned = { slot1 = true, hack = true }, levels = { slot1 = 999 }, rebirths = -4 })
	eq(d.cash, Config.StartCash); eq(d.owned.hack, nil); eq(d.levels.slot1, Config.MaxLevel); eq(d.rebirths, 0)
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
