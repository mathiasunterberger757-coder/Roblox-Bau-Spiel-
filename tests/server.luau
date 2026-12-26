-- Startet das Server-Hauptskript mit nachgebauten Diensten: 11 Spieler treten bei,
-- einer geht und kommt wieder, dann fährt der Server herunter.
local env = require("./env")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = env.roblox
local Instance = roblox.Instance

local saved, kicked, sent = {}, {}, 0
env.wait = function() end
env.services.DataStoreService.GetDataStore = function()
	return { UpdateAsync = function(_, key, change)
		local result = change(saved[key])
		if result ~= nil then saved[key] = result end
	end }
end
roblox.implementProperty("RemoteEvent", "OnServerEvent", function(i) return env.signal(i, "OnServerEvent") end, function() end)
roblox.implementMethod("RemoteEvent", "FireClient", function() sent += 1 end)

local joined, left = env.newSignal(), env.newSignal()
env.services.Players = { PlayerAdded = joined, PlayerRemoving = left, GetPlayers = function() return {} end }
local storage = env.services.ReplicatedStorage
function storage.WaitForChild() return storage.Shared end
local clock = 0
env.services.Workspace = { GetServerTimeNow = function() return clock end }

local function newPlayer(id)
	local real = Instance.new("Folder")
	return setmetatable({ UserId = id, DisplayName = "S" .. id, Parent = true, Kick = function(_, why) kicked[id] = why end }, {
		__index = function(_, key)
			if key == "SetAttribute" or key == "GetAttribute" or key == "FindFirstChild" then
				return function(_, ...) return (real :: any)[key](real, ...) end
			end
			return if key == "real" then real else nil
		end,
	})
end

local close
local globals = {
	game = { JobId = "", GetService = function(_, n) return assert(env.services[n], n) end, BindToClose = function(_, f) close = f end },
	script = { Parent = { DataService = "DataService", World = "World", Tycoon = "Tycoon" } },
	require = function(what) return if type(what) == "string" then env.server(what) else env.shared(what.path:match("([^/]+)%.luau$")) end,
}
for key, value in roblox do globals[key] = value end
-- Schleifen warten im Test, bis sie weitergeschaltet werden
local waiting = {}
globals.task = {
	wait = function(seconds) table.insert(waiting, { coroutine.running(), seconds }) coroutine.yield() end,
	spawn = function(f, ...) local co = coroutine.create(f) assert(coroutine.resume(co, ...)) end,
}
local source = fs.readFile("src/server/Main.server.luau")
	:gsub("%.Parent = Workspace", ".Parent = nil")
	:gsub("stats%.Parent = player", "stats.Parent = player.real")
	:gsub("remotes%.Parent = ReplicatedStorage", "REMOTES = remotes")
-- vorab laden, weil Dateizugriffe in Lune die Koroutine anhalten
for _, name in { "Config", "Economy", "Format", "GuestPath", "Theme", "Figure" } do env.shared(name) end
for _, name in { "Kit", "World", "Building", "Stations", "SmallDecor", "Decor", "Car", "Tycoon", "DataService" } do env.server(name) end
local main = coroutine.create(luau.load(source, { debugName = "Main.server", environment = globals }))
assert(coroutine.resume(main))
local function advance(seconds)
	for _ = 1, seconds * 4 do
		clock += 0.25
		local list = waiting
		waiting = {}
		for _, entry in list do
			entry[2] -= 0.25
			if entry[2] > 0 then table.insert(waiting, entry) else assert(coroutine.resume(entry[1])) end
		end
	end
end

local players = {}
for id = 1, 11 do players[id] = newPlayer(id); joined:Fire(players[id]) end
for id = 1, 10 do assert(players[id]:GetAttribute("Bereit"), "Spieler " .. id .. " nicht bereit"); assert(not kicked[id]) end
assert(kicked[11], "elfter Spieler müsste abgewiesen werden")
local folder = env.workspace:FindFirstChild("Arcade_1")
players[1].Character = Instance.new("Model")
local foot = Instance.new("Part")
foot.Parent = players[1].Character
env.signal(folder:FindFirstChild("Kaufplatte", true):FindFirstChild("Platte"), "Touched"):Fire(foot)
assert(players[1]:GetAttribute("Geld") == 50 and sent > 0, "Kauf")
advance(70)
assert(saved["1"].data.owned.arcade1 and saved["1"].data.cash > 0, "Autospeichern")
assert(players[1]:FindFirstChild("leaderstats"):FindFirstChild("Geld").Value == "110 $", "Lohn des ersten Auftrags")

players[1].Parent = nil
left:Fire(players[1])
assert(saved["1"].lock == nil and not env.workspace:FindFirstChild("Arcade_1"), "Verlassen räumt auf")
local again = newPlayer(1)
joined:Fire(again)
assert(again:GetAttribute("Geld") > 0 and not kicked[1], "Wiederkommen")
assert(env.workspace:FindFirstChild("Arcade_1"):FindFirstChild("Geraet"))
globals.task.spawn(close)
for id = 1, 10 do assert(saved[tostring(id)].lock == nil, "Herunterfahren speichert " .. id) end
print("Server-Test bestanden")
process.exit(0)
