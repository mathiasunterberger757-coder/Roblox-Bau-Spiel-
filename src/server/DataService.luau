--!strict
-- Spielstände. Eine Sitzungssperre verhindert, dass zwei Server denselben Stand
-- überschreiben. Klappt das Laden nicht, wird in dieser Sitzung auch nicht gespeichert.
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local Economy = require(game:GetService("ReplicatedStorage").Shared.Economy)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Tycoon = require(script.Parent.Tycoon)

local DataService = {}

local LOCK_SECONDS = 180 -- älter = der andere Server ist abgestürzt
local LOAD_TRIES = 8
local LOAD_WAIT = 4

export type LoadResult = {
	status: "ok" | "locked" | "offline",
	data: Tycoon.Data,
	token: string, -- gehört genau zu dieser Sitzung und wird beim Speichern geprüft
}

-- Kennungen aus der ersten Fassung des Spiels, damit alte Spielstände weiter gelten
local OLD_IDS: { [string]: string } = {
	hockey1 = "roulette1", hockey2 = "roulette2", dance1 = "dice1", dance2 = "dice2",
	racing1 = "blackjack1", racing2 = "blackjack2", pinball1 = "poker1", pinball2 = "poker2",
	retro1 = "goldslot1", retro2 = "goldslot2", vr = "baccarat", space = "wheel",
}
for i = 1, 8 do
	OLD_IDS["arcade" .. i] = "slot" .. i
end

local store: DataStore? = nil

local function getStore(): DataStore?
	if not store then
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore("CasinoTycoon_v1")
		end)
		if ok then
			store = result
		end
	end
	return store
end

local function number(value: any, fallback: number): number
	-- value == value filtert NaN
	return if type(value) == "number" and value == value and value >= 0 and value < math.huge then value else fallback
end

-- Unbekannte oder kaputte Werte fallen raus, statt das Spiel zu stören
function DataService.clean(raw: any): Tycoon.Data
	local data = Tycoon.newData()
	if type(raw) ~= "table" then
		return data
	end
	data.cash = math.floor(number(raw.cash, data.cash))
	data.rebirths = math.floor(number(raw.rebirths, 0))
	data.lastSeen = number(raw.lastSeen, 0)
	data.quest = math.max(1, math.floor(number(raw.quest, 1)))
	for _, key in { "questBase", "guests", "rides", "upgrades", "dailyDay", "dailyStreak" } do
		(data :: any)[key] = math.floor(number(raw[key], 0))
	end
	for _, item in Config.Items do
		local old = OLD_IDS[item.id] or item.id
		if type(raw.owned) == "table" and (raw.owned[item.id] == true or raw.owned[old] == true) then
			data.owned[item.id] = true
		end
		local level = type(raw.levels) == "table" and (raw.levels[item.id] or raw.levels[old])
		if item.kind == "station" and level then
			data.levels[item.id] = math.clamp(math.floor(number(level, 1)), 1, Config.MaxLevel)
		end
	end
	-- wer keinen Automaten besitzt, muss sich immer den ersten Automaten leisten können
	if not data.owned.arcade1 then
		data.cash = math.max(data.cash, Config.StartCash)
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
	return { status = status, data = Tycoon.newData(), token = token }
end

function DataService.save(userId: number, token: string, data: Tycoon.Data?, release: boolean): boolean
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
				return {
					data = data or old.data,
					lock = if release then nil else { id = token, time = os.time() },
				}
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

function DataService.offline(data: Tycoon.Data, now: number): number
	if data.lastSeen <= 0 then
		return 0
	end
	return Economy.offlineIncome(data.owned, data.levels, data.rebirths, now - data.lastSeen)
end

return DataService
