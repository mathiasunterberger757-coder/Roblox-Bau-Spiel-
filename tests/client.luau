-- Startet die Client-Module gegen eine echte, vom Servercode gebaute Arcade
-- und lässt sie ein paar Sekunden laufen. Fängt Tippfehler und falsche Eigenschaften.
local env = require("./env")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = env.roblox
local CFrame, Vector3, Instance = roblox.CFrame, roblox.Vector3, roblox.Instance
local Config = env.shared("Config")
local Tycoon = env.server("Tycoon")

local now = 0
local serverWorkspace = env.workspace
local changed = {}

-- Ereignisse und Methoden, die Lune nicht kennt
for class, names in {
	Instance = { "ChildAdded", "ChildRemoved", "DescendantAdded", "Destroying" },
	GuiButton = { "Activated" },
	GuiObject = { "MouseEnter", "MouseLeave" },
	Sound = { "Ended" },
} do
	for _, name in names do
		roblox.implementProperty(class, name, function(i) return env.signal(i, name) end, function() end)
	end
end
roblox.implementMethod("Instance", "GetAttributeChangedSignal", function(i, name)
	changed[i] = changed[i] or env.newSignal()
	return changed[i]
end)
roblox.implementMethod("Instance", "WaitForChild", function(i, name) return i:FindFirstChild(name) end)
roblox.implementMethod("Sound", "Play", function() end)
roblox.implementMethod("ParticleEmitter", "Emit", function() end)

local moved = 0
local frames = env.newSignal()
local camera = { ViewportSize = roblox.Vector2.new(1280, 720), CFrame = CFrame.new(0, 20, 0), GetPropertyChangedSignal = function() return env.newSignal() end }
local clientWorkspace = setmetatable({
	CurrentCamera = camera,
	ChildAdded = env.signal(serverWorkspace, "ChildAdded"),
	GetServerTimeNow = function() return now end,
	GetChildren = function() return serverWorkspace:GetChildren() end,
	FindFirstChild = function(_, name) return serverWorkspace:FindFirstChild(name) end,
	BulkMoveTo = function(_, parts, cframes)
		assert(#parts == #cframes)
		for i, part in parts do part.CFrame = cframes[i] end
		moved += #parts
	end,
}, {})

local playerGui = Instance.new("Folder")
local attributes = {}
local player = {
	UserId = 7, DisplayName = "Mathias",
	SetAttribute = function(_, k, v) attributes[k] = v end,
	GetAttribute = function(_, k) return attributes[k] end,
	WaitForChild = function() return playerGui end,
}
local remotes = {}
local function remote(name)
	remotes[name] = remotes[name] or { OnClientEvent = env.newSignal(), FireServer = function() end }
	return remotes[name]
end

env.services.Players = { LocalPlayer = player }
env.services.Workspace = clientWorkspace
env.services.RunService = { RenderStepped = frames }
env.services.SoundService = Instance.new("Folder")
env.services.TweenService = {
	Create = function(_, target, _, goal)
		for key in goal do local _ = target[key] end -- Eigenschaft muss existieren
		return { Completed = env.newSignal(), Play = function() end }
	end,
}
local storage = env.services.ReplicatedStorage
function storage.WaitForChild(_, name)
	if name == "Shared" then return storage.Shared end
	return { WaitForChild = function(_, n) return remote(n) end }
end

-- Arcade mit allem, eine Minute vorgespult
local data = Tycoon.newData()
for _, item in Config.Items do if item.id ~= "gold" then data.owned[item.id] = true end end
data.cash = 5e6
local arcade = Tycoon.new(player, CFrame.new(0, 0, -48), data, { notify = function() end, collected = function() end, now = os.time })
for _ = 1, 240 do now += 0.25; arcade:step(now, nil) end

local modules = {}
local function load(name)
	if modules[name] then return modules[name] end
	local globals = {
		game = { GetService = function(_, s) return assert(env.services[s], s) end },
		script = { Parent = { WaitForChild = function(_, n) return n end } },
		require = function(what) return if type(what) == "string" then load(what) else env.shared(what.path:match("([^/]+)%.luau$")) end,
		task = { wait = function() end, spawn = function(f, ...) f(...) end, delay = function(_, f) f() end },
	}
	for key, value in roblox do globals[key] = value end
	globals.TweenInfo = { new = function() return {} end }
	-- Workspace ist hier eine Tabelle, deshalb landet, was dort hängt, im echten Ordner
	local source = fs.readFile("src/client/" .. name .. ".luau"):gsub("%.Parent = Workspace", ".Parent = SERVER")
	globals.SERVER = serverWorkspace
	modules[name] = luau.load(source, { debugName = name, environment = globals })() or true
	return modules[name]
end

load("Main.client")
for _ = 1, 120 do
	now += 1 / 30
	arcade:step(now, nil)
	frames:Fire(1 / 30)
end
remote("Meldung").OnClientEvent:Fire("kauf", "Test")
remote("Eingesammelt").OnClientEvent:Fire(Vector3.new(0, 5, 0), 1234)
assert(moved > 1000, "Gäste bewegen sich nicht")
local hud = playerGui:FindFirstChild("ArcadeHud")
assert(hud and #hud:GetDescendants() > 20, "HUD fehlt")
local texts = {}
for _, d in hud:GetDescendants() do
	if d:IsA("TextLabel") or d:IsA("TextButton") then table.insert(texts, d.Text) end
end
print("HUD: " .. table.concat(texts, " / "))
print("Client-Test bestanden")

-- Szene für eine Vorschau schreiben: lune run tests/client.luau scene.json
if process.args[1] then
	local out = {}
	local function dump(root)
		for _, p in root:GetDescendants() do
			local mesh = p:FindFirstChildOfClass("SpecialMesh")
			if p:IsA("BasePart") and (p.Transparency or 0) < 1 then
				local shape = if p:IsA("WedgePart") then "Wedge" elseif p:IsA("Part") then p.Shape.Name else "Block"
				table.insert(out, { cf = { p.CFrame:GetComponents() }, s = { p.Size.X, p.Size.Y, p.Size.Z }, c = "#" .. p.Color:ToHex(), sh = if mesh then "Ball" else shape, n = p.Material.Name == "Neon", t = p.Transparency })
			end
		end
	end
	local World = env.server("World")
	dump(World.build({ -216, -108, 0, 108, 216 }))
	local stages = { [1] = { 2 }, [2] = { 16 }, [4] = { 27 }, [5] = { #Config.Items } }
	for i = 1, 10 do
		local x = ((i - 1) % 5 - 2) * 108
		local cf = CFrame.new(x, 0, if i <= 5 then -48 else 48) * CFrame.Angles(0, if i <= 5 then 0 else math.pi, 0)
		dump((World.plot(cf, i)))
		if stages[i] then
			local d = Tycoon.newData()
			for k = 1, stages[i][1] do d.owned[Config.Items[k].id] = true end
			Tycoon.new({ UserId = 100 + i, DisplayName = "P" .. i, SetAttribute = function() end }, cf, d, { notify = function() end, collected = function() end, now = os.time })
		end
	end
	dump(serverWorkspace)
	fs.writeFile(process.args[1], require("@lune/serde").encode("json", out))
	print(#out .. " Teile")
end
process.exit(0)
