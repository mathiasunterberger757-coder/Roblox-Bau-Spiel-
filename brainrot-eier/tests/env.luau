-- Führt Server und Client außerhalb von Studio aus. Instanzen, Eigenschaften und Enums
-- kommen aus Lunes Roblox-Bibliothek; Ereignisse, Zeit und Dienste sind nachgebaut.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Instance = roblox.Instance

local env = { roblox = roblox, services = {}, clock = 0, warnings = {} }

---------------------------------------------------------------- Zeit

local waiting = {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then error(tostring(err) .. "\n" .. debug.traceback(co), 0) end
end
env.task = {
	wait = function(seconds)
		table.insert(waiting, { at = env.clock + math.max(seconds or 0, 1 / 60), co = coroutine.running() })
		return coroutine.yield()
	end,
	spawn = function(f, ...) local co = coroutine.create(f) resume(co, ...) return co end,
	delay = function(seconds, f, ...)
		table.insert(waiting, { at = env.clock + seconds, co = coroutine.create(f), args = { ... } })
	end,
}
function env.task.defer(f, ...) env.task.delay(0, f, ...) end
function env.advance(seconds, step, each)
	step = step or 1 / 30
	local target = env.clock + seconds
	while env.clock < target - 1e-9 do
		env.clock += step
		local due = {}
		for i = #waiting, 1, -1 do
			if waiting[i].at <= env.clock then table.insert(due, 1, table.remove(waiting, i)) end
		end
		for _, entry in due do resume(entry.co, table.unpack(entry.args or {})) end
		if each then each(step) end
	end
end

---------------------------------------------------------------- Ereignisse

function env.newSignal()
	local signal = { list = {} }
	function signal:Connect(f)
		self.list[f] = true
		return { Disconnect = function() self.list[f] = nil end }
	end
	function signal:Fire(...)
		for f in table.clone(self.list) do env.task.spawn(f, ...) end
	end
	return signal
end
local signals = {}
function env.signal(instance, name)
	signals[instance] = signals[instance] or {}
	signals[instance][name] = signals[instance][name] or env.newSignal()
	return signals[instance][name]
end
for class, names in {
	GuiButton = { "Activated" }, GuiObject = { "MouseEnter", "MouseLeave" }, Sound = { "Ended" }, ProximityPrompt = { "Triggered" },
	RemoteEvent = { "OnServerEvent", "OnClientEvent" }, Player = { "CharacterAdded" }, Instance = { "ChildAdded", "ChildRemoved" },
} do
	for _, name in names do
		roblox.implementProperty(class, name, function(i) return env.signal(i, name) end, function() end)
	end
end
local function method(class, name, f) roblox.implementMethod(class, name, f) end
-- Attribute und Kinder werden je Schritt verglichen, weil Lune Änderungen nicht meldet
local watched, folders = {}, {}
method("Instance", "GetAttributeChangedSignal", function(i, name)
	watched[i] = watched[i] or {}
	if not watched[i][name] then watched[i][name] = { value = i:GetAttribute(name) } end
	return env.signal(i, "@" .. name)
end)
method("Instance", "GetPropertyChangedSignal", function(i, name)
	if name == "Text" then watched[i] = watched[i] or {} watched[i]["." .. name] = { value = i[name] } end
	return env.signal(i, "." .. name)
end)
function env.watchChildren(folder) folders[folder] = {} for _, c in folder:GetChildren() do folders[folder][c] = c.Name end end
function env.replicate()
	for instance, names in watched do
		for name, entry in names do
			local value
			if name:sub(1, 1) == "." then value = instance[name:sub(2)] else value = instance:GetAttribute(name) end
			if value ~= entry.value then
				entry.value = value
				env.signal(instance, if name:sub(1, 1) == "." then name else "@" .. name):Fire()
			end
		end
	end
	for folder, known in folders do
		local now = {}
		for _, c in folder:GetChildren() do
			now[c] = c.Name
			if not known[c] then env.signal(folder, "ChildAdded"):Fire(c) end
		end
		for c, name in known do if not now[c] then env.signal(folder, "ChildRemoved"):Fire({ Name = name }) end end
		folders[folder] = now
	end
end
method("Instance", "WaitForChild", function(i, name) return (assert(i:FindFirstChild(name), name .. " fehlt in " .. i.Name)) end)
for class, methods in { Sound = { "Play" } } do for _, name in methods do method(class, name, function() end) end end
method("Model", "PivotTo", function(model, target)
	local pivot = if model.PrimaryPart then model.PrimaryPart.CFrame else model:FindFirstChildWhichIsA("BasePart").CFrame
	local delta = target * pivot:Inverse()
	for _, p in model:GetDescendants() do if p:IsA("BasePart") then p.CFrame = delta * p.CFrame end end
end)
method("Seat", "Sit", function(seat, humanoid) env.sit(seat, humanoid) end)
local function extra(class, name, default)
	local values = {}
	roblox.implementProperty(class, name, function(i) local v = values[i] return if v == nil then default else v end, function(i, v) values[i] = v end)
end
extra("Seat", "Occupant", nil)
extra("Humanoid", "SeatPart", nil)
extra("Humanoid", "Sit", false)
extra("Player", "Character", nil)
extra("Player", "UserId", 0)
extra("Player", "DisplayName", "")
extra("Player", "RespawnLocation", nil)
extra("BasePart", "AssemblyLinearVelocity", nil)
extra("BasePart", "AssemblyAngularVelocity", nil)
extra("ViewportFrame", "CurrentCamera", nil)
extra("ScrollingFrame", "CanvasPosition", roblox.Vector2.new(0, 0))
function env.sit(seat, humanoid)
	if humanoid.SeatPart then humanoid.SeatPart.Occupant = nil end
	humanoid.SeatPart, humanoid.Sit = seat, seat ~= nil
	if seat then seat.Occupant = humanoid end
end

---------------------------------------------------------------- Dienste

env.workspace = Instance.new("Model")
env.workspace.Name = "Workspace"
env.camera = { ViewportSize = roblox.Vector2.new(1280, 720), CFrame = roblox.CFrame.new(0, 20, 40), GetPropertyChangedSignal = function() return env.newSignal() end, WorldToViewportPoint = function() return roblox.Vector3.new(600, 300, 10) end }
extra("Model", "Kamera", env.camera)
method("Model", "GetServerTimeNow", function() return env.clock end)
env.moved = 0
method("Model", "BulkMoveTo", function(_, parts, cframes)
	assert(#parts == #cframes, "BulkMoveTo")
	for i, part in parts do part.CFrame = cframes[i] end
	env.moved += #parts
end)
env.services.Workspace = env.workspace
for _, name in { "Lighting", "SoundService" } do env.services[name] = Instance.new("Folder") end
env.services.TweenService = { Create = function(_, target, _, goal)
	for key, value in goal do local _ = target[key] target[key] = value end -- springt sofort ans Ziel
	return { Play = function() end }
end }
env.services.RunService = { RenderStepped = env.newSignal() }
env.services.SocialService = { PromptGameInvite = function() end }
env.services.HttpService = { n = 0, GenerateGUID = function(self) self.n += 1 return "guid" .. self.n end }
env.store, env.ranks = {}, {}
env.services.DataStoreService = {
	GetDataStore = function() return { UpdateAsync = function(_, key, change)
		local result = change(env.store[key])
		if result ~= nil then env.store[key] = result end
	end } end,
	GetOrderedDataStore = function() return {
		SetAsync = function(_, key, value) env.ranks[key] = value end,
		GetSortedAsync = function() return { GetCurrentPage = function()
			local list = {}
			for key, value in env.ranks do table.insert(list, { key = key, value = value }) end
			table.sort(list, function(a, b) return a.value > b.value end)
			return list
		end } end,
	} end,
}
local list = {}
env.services.Players = {
	PlayerAdded = env.newSignal(), PlayerRemoving = env.newSignal(),
	GetPlayers = function() return table.clone(list) end,
	GetPlayerByUserId = function(_, id) for _, p in list do if p.UserId == id then return p end end return nil end,
	GetNameFromUserIdAsync = function(_, id) return "Spieler" .. id end,
}
env.kicked = {}
method("Player", "Kick", function(p, why) env.kicked[p.UserId] = why end)
method("Player", "IsFriendsWithAsync", function() return true end)
env.inbox = {}
method("RemoteEvent", "FireClient", function(r, player, ...)
	table.insert(env.inbox, { r.Name, player.UserId, ... })
	if env.services.Players.LocalPlayer == player then env.signal(r, "OnClientEvent"):Fire(...) end
end)
method("RemoteEvent", "FireAllClients", function(r, ...) env.signal(r, "OnClientEvent"):Fire(...) end)
method("RemoteEvent", "FireServer", function(r, ...) env.signal(r, "OnServerEvent"):Fire(env.services.Players.LocalPlayer, ...) end)

local playersFolder = Instance.new("Folder")
function env.join(id, name)
	local p = Instance.new("Player")
	p.LocaleId = "de-de"
	p.Name, p.UserId, p.DisplayName, p.Parent = name, id, name, playersFolder
	Instance.new("PlayerGui").Parent = p
	local character = Instance.new("Model")
	local body = Instance.new("Part")
	body.Name = "HumanoidRootPart"
	body.Parent = character
	local attachment = Instance.new("Attachment")
	attachment.Name = "RootAttachment"
	attachment.Parent = body
	character.PrimaryPart = body
	local humanoid = Instance.new("Humanoid")
	humanoid.Health, humanoid.Sit = 100, false
	humanoid.Parent = character
	character.Parent = env.workspace
	p.Character = character
	table.insert(list, p)
	env.services.Players.PlayerAdded:Fire(p)
	return p
end
function env.leave(p)
	table.remove(list, table.find(list, p))
	env.services.Players.PlayerRemoving:Fire(p)
	p.Parent = nil
end

---------------------------------------------------------------- Module

local FOLDERS = { Shared = "src/shared/", Server = "src/server/", Client = "src/client/" }
local cache = {}
function env.scope(folder)
	local function ref(_, name) return { path = FOLDERS[folder] .. name .. ".luau", folder = folder } end
	return setmetatable({ WaitForChild = ref }, { __index = ref })
end
local storage = Instance.new("Folder")
extra("Folder", "Shared", env.scope("Shared"))
env.services.ReplicatedStorage = storage
method("Folder", "WaitForChild", function(i, name) return if i == storage and name == "Shared" then env.scope("Shared") else (assert(i:FindFirstChild(name), name .. " fehlt")) end)

local fakeRandom = { new = function(seed)
	local state = seed or 12345
	local r = {}
	function r:NextNumber(a, b)
		state = (state * 48271) % 2147483647
		local v = state / 2147483647
		return if a then a + v * (b - a) else v
	end
	return r
end }

function env.compile(path, folder)
	local globals = {
		game = { JobId = "test", GetService = function(_, name) return assert(env.services[name], "Dienst fehlt: " .. name) end, BindToClose = function(_, f) env.close = f end },
		script = { Parent = env.scope(folder) },
		require = env.load,
		Random = fakeRandom,
		warn = function(...) table.insert(env.warnings, tostring((select(2, ...)))) end,
		os = { time = function() return 1700000000 + math.floor(env.clock) end, clock = function() return env.clock end },
		TweenInfo = { new = function(t) return { Time = t } end },
		task = env.task,
	}
	for key, value in roblox do globals[key] = value end
	return luau.load((fs.readFile(path):gsub("Workspace%.CurrentCamera", "Workspace.Kamera")), { debugName = path, environment = globals })
end
function env.run(path, folder) return env.compile(path, folder)() end
function env.load(module)
	if cache[module.path] == nil then
		cache[module.path] = env.run(module.path, module.folder) or true
	end
	return cache[module.path]
end
function env.shared(name) return env.load(env.scope("Shared")[name]) end
function env.server(name) return env.load(env.scope("Server")[name]) end
function env.client(name) return env.load(env.scope("Client")[name]) end
-- vorab laden, weil Dateizugriffe in Lune die Koroutine anhalten
function env.preload()
	for _, name in { "Text", "Config", "Economy", "Format", "Build", "Creatures", "Eggs", "Props" } do env.shared(name) end
	for _, name in { "World", "Farm", "DataService", "Trade" } do env.server(name) end
end
-- Hauptskripte laufen als Koroutine, damit ihre Schleifen warten können
function env.start(path, folder)
	local chunk = env.compile(path, folder)
	return env.task.spawn(chunk)
end

---------------------------------------------------------------- Vorschau

function env.dump(root, out, at)
	at = at or roblox.CFrame.new()
	for _, p in root:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local weld = p:FindFirstChildOfClass("Weld")
			local cf = at * (if weld and weld.Part0 then weld.Part0.CFrame * weld.C0 else p.CFrame)
			local shape = if p:FindFirstChildOfClass("SpecialMesh") then "Ball" elseif p:IsA("WedgePart") then "Wedge" elseif p:IsA("Part") then p.Shape.Name else "Block"
			table.insert(out, { cf = { cf:GetComponents() }, s = { p.Size.X, p.Size.Y, p.Size.Z }, c = "#" .. p.Color:ToHex(), sh = shape, m = p.Material.Name, t = p.Transparency })
		end
	end
	return out
end
return env
