-- Spielt eine echte Runde: Server und ein Client laufen zusammen, dazu weitere Spieler.
-- lune run tests/game.luau [ordner]  schreibt zusätzlich Vorschaudaten (Welt und Fenster).
local env = require("./env")
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local V3 = env.roblox.Vector3
local out = process.args[1]
env.preload()
local Config = env.shared("Config")

env.start("src/server/Main.server.luau", "Server")
local me = env.join(1, "Mathias")
local anna = env.join(2, "Anna")
env.services.Players.LocalPlayer = me
if process.args[2] == "en" then me.LocaleId = "en-us" end
assert(me:GetAttribute("Bereit"), "nicht bereit")
env.shared("Text").setLocale(me.LocaleId)
for _, name in { "Ui", "Icons", "Music", "Hud", "Windows", "Reveal", "Yards", "Belt" } do env.client(name) end
env.watchChildren(env.workspace:FindFirstChild("Band"))
env.start("src/client/Main.client.luau", "Client")
local function run(seconds)
	env.advance(seconds, 1 / 10, function(dt)
		env.replicate()
		env.services.RunService.RenderStepped:Fire(dt)
	end)
end
run(1)
local function farmFolder(p)
	for _, f in env.workspace:FindFirstChild("Hoefe"):GetChildren() do if f:GetAttribute("Owner") == p.UserId then return f end end
	error("kein Hof")
end
local mine, hers = farmFolder(me), farmFolder(anna)
local myCf = Config.plotAt(mine:GetAttribute("Nr"))
local function go(p, at) p.Character.PrimaryPart.CFrame = env.roblox.CFrame.new(at) end
local action = env.services.ReplicatedStorage:FindFirstChild("Remotes"):FindFirstChild("Action")
local function act(p, ...) env.signal(action, "OnServerEvent"):Fire(p, ...) end

-- setzen, ausbrüten, knacken
go(me, myCf:PointToWorldSpace(Config.nestAt(1)))
act(me, "sit", mine:GetAttribute("Nr"), 1)
assert(me.Character:FindFirstChildOfClass("Humanoid").SeatPart, "sitzt nicht")
run(9)
assert(mine:FindFirstChild("N1"):GetAttribute("Left") <= 0, "Ei müsste durch das Sitzen fertig sein")
act(me, "crack", 1)
run(0.5)
assert(mine:FindFirstChild("S1"):GetAttribute("C"), "Kreatur steht nicht")
assert(not me.Character:FindFirstChildOfClass("Humanoid").Sit, "nach dem Knacken aufstehen")
env.sit(nil, me.Character:FindFirstChildOfClass("Humanoid"))
run(20)
assert(mine:GetAttribute("Bank") > 0, "keine Münzen im Sparschwein")
go(me, myCf:PointToWorldSpace(Config.PiggyAt))
run(1)
assert(mine:GetAttribute("Coins") > 30, "Abholen klappt nicht")

-- vom Band kaufen; aus der Ferne geht es nicht
local band = env.workspace:FindFirstChild("Band")
local function eggNear(p, tier)
	for _, egg in band:GetChildren() do
		local x = -Config.BeltLength / 2 + (env.clock - egg:GetAttribute("T")) * Config.BeltSpeed
		if egg:GetAttribute("Egg") == tier and x > -140 and x < 140 then go(p, V3.new(x, 1, 10)) return egg end
	end
	return nil
end
local egg = assert(eggNear(me, 1), "kein Wiesen-Ei auf dem Band")
local before = mine:GetAttribute("Coins")
go(me, V3.new(0, 0, 500))
act(me, "buy", egg.Name)
run(0.3)
assert(not mine:FindFirstChild("N1"):GetAttribute("Egg"), "Kauf aus der Ferne")
eggNear(me, 1)
act(me, "buy", egg.Name)
act(me, "buy", egg.Name)
run(0.3)
assert(mine:FindFirstChild("N1"):GetAttribute("Egg") == 1, "Kauf klappt nicht")
assert(mine:GetAttribute("Coins") == before - 15 + 20 or mine:GetAttribute("Coins") > before - 15, "falscher Preis")
-- Unsinn vom Client darf nichts kaputt machen
for _, junk in { { "buy", 5 }, { "crack", "x" }, { "crack", 99 }, { "sit", 99, 1 }, { "sit", 1, 0 / 0 }, { "upgrade", "nix" }, { "sell", {} }, { "gift", -1 }, { "gift", 1.5 }, { "tradeAsk", 1 }, { "nix" }, { 5 } } do act(me, table.unpack(junk)) end
run(9)

