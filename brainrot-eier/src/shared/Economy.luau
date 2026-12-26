--!strict
-- Reine Rechenregeln, ohne Roblox-Dienste. Server und Anzeige benutzen dieselben.
local Config = require(script.Parent.Config)
local Economy = {}

export type Item = { u: number, c: string, m: string?, s: number, p: number?, l: boolean? }

function Economy.itemIncome(item: Item): number
	local base = Config.Creatures[item.c].income
	local mutation = item.m and Config.Mutations[item.m]
	return base * (if mutation then mutation.factor else 1) * Config.StarFactor ^ item.s
end

function Economy.sellValue(item: Item): number
	return math.floor(Economy.itemIncome(item) * 25)
end

function Economy.luck(level: number, rebirths: number): number
	return level * Config.LuckPerLevel + rebirths * Config.RebirthLuck
end

-- Chancen der fünf Kreaturen eines Eis, Summe 1
function Economy.odds(luck: number): { number }
	local weights, sum = {}, 0
	for slot, chance in Config.SlotChance do
		weights[slot] = chance * (1 + luck) ^ ((slot - 1) / 2)
		sum += weights[slot]
	end
	for slot in weights do
		weights[slot] /= sum
	end
	return weights
end

function Economy.mutationChance(id: string, event: string?): number
	local chance = Config.Mutations[id].chance
	if event == "gold" and id == "gold" then
		return chance * 5
	elseif event == "rainbow" and id ~= "gold" then
		return chance * 6
	end
	return chance
end

function Economy.pickSlot(luck: number, roll: number): number
	for slot, chance in Economy.odds(luck) do
		roll -= chance
		if roll < 0 then
			return slot
		end
	end
	return 1
end

function Economy.pickMutation(event: string?, roll: number): string?
	for _, id in Config.MutationOrder do
		roll -= Economy.mutationChance(id, event)
		if roll < 0 then
			return id
		end
	end
	return nil
end

function Economy.upgradePrice(id: string, level: number): number?
	local u = Config.UpgradeById[id]
	if not u or level >= u.max then
		return nil
	end
	return math.floor(u.price * u.growth ^ level)
end

function Economy.standPrice(stands: number): number?
	return Config.StandPrices[stands - Config.StartStands + 1]
end

function Economy.nestPrice(nests: number): number?
	return Config.NestPrices[nests - Config.StartNests + 1]
end

function Economy.rebirthPrice(rebirths: number): number
	return Config.RebirthPrice * Config.RebirthGrowth ^ rebirths
end

-- Brüttempo ohne Zuschläge durch Spieler
function Economy.baseRate(level: number, event: string?): number
	return (1 + level * Config.WarmthPerLevel) * (if event == "heat" then 2 else 1)
end

function Economy.rate(level: number, event: string?, near: number, sitting: boolean): number
	return Economy.baseRate(level, event) * (1 + math.min(near, Config.MaxNear) * Config.NearBonus + (if sitting then Config.SitBonus else 0))
end

function Economy.sets(index: { [string]: any }): number
	local sets = 0
	for _, egg in Config.Eggs do
		local all = true
		for _, id in egg.creatures do
			all = all and index[id] ~= nil
		end
		if all then
			sets += 1
		end
	end
	return sets
end

function Economy.multiplier(decor: number, level: number, sets: number, friends: number, rebirths: number): number
	return (1 + decor * Config.DecorBonus + level * Config.IncomePerLevel + sets * Config.SetBonus + friends * Config.FriendBonus) * (1 + rebirths * Config.RebirthBonus)
end

return Economy
