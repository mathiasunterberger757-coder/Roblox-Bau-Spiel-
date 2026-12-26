-- Lädt die Spielmodule außerhalb von Studio. Instanzen, Eigenschaften und Enums
-- kommen aus Lunes Roblox-Bibliothek, Ereignisse und Dienste sind nachgebaut.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local env = {}
local signals = {}

local function newSignal()
	local signal = { list = {} }
	function signal:Connect(callback)
		self.list[callback] = true
		return { Disconnect = function() self.list[callback] = nil end }
	end
	function signal:Fire(...)
		for callback in table.clone(self.list) do
			callback(...)
		end
	end
	return signal
end
env.newSignal = newSignal

function env.signal(instance, name)
	signals[instance] = signals[instance] or {}
	signals[instance][name] = signals[instance][name] or newSignal()
	return signals[instance][name]
end

roblox.implementMethod("Instance", "GetPropertyChangedSignal", function(instance, name)
	return env.signal(instance, name)
end)

for class, names in {
	BasePart = { "Touched" },
	ProximityPrompt = { "Triggered" },
} do
	for _, name in names do
		roblox.implementProperty(class, name, function(instance)
			return env.signal(instance, name)
		end, function() end)
	end
end

env.workspace = roblox.Instance.new("Folder")
env.services = {
	ReplicatedStorage = { Shared = {} },
	DataStoreService = {},
	PhysicsService = { RegisterCollisionGroup = function() end, CollisionGroupSetCollidable = function() end },
	HttpService = {
		n = 0,
		GenerateGUID = function(self)
			self.n += 1
			return "guid" .. self.n
		end,
	},
}
env.wait = function(seconds)
	task.wait(seconds)
end

local cache = {}
local folders = { Shared = "src/shared/", Server = "src/server/" }
local handles = {}
local function handle(folder, name)
	local key = folder .. name
	handles[key] = handles[key] or { path = folders[folder] .. name .. ".luau", folder = folder }
	return handles[key]
end
for folder, target in { Shared = env.services.ReplicatedStorage.Shared } do
	setmetatable(target, { __index = function(_, name) return handle(folder, name) end })
end

local function load(module)
	if cache[module.path] then
		return cache[module.path]
	end
	local globals = {
		game = { JobId = "", GetService = function(_, name) return env.services[name] end },
		workspace = env.workspace,
		script = { Parent = setmetatable({}, { __index = function(_, name) return handle(module.folder, name) end }) },
		require = load,
		warn = function() end,
		task = setmetatable({ wait = function(s) env.wait(s) end }, { __index = task }),
	}
	for name, value in roblox do
		globals[name] = value
	end
	local chunk = luau.load(fs.readFile(module.path), { debugName = module.path, environment = globals })
	cache[module.path] = chunk()
	return cache[module.path]
end

function env.shared(name) return load(handle("Shared", name)) end
function env.server(name) return load(handle("Server", name)) end
env.roblox = roblox
return env