-- Platten kaufen
local function pads() go(me, myCf:PointToWorldSpace(V3.new(Config.Decor[1].x, 1, Config.Decor[1].z))) end
pads()
run(1)
assert(mine:GetAttribute("Decor") >= 1, "Blumenkasten nicht gekauft")

-- Anna hilft mit
go(me, V3.new(0, 0, 500))
go(anna, myCf:PointToWorldSpace(Config.nestAt(1)))
run(0.5)
assert(mine:FindFirstChild("N1"):GetAttribute("Rate") == 2 or mine:FindFirstChild("N1"):GetAttribute("Left") <= 0, "Anna wärmt nicht mit")

-- Tausch
run(6)
local annaCf = Config.plotAt(hers:GetAttribute("Nr"))
go(anna, annaCf:PointToWorldSpace(Config.nestAt(1)))
run(8)
act(anna, "crack", 1)
run(0.5)
local function lastState(id) for i = #env.inbox, 1, -1 do local m = env.inbox[i] if m[1] == "State" and m[2] == id then return m[3] end end error("kein Stand") end
local myItem, herItem = lastState(1).items[1], lastState(2).items[1]
local myC, herC = myItem.c, herItem.c
act(me, "tradeAsk", 2)
act(anna, "tradeYes", 1)
act(me, "tradeOffer", myItem.u)
act(anna, "tradeOffer", herItem.u)
act(me, "tradeReady")
act(anna, "tradeReady")
act(me, "tradeOffer", myItem.u) -- im letzten Moment herausgenommen: Bestätigungen weg
run(6)
assert(#lastState(2).items == 1 and lastState(2).items[1].c == herC, "Betrug im letzten Moment möglich")
act(me, "tradeOffer", myItem.u)
act(me, "tradeReady")
act(anna, "tradeReady")
act(me, "sell", myItem.u) -- während des Tauschs gesperrt
run(6)
assert(lastState(2).items[#lastState(2).items].c == myC, "Tausch nicht angekommen")
assert(env.store["2"].data.items[1].c == myC, "Tausch nicht sofort gespeichert")

-- Verlassen speichert und räumt auf, Wiederkommen lädt
env.leave(anna)
run(1)
assert(not hers:GetAttribute("Owner") and env.store["2"].lock == nil, "Verlassen")
env.clock += 3600
local again = env.join(2, "Anna")
run(1)
assert(farmFolder(again) and not env.kicked[2], "Wiederkommen")
assert(#lastState(2).items == 1, "Kreaturen nach dem Laden")
for id = 3, 8 do env.join(id, "Spieler" .. id) end
env.join(9, "Neunter")
assert(env.kicked[9], "der neunte müsste abgewiesen werden")
run(2)
assert(env.moved > 100, "nichts bewegt sich")

---------------------------------------------------------------- Vorschau

local function dumpGui(node)
	local r = { class = node.ClassName, kids = {} }
	local function u2(v) return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset } end
	if node:IsA("GuiObject") then
		r.pos, r.size = u2(node.Position), u2(node.Size)
		r.ax, r.ay = node.AnchorPoint.X, node.AnchorPoint.Y
		r.bg, r.bt, r.rot, r.vis = "#" .. node.BackgroundColor3:ToHex(), node.BackgroundTransparency, node.Rotation, node.Visible
		r.order, r.z = node.LayoutOrder, node.ZIndex
		if node:IsA("TextLabel") or node:IsA("TextButton") then
			r.text, r.ts, r.tc, r.scaled, r.align = node.Text, node.TextSize, "#" .. node.TextColor3:ToHex(), node.TextScaled, node.TextXAlignment.Name
		end
		if node:IsA("ScrollingFrame") then r.clip = true end
		if node:IsA("ViewportFrame") then
			r.model = env.dump(node, {})
			return r
		end
	elseif node:IsA("UICorner") then r.radius = { node.CornerRadius.Scale, node.CornerRadius.Offset }
	elseif node:IsA("UIStroke") then r.th, r.color, r.border = node.Thickness, "#" .. node.Color:ToHex(), node.ApplyStrokeMode.Name == "Border"
	elseif node:IsA("UIGradient") then
		r.stops, r.rotation, r.alpha = {}, node.Rotation, {}
		for _, k in node.Color.Keypoints do table.insert(r.stops, { k.Time, "#" .. k.Value:ToHex() }) end
	elseif node:IsA("UITextSizeConstraint") then r.max = node.MaxTextSize
	elseif node:IsA("UIScale") then r.scale = node.Scale end
	for _, child in node:GetChildren() do table.insert(r.kids, dumpGui(child)) end
	return r
end

if out then
	local gui = me:FindFirstChildOfClass("PlayerGui"):FindFirstChild("Spiel")
	-- reicher Stand für die Fenster
	local Farm = env.server("Farm")
	local data = Farm.newData()
	for i, id in Config.CreatureOrder do
		if i <= 27 and i % 9 ~= 0 then
			data.index[id] = 40 - i
			for k = 1, if i < 12 then 3 else 1 do table.insert(data.items, { u = data.nextU, c = id, s = if i % 7 == 0 then 1 else 0, m = if i % 8 == 0 then "gold" elseif i % 11 == 0 then "rainbow" else nil }) data.nextU += 1 end
		end
	end
	data.stands, data.nestCount, data.decor, data.up, data.quest, data.coins, data.rebirths = 16, 5, 13, { warmth = 5, luck = 4, income = 7, speed = 3, basket = 2 }, 12, 8450000, 1
	data.nests = { ["1"] = { e = 3, left = 20 }, ["2"] = { e = 5, left = 90 }, ["3"] = { e = 4, left = 0 }, ["4"] = { e = 6, left = 300 }, ["5"] = { e = 7, left = 500 } }
	data.lastSeen = 1700000000 + math.floor(env.clock)
	env.leave(me)
	run(0.5)
	env.store["1"] = { data = data }
	local fresh = env.join(1, "Mathias")
	fresh.Parent = me.Parent
	run(0.2)
	local function snap(name) fs.writeFile(out .. "/" .. name .. ".json", serde.encode("json", dumpGui(gui))) end
	-- der Client hört auf den alten Spieler, der neue Stand gilt für denselben Platz
	env.services.Players.LocalPlayer = fresh
	local remotes = env.services.ReplicatedStorage:FindFirstChild("Remotes")
	env.signal(remotes:FindFirstChild("State"), "OnClientEvent"):Fire(lastState(1))
	act(fresh, "best")
	run(4)
	snap("hud")
	local Windows = env.client("Windows")
	for _, name in { "items", "book", "upgrades", "gifts", "trade", "rebirth" } do
		Windows.open(name)
		run(0.3)
		snap(name)
	end
	Windows.close()
	act(again, "tradeAsk", 1)
	run(0.2)
	act(fresh, "tradeYes", 2)
	for i = 3, 5 do act(fresh, "tradeOffer", lastState(1).items[i * 3].u) end
	act(again, "tradeOffer", lastState(2).items[1].u)
	act(again, "tradeReady")
	run(0.3)
	snap("deal")
	act(fresh, "tradeCancel")
	run(3)
	env.client("Reveal").add({ c = "imperatore", m = "rainbow", s = 0, new = true })
	snap("reveal")
	fs.writeFile(out .. "/world.json", serde.encode("json", env.dump(env.workspace, {})))
	print("Hof", mine.Name, tostring(Config.plotAt(farmFolder(fresh):GetAttribute("Nr")).Position))
end
-- Herunterfahren sichert alle
env.task.spawn(env.close)
run(1)
for id = 1, 8 do assert(env.store[tostring(id)] and env.store[tostring(id)].lock == nil, "Herunterfahren " .. id) end
assert(#env.warnings == 0, "Warnung: " .. tostring(env.warnings[1]))
print("Spieltest bestanden")
process.exit(0)
