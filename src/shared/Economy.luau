--!strict
-- Reine Rechenlogik ohne Roblox-Objekte, damit sie außerhalb von Studio testbar ist.
local Config = require(script.Parent.Config)

export type Owned = { [string]: boolean }
export type Levels = { [string]: number }

local Economy = {}

local byId: { [string]: Config.Item } = {}
for _, item in Config.Items do
	byId[item.id] = item
end

function Economy.item(id: string): Config.Item?
	return byId[id]
end

function Economy.isAvailable(owned: Owned, id: string): boolean
	local item = byId[id]
	if not item or owned[id] then
		return false
	end
	return item.requires == nil or owned[item.requires] == true
end

function Economy.available(owned: Owned): { Config.Item }
	local list = {}
	for _, item in Config.Items do
		if Economy.isAvailable(owned, item.id) then
			table.insert(list, item)
		end
	end
	return list
end

function Economy.floorCount(owned: Owned): number
	local count = 1
	for _, item in Config.Items do
		if item.kind == "floor" and owned[item.id] then
			count += 1
		end
	end
	return count
end

function Economy.levelFactor(level: number): number
	return 1 + 0.5 * (level - 1)
end

-- Preis, um von `level` auf `level + 1` zu kommen; nil bei Höchststufe
function Economy.upgradeCost(id: string, level: number): number?
	local item = byId[id]
	if not item or item.kind ~= "station" or level >= Config.MaxLevel then
		return nil
	end
	local base = math.max(item.price, 100)
	return math.floor(base * 0.6 * 1.55 ^ (level - 1) / 10 + 0.5) * 10
end

function Economy.incomeFactor(owned: Owned, rebirths: number): number
	local bonus = 1
	for _, item in Config.Items do
		if item.incomeBonus and owned[item.id] then
			bonus += item.incomeBonus
		end
	end
	return bonus * (1 + Config.RebirthBonus * rebirths)
end

-- Was ein normaler Gast pro Runde bezahlt. Immer ein fester Betrag, nie Zufall.
function Economy.fee(id: string, level: number, factor: number): number
	local item = byId[id]
	local station = Config.Stations[(item :: any).station]
	return math.floor(station.fee * Economy.levelFactor(level) * factor + 0.5)
end

function Economy.tillCap(id: string, level: number, factor: number): number
	local station = Config.Stations[(byId[id] :: any).station]
	return Economy.fee(id, level, factor) * Config.TillPlays * #station.seats
end

function Economy.guestInterval(owned: Owned): number
	local interval = Config.GuestBaseInterval
	for _, item in Config.Items do
		if item.guestFactor and owned[item.id] then
			interval *= item.guestFactor
		end
	end
	return interval
end

-- Geschätzte Einnahmen pro Sekunde, für Anzeige und Offline-Einnahmen
function Economy.incomePerSecond(owned: Owned, levels: Levels, rebirths: number): number
	local factor = Economy.incomeFactor(owned, rebirths)
	local demand, income = 0, 0
	for _, item in Config.Items do
		if item.kind == "station" and owned[item.id] then
			local station = Config.Stations[item.station :: string]
			local plays = #station.seats / (station.playTime + 11)
			demand += plays
			income += plays * Economy.fee(item.id, levels[item.id] or 1, factor)
		end
	end
	if demand == 0 then
		return 0
	end
	local supply = Config.GuestStops / Economy.guestInterval(owned)
	local vip = if owned.vip then 1 + (Config.VipFactor - 1) / Config.VipEvery else 1
	return income * math.min(1, supply / demand) * vip
end

function Economy.offlineIncome(owned: Owned, levels: Levels, rebirths: number, seconds: number): number
	local counted = math.clamp(seconds, 0, Config.OfflineMaxSeconds)
	return math.floor(Economy.incomePerSecond(owned, levels, rebirths) * counted * Config.OfflineShare)
end

-- Zahlen Gäste gerade doppelt? Gibt auch die Sekunden bis zum Ende oder bis zur nächsten Runde zurück.
function Economy.rush(now: number): (boolean, number)
	local t = now % Config.RushEvery
	local start = Config.RushEvery - Config.RushSeconds
	if t >= start then
		return true, Config.RushEvery - t
	end
	return false, start - t
end

function Economy.dailyReward(day: number, perMinute: number): number
	local reward = Config.Daily[math.clamp(day, 1, #Config.Daily)]
	return math.floor(math.max(reward.cash, reward.minutes * perMinute))
end

-- Auftrag Nummer `index`; true = Endlos-Auftrag, der ab dem Start neu zählt
function Economy.quest(index: number): (Config.Quest, boolean)
	local quest = Config.Quests[index]
	if quest then
		return quest, false
	end
	return Config.QuestLoop[(index - #Config.Quests - 1) % #Config.QuestLoop + 1], true
end

function Economy.rideReward(owned: Owned, perMinute: number): number
	local reward = math.max(Config.RideBase, perMinute * Config.RideMinutes)
	return math.floor(if owned.garage then reward * 2 else reward)
end

function Economy.rebirthCost(rebirths: number): number
	return Config.RebirthCost * 2 ^ rebirths
end

function Economy.canRebirth(owned: Owned, cash: number, rebirths: number): boolean
	return owned.gold == true and cash >= Economy.rebirthCost(rebirths)
end

return Economy
