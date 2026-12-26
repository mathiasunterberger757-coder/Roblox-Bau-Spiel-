--!strict
-- Spielstände mit Sitzungssperre, damit zwei Server nie denselben Stand überschreiben.
-- Klappt das Laden nicht, wird in dieser Sitzung auch nicht gespeichert.
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Farm = require(script.Parent.Farm)

local DataService = {}

local STORE = "BrueteBrainrot_v1"
local LOCK_SECONDS = 180 -- älter = der andere Server ist abgestürzt
local LOAD_TRIES = 8
local LOAD_WAIT = 4

export type LoadResult = { status: "ok" | "locked" | "offline", data: Farm.Data, token: string }

local store: DataStore? = nil
local function getStore(): DataStore?
	if not store then
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(STORE)
		end)
		if ok then
			store = result
		end
	end
	return store
end

local function number(value: any, fallback: number, max: number?): number
	-- value == value filtert NaN
	return if type(value) == "number" and value == value and value >= 0 and value < math.huge then math.min(value, max or value) else fallback
end

local function whole(value: any, fallback: number, max: number?): number
	return math.floor(number(value, fallback, max))
end

-- Unbekannte oder kaputte Werte fallen raus, statt das Spiel zu stören
function DataService.clean(raw: any): Farm.Data
	local data = Farm.newData()
	if type(raw) ~= "table" then
		return data
	end
	data.coins = whole(raw.coins, data.coins)
	data.stands = math.max(Config.StartStands, whole(raw.stands, 0, Config.StartStands + #Config.StandPrices))
	data.nestCount = math.max(Config.StartNests, whole(raw.nestCount, 0, Config.StartNests + #Config.NestPrices))
	data.decor = whole(raw.decor, 0, #Config.Decor)
	data.quest = math.max(1, whole(raw.quest, 1, #Config.Quests + 1))
	for _, key in { "questBase", "rebirths", "lastSeen", "dailyDay", "streak" } do
		(data :: any)[key] = whole(raw[key], 0)
	end
	for _, u in Config.Upgrades do
		local level = type(raw.up) == "table" and whole(raw.up[u.id], 0, u.max) or 0
		if level > 0 then
			data.up[u.id] = level
		end
	end
	if type(raw.stats) == "table" then
		for key, value in raw.stats do
			if type(key) == "string" then
				data.stats[key] = number(value, 0)
			end
		end
	end
	if type(raw.index) == "table" then
		for id in Config.Creatures do
			local n = whole(raw.index[id], 0)
			if n > 0 then
				data.index[id] = n
			end
		end
	end
	if type(raw.nests) == "table" then
		data.nests = {}
		for i = 1, data.nestCount do
			local nest = raw.nests[tostring(i)]
			if type(nest) == "table" and type(nest.e) == "number" and Config.Eggs[nest.e] then
				data.nests[tostring(i)] = { e = nest.e, left = number(nest.left, 0, math.max(Config.Eggs[nest.e].time, Config.StartEggTime)) }
			end
		end
	end
	if type(raw.basket) == "table" then
		for _, e in raw.basket do
			if type(e) == "number" and Config.Eggs[e] then
				table.insert(data.basket, e)
			end
		end
	end
	if type(raw.items) == "table" then
		local used = {}
		for _, item in raw.items do
			if type(item) == "table" and Config.Creatures[item.c] and #data.items < Config.MaxItems then
				local p: number? = whole(item.p, 0)
				if p == 0 or (p :: number) > data.stands or used[p] then
					p = nil
				else
					used[p] = true
				end
				table.insert(data.items, {
					u = data.nextU, c = item.c, m = if Config.Mutations[item.m] then item.m else nil,
					s = whole(item.s, 0, Config.MaxStars), p = p, l = if item.l == true then true else nil,
				})
				data.nextU += 1
			end
		end
	end
	-- niemand bleibt ohne Kreatur, ohne Ei und ohne Geld stecken
	if #data.items == 0 and next(data.nests) == nil and #data.basket == 0 then
		data.coins = math.max(data.coins, Config.Eggs[1].price)
	end
	return data
end

function DataService.load(userId: number, stillHere: () -> boolean): LoadResult
	local token = HttpService:GenerateGUID(false)
	local status: "locked" | "offline" = "offline"
	local ds = getStore()
	for try = 1, if ds then LOAD_TRIES else 0 do
		local locked = false
		local loaded: any = nil
		local ok, err = pcall(function()
			(ds :: any):UpdateAsync(tostring(userId), function(old: any)
				local lock = old and old.lock
				locked = lock ~= nil and lock.id ~= token and os.time() - lock.time < LOCK_SECONDS
				if locked then
					return nil
				end
				loaded = old and old.data
				return { data = loaded, lock = { id = token, time = os.time() } }
			end)
		end)
		if ok and not locked then
			return { status = "ok", data = DataService.clean(loaded), token = token }
		end
		status = if locked then "locked" else "offline"
		if not ok then
			warn("Spielstand laden fehlgeschlagen:", err)
		end
		if not stillHere() then
			break
		end
		if try < LOAD_TRIES then
			task.wait(LOAD_WAIT)
		end
	end
	return { status = status, data = Farm.newData(), token = token }
end

function DataService.save(userId: number, token: string, data: Farm.Data?, release: boolean): boolean
	local ds = getStore()
	if not ds then
		return false
	end
	for try = 1, 3 do
		local ok, err = pcall(function()
			ds:UpdateAsync(tostring(userId), function(old: any)
				if not old or not old.lock or old.lock.id ~= token then
					return nil -- Sperre schon gelöst oder von einem anderen Server übernommen
				end
				return { data = data or old.data, lock = if release then nil else { id = token, time = os.time() } }
			end)
		end)
		if ok then
			return true
		end
		warn("Spielstand speichern fehlgeschlagen:", err)
		if try < 3 then
			task.wait(1)
		end
	end
	return false
end

-- Weltrangliste: meiste ausgebrütete Eier
local board: OrderedDataStore? = nil
function DataService.rank(userId: number?, hatched: number?): { { id: number, n: number } }
	local list = {}
	local ok, err = pcall(function()
		board = board or DataStoreService:GetOrderedDataStore(STORE .. "_Top")
		if userId and hatched and userId > 0 then
			(board :: any):SetAsync(tostring(userId), math.floor(hatched))
		else
			for _, entry in (board :: any):GetSortedAsync(false, 10):GetCurrentPage() do
				table.insert(list, { id = tonumber(entry.key) or 0, n = entry.value })
			end
		end
	end)
	if not ok then
		warn("Rangliste nicht erreichbar:", err)
	end
	return list
end

return DataService
