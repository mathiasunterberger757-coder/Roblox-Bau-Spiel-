--!strict
-- Ein Hof: Nester, Kreaturen, Münzen, Käufe, Aufgaben. Kennt keine Roblox-Dienste.
-- Was andere sehen, steht als Attribut im Ordner des Hofs, gebaut wird es beim Spieler.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)

local Farm = {}
Farm.__index = Farm

export type Item = Economy.Item
export type Nest = { e: number, left: number }
export type Data = {
	coins: number, items: { Item }, nextU: number, nests: { [string]: Nest }, basket: { number },
	stands: number, nestCount: number, up: { [string]: number }, decor: number,
	index: { [string]: number }, rebirths: number, stats: { [string]: number },
	quest: number, questBase: number, lastSeen: number, dailyDay: number, streak: number,
}
export type Person = { player: any, pos: Vector3, seat: any }
export type Hooks = {
	toast: (kind: string, args: { [string]: any }?) -> (),
	hatched: (info: { [string]: any }) -> (),
	announce: (info: { [string]: any }) -> (),
	dirty: () -> (),
	friends: () -> number,
	random: () -> number,
}
export type Farm = typeof(setmetatable({} :: {
	player: any, folder: Instance, cf: CFrame, data: Data, hooks: Hooks,
	bank: number, income: number, played: number, gifts: { [number]: boolean }, seats: { any },
	nestFolders: { Instance }, standFolders: { Instance }, padWait: number, shown: number, eggCount: number,
}, Farm))

local PAD_RADIUS = 3.2
local PIGGY_RADIUS = 5.5

function Farm.newData(): Data
	return {
		coins = Config.StartCoins, items = {}, nextU = 1, nests = { ["1"] = { e = 1, left = Config.StartEggTime } }, basket = {},
		stands = Config.StartStands, nestCount = Config.StartNests, up = {}, decor = 0, index = {}, rebirths = 0, stats = {},
		quest = 1, questBase = 0, lastSeen = 0, dailyDay = 0, streak = 0,
	}
end

function Farm.new(player: any, folder: Instance, cf: CFrame, data: Data, hooks: Hooks): Farm
	local self = setmetatable({
		player = player, folder = folder, cf = cf, data = data, hooks = hooks,
		bank = 0, income = 0, played = 0, gifts = {}, seats = {}, nestFolders = {}, standFolders = {}, padWait = 0, shown = 0, eggCount = 0,
	}, Farm)
	for i = 1, #Config.NestPrices + Config.StartNests do
		self.nestFolders[i] = folder:FindFirstChild("N" .. i) :: Instance
		self.seats[i] = folder:FindFirstChild("Sitz" .. i)
	end
	for i = 1, #Config.StandPrices + Config.StartStands do
		self.standFolders[i] = folder:FindFirstChild("S" .. i) :: Instance
	end
	self:refresh()
	for i = 1, #self.nestFolders do
		self:showNest(i, 0, 1)
	end
	folder:SetAttribute("OwnerName", player.DisplayName)
	folder:SetAttribute("Owner", player.UserId)
	return self
end

---------------------------------------------------------------- Anzeige für alle

function Farm.refresh(self: Farm)
	local data = self.data
	local sum = 0
	local shown: { [number]: Item } = {}
	for _, item in data.items do
		if item.p then
			shown[item.p] = item
			sum += Economy.itemIncome(item)
		end
	end
	for i, folder in self.standFolders do
		local item = shown[i]
		folder:SetAttribute("M", item and item.m)
		folder:SetAttribute("Stars", item and item.s)
		folder:SetAttribute("C", item and item.c)
	end
	self.income = sum * Economy.multiplier(data.decor, data.up.income or 0, Economy.sets(data.index), self.hooks.friends(), data.rebirths)
	local f = self.folder
	f:SetAttribute("Income", self.income)
	f:SetAttribute("Stands", data.stands)
	f:SetAttribute("Nests", data.nestCount)
	f:SetAttribute("Decor", data.decor)
	f:SetAttribute("Rebirths", data.rebirths)
	f:SetAttribute("Found", self:have("found"))
	f:SetAttribute("Coins", math.floor(data.coins))
	self.hooks.dirty()
end

function Farm.showNest(self: Farm, i: number, now: number, rate: number)
	local folder = self.nestFolders[i]
	local nest = self.data.nests[tostring(i)]
	folder:SetAttribute("Left", if nest then nest.left else nil)
	folder:SetAttribute("Rate", if nest then rate else nil)
	folder:SetAttribute("T", if nest then now else nil)
	folder:SetAttribute("Egg", if nest then nest.e else nil)
	local seat = self.seats[i]
	if seat then
		seat.Disabled = nest == nil
		if not nest and seat.Occupant then
			seat.Occupant.Sit = false
		end
	end
end

---------------------------------------------------------------- Aufgaben und Zähler

function Farm.count(self: Farm, stat: string, n: number)
	self.data.stats[stat] = (self.data.stats[stat] or 0) + n
end

function Farm.have(self: Farm, key: string): number
	local data = self.data
	if key == "found" then
		local n = 0
		for _ in data.index do
			n += 1
		end
		return n
	elseif key == "nests" then
		return data.nestCount
	end
	return (data :: any)[key]
end

function Farm.questProgress(self: Farm): number
	local quest = Config.Quests[self.data.quest]
	if not quest then
		return 0
	end
	local value = if quest.stat then (self.data.stats[quest.stat] or 0) - self.data.questBase else self:have(quest.have :: string)
	return math.clamp(math.floor(value), 0, quest.n)
end

function Farm.checkQuest(self: Farm)
	local data = self.data
	local quest = Config.Quests[data.quest]
	if not quest then
		return
	end
	local progress = self:questProgress()
	if self.folder:GetAttribute("QuestDone") ~= progress then
		self.folder:SetAttribute("QuestDone", progress)
	end
	if progress >= quest.n then
		local reward = math.floor(math.max(quest.reward, self.income * 45))
		data.coins += reward
		data.quest += 1
		local nextQuest = Config.Quests[data.quest]
		data.questBase = if nextQuest and nextQuest.stat then data.stats[nextQuest.stat] or 0 else 0
		self.folder:SetAttribute("QuestDone", self:questProgress())
		self.hooks.toast("quest", { n = reward })
		self:refresh()
	end
end

---------------------------------------------------------------- Kreaturen

function Farm.find(self: Farm, u: any): (Item?, number?)
	for i, item in self.data.items do
		if item.u == u then
			return item, i
		end
	end
	return nil, nil
end

local function weakest(items: { Item }, standing: boolean): (Item?, number?)
	local best: Item?, at: number? = nil, nil
	for i, item in items do
		if (item.p ~= nil) == standing and (standing or not item.l) and (not best or Economy.itemIncome(item) < Economy.itemIncome(best)) then
			best, at = item, i
		end
	end
	return best, at
end

function Farm.freeStand(self: Farm): number?
	local used = {}
	for _, item in self.data.items do
		if item.p then
			used[item.p] = true
		end
	end
	for i = 1, self.data.stands do
		if not used[i] then
			return i
		end
	end
	return nil
end

-- stellt die Kreatur gleich auf, wenn Platz ist oder sie besser als die schwächste ist
function Farm.addItem(self: Farm, c: string, m: string?, s: number): Item
	local data = self.data
	if #data.items >= Config.MaxItems then
		local item, at = weakest(data.items, false)
		if item and at then
			data.coins += Economy.sellValue(item)
			table.remove(data.items, at)
			self.hooks.toast("full", { n = Economy.sellValue(item) })
		end
	end
	local item: Item = { u = data.nextU, c = c, m = m, s = s }
	data.nextU += 1
	local free = self:freeStand()
	if free then
		item.p = free
	else
		local weak = weakest(data.items, true)
		if weak and Economy.itemIncome(weak) < Economy.itemIncome(item) then
			item.p = weak.p
			weak.p = nil
		end
	end
	table.insert(data.items, item)
	return item
end

function Farm.equipBest(self: Farm)
	local order = table.clone(self.data.items)
	table.sort(order, function(a, b)
		local x, y = Economy.itemIncome(a), Economy.itemIncome(b)
		return if x == y then a.u < b.u else x > y
	end)
	for i, item in order do
		item.p = if i <= self.data.stands then i else nil
	end
	self:refresh()
end

function Farm.place(self: Farm, u: any)
	local item = self:find(u)
	if not item then
		return
	end
	if item.p then
		item.p = nil
	else
		local free = self:freeStand()
		if not free then
			local weak = weakest(self.data.items, true)
			if not weak then
				return
			end
			free = weak.p
			weak.p = nil
		end
		item.p = free
	end
	self:refresh()
end

function Farm.lock(self: Farm, u: any)
	-- gilt für alle gleichen, die Tasche zeigt sie als Stapel
	local first = self:find(u)
	if first then
		local lock = if first.l then nil else true
		for _, item in self.data.items do
			if item.c == first.c and item.m == first.m and item.s == first.s then
				item.l = lock
			end
		end
		self.hooks.dirty()
	end
end

function Farm.sell(self: Farm, u: any)
	local item, at = self:find(u)
	if item and at and not item.l and #self.data.items > 1 then
		local value = Economy.sellValue(item)
		table.remove(self.data.items, at)
		self.data.coins += value
		self.hooks.toast("sold", { n = value })
		self:refresh()
	end
end

-- alles verkaufen, was nicht steht und nicht geschützt ist
function Farm.sellRest(self: Farm)
	local keep, value = {}, 0
	for _, item in self.data.items do
		if item.p or item.l then
			table.insert(keep, item)
		else
			value += Economy.sellValue(item)
		end
	end
	if value > 0 then
		self.data.items = keep
		self.data.coins += value
		self.hooks.toast("sold", { n = value })
		self:refresh()
	end
end

function Farm.fuse(self: Farm, u: any)
	local first = self:find(u)
	if not first or first.s >= Config.MaxStars then
		return
	end
	local group = {}
	for _, item in self.data.items do
		if item.c == first.c and item.m == first.m and item.s == first.s and not item.l then
			table.insert(group, item)
		end
	end
	if #group < Config.FuseCount then
		return
	end
	-- die aufgestellte bleibt stehen
	table.sort(group, function(a, b)
		return if (a.p ~= nil) ~= (b.p ~= nil) then a.p ~= nil else a.u < b.u
	end)
	for i = 2, Config.FuseCount do
		local _, at = self:find(group[i].u)
		table.remove(self.data.items, at)
	end
	group[1].s += 1
	self:count("fused", 1)
	self.hooks.hatched({ c = group[1].c, m = group[1].m, s = group[1].s, fused = true })
	-- neu einsortieren, falls sie noch nicht steht
	if not group[1].p then
		group[1].p = self:freeStand()
	end
	self:refresh()
end

---------------------------------------------------------------- Eier

function Farm.basketSize(self: Farm): number
	return Config.BasketStart + (self.data.up.basket or 0)
end

function Farm.freeNest(self: Farm): number?
	for i = 1, self.data.nestCount do
		if not self.data.nests[tostring(i)] then
			return i
		end
	end
	return nil
end

function Farm.canBuy(self: Farm, e: number): string?
	if self.data.coins < Config.Eggs[e].price then
		return "poor"
	elseif not self:freeNest() and #self.data.basket >= self:basketSize() then
		return "nonest"
	end
	return nil
end

function Farm.buyEgg(self: Farm, e: number, now: number): boolean
	local problem = self:canBuy(e)
	if problem then
		self.hooks.toast(problem)
		return false
	end
	self.data.coins -= Config.Eggs[e].price
	self:count("bought", 1)
	self:count("egg" .. e, 1)
	table.insert(self.data.basket, e)
	self:fillNests(now)
	self.hooks.toast("bought", { e = e })
	self:refresh()
	return true
end

function Farm.fillNests(self: Farm, now: number)
	while #self.data.basket > 0 do
		local free = self:freeNest()
		if not free then
			return
		end
		local e = table.remove(self.data.basket, 1) :: number
		self.data.nests[tostring(free)] = { e = e, left = Config.Eggs[e].time }
		self.eggCount += 1
		self.nestFolders[free]:SetAttribute("Id", self.eggCount) -- gleiches Ei, aber ein neues
		self:showNest(free, now, 1)
		self.hooks.dirty()
	end
end

function Farm.crack(self: Farm, i: any, now: number, event: string?)
	local key = tostring(i)
	local nest = self.data.nests[key]
	if not nest or nest.left > 0 then
		return
	end
	local egg = Config.Eggs[nest.e]
	local luck = Economy.luck(self.data.up.luck or 0, self.data.rebirths)
	local c = egg.creatures[Economy.pickSlot(luck, self.hooks.random())]
	local m = Economy.pickMutation(event, self.hooks.random())
	local new = self.data.index[c] == nil
	self.data.index[c] = (self.data.index[c] or 0) + 1
	self.data.nests[key] = nil
	self:count("hatched", 1)
	if m then
		self:count("mutated", 1)
	end
	self:addItem(c, m, 0)
	local info = { c = c, m = m, s = 0, e = nest.e, nest = tonumber(key), new = new }
	self.hooks.hatched(info)
	if Config.Creatures[c].rarity >= 5 or m == "rainbow" then
		self.hooks.announce(info)
	end
	-- liegt gleich ein neues Ei im Nest, bleibt man einfach sitzen
	self:fillNests(now)
	self:showNest(tonumber(key) :: number, now, 1)
	self:refresh()
end

---------------------------------------------------------------- Käufe im Hof

export type Pad = { kind: string, pos: Vector3, price: number, i: number }
function Farm.pads(data: { stands: number, nestCount: number, decor: number }): { Pad }
	local pads = {}
	local price = Economy.nestPrice(data.nestCount)
	if price then
		table.insert(pads, { kind = "nest", pos = Config.nestAt(data.nestCount + 1), price = price, i = data.nestCount + 1 })
	end
	price = Economy.standPrice(data.stands)
	if price then
		table.insert(pads, { kind = "stand", pos = Config.standAt(data.stands + 1), price = price, i = data.stands + 1 })
	end
	local decor = Config.Decor[data.decor + 1]
	if decor then
		table.insert(pads, { kind = "decor", pos = Vector3.new(decor.x, 0.5, decor.z), price = decor.price, i = data.decor + 1 })
	end
	return pads
end

function Farm.buyPad(self: Farm, pad: Pad): boolean
	local data = self.data
	if data.coins < pad.price then
		return false
	end
	data.coins -= pad.price
	if pad.kind == "nest" then
		data.nestCount += 1
	elseif pad.kind == "stand" then
		data.stands += 1
		-- gleich die beste Kreatur aus der Tasche darauf
		local best: Item? = nil
		for _, item in data.items do
			if not item.p and (not best or Economy.itemIncome(item) > Economy.itemIncome(best)) then
				best = item
			end
		end
		if best then
			best.p = self:freeStand()
		end
	else
		data.decor += 1
	end
	self.hooks.toast("pad", { kind = pad.kind, i = pad.i })
	self:refresh()
	return true
end

function Farm.upgrade(self: Farm, id: any)
	if type(id) ~= "string" or not Config.UpgradeById[id] then
		return
	end
	local level = self.data.up[id] or 0
	local price = Economy.upgradePrice(id, level)
	if not price then
		return
	end
	if self.data.coins < price then
		self.hooks.toast("poor")
		return
	end
	self.data.coins -= price
	self.data.up[id] = level + 1
	self:count("upgraded", 1)
	self.hooks.toast("upgrade", { id = id })
	self:refresh()
end

function Farm.rebirth(self: Farm, now: number)
	local data = self.data
	if data.coins < Economy.rebirthPrice(data.rebirths) then
		self.hooks.toast("poor")
		return
	end
	data.rebirths += 1
	data.coins = Config.StartCoins
	self.bank = 0
	data.stands = Config.StartStands
	data.nestCount = Config.StartNests
	data.up = {}
	data.basket = {}
	data.nests = { ["1"] = { e = 1, left = Config.Eggs[1].time } }
	self:equipBest()
	for i = 1, #self.nestFolders do
		self:showNest(i, now, 1)
	end
	self.folder:SetAttribute("Bank", 0)
	self.hooks.toast("rebirth", { n = data.rebirths })
end

---------------------------------------------------------------- Geschenke

function Farm.minutes(self: Farm, minutes: number): number
	return math.floor(math.max(minutes * 25, self.income * 60 * minutes))
end

-- das beste Ei, das man schon einmal gekauft hat
function Farm.bestEgg(self: Farm): number
	for e = #Config.Eggs, 1, -1 do
		if (self.data.stats["egg" .. e] or 0) > 0 then
			return e
		end
	end
	return 1
end

function Farm.giveEggs(self: Farm, n: number, now: number)
	for _ = 1, n do
		table.insert(self.data.basket, self:bestEgg())
	end
	self:fillNests(now)
end

function Farm.gift(self: Farm, i: any, now: number)
	local minute = type(i) == "number" and Config.Gifts[i]
	if not minute or self.gifts[i] or self.played < minute * 60 then
		return
	end
	self.gifts[i] = true
	if i % 2 == 0 then
		self:giveEggs(i // 2, now)
		self.hooks.toast("giftEgg", { n = i // 2, e = self:bestEgg() })
	else
		local n = self:minutes(i + 1)
		self.data.coins += n
		self.hooks.toast("gift", { n = n })
	end
	self:refresh()
end

function Farm.dailyReady(self: Farm, today: number): (boolean, number)
	local data = self.data
	local step = if data.dailyDay == today - 1 or data.dailyDay == today then data.streak else 0
	if data.dailyDay == today then
		return false, math.max(step, 1)
	end
	return true, step % #Config.Daily + 1
end

function Farm.daily(self: Farm, today: number, now: number)
	local ready, day = self:dailyReady(today)
	if not ready then
		return
	end
	self.data.dailyDay = today
	self.data.streak = day
	local reward = Config.Daily[day]
	if reward.egg then
		self:giveEggs(reward.egg, now)
		self.hooks.toast("giftEgg", { n = reward.egg, e = self:bestEgg() })
	else
		local n = self:minutes(reward.minutes :: number)
		self.data.coins += n
		self.hooks.toast("gift", { n = n })
	end
	self:refresh()
end

---------------------------------------------------------------- Ablauf

function Farm.world(self: Farm, at: Vector3): Vector3
	return self.cf:PointToWorldSpace(at)
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- helped(player, dt) wird für jeden Fremden aufgerufen, der hier mitwärmt
function Farm.step(self: Farm, dt: number, now: number, people: { Person }, event: string?, helped: (any, number) -> ())
	local data = self.data
	self.played += dt
	self.bank += self.income * dt
	self:fillNests(now) -- etwa nach einem neuen Nest oder geschenkten Eiern
	local helpers: { [any]: boolean } = {}
	for i = 1, data.nestCount do
		local nest = data.nests[tostring(i)]
		if nest and nest.left > 0 then
			local at = self:world(Config.nestAt(i))
			local near, sitting = 0, false
			for _, person in people do
				local onSeat = person.seat ~= nil and person.seat == self.seats[i]
				if onSeat or flat(person.pos, at) <= Config.NearRadius then
					near += 1
					sitting = sitting or onSeat
					if person.player ~= self.player then
						helpers[person.player] = true
					elseif onSeat then
						if (data.stats.sat or 0) == 0 then
							self:count("sat", 1)
						end
						self:count("sitTime", dt)
					end
				end
			end
			local rate = Economy.rate(data.up.warmth or 0, event, near, sitting)
			nest.left = math.max(0, nest.left - rate * dt)
			local folder = self.nestFolders[i]
			-- alle 3 Sekunden neu abgleichen, sonst laufen die Anzeigen bei Serverrucklern davon
			if folder:GetAttribute("Rate") ~= rate or nest.left <= 0 or now - (folder:GetAttribute("T") or 0) >= 3 then
				self:showNest(i, now, rate)
				folder:SetAttribute("Near", near)
			end
		elseif nest and (data.up.auto or 0) > 0 then
			self:crack(i, now, event)
		end
	end
	for player in helpers do
		helped(player, dt)
	end

	for _, person in people do
		if person.player == self.player then
			local here = self.cf:PointToObjectSpace(person.pos)
			if self.bank >= 1 and flat(here, Config.PiggyAt) < PIGGY_RADIUS then
				local amount = math.floor(self.bank)
				self.bank -= amount
				data.coins += amount
				self:count("collected", 1)
				self.hooks.toast("coins", { n = amount })
			end
			self.padWait -= dt
			if self.padWait <= 0 and here.Y < 8 then
				for _, pad in Farm.pads(data) do
					if flat(here, pad.pos) < PAD_RADIUS and self:buyPad(pad) then
						self.padWait = 0.5
						break
					end
				end
			end
		end
	end

	self:checkQuest()
	self.shown -= dt
	local coins = math.floor(data.coins)
	if self.folder:GetAttribute("Coins") ~= coins then
		self.folder:SetAttribute("Coins", coins)
	end
	if self.shown <= 0 then
		self.shown = 1
		self.folder:SetAttribute("Bank", math.floor(self.bank))
	end
end

-- Zeit, die der Spieler weg war: Eier brüten weiter, ein Teil der Münzen kommt dazu
function Farm.offline(self: Farm, now: number, clock: number): number
	local last = self.data.lastSeen
	if last <= 0 then
		return 0
	end
	local away = math.clamp(now - last, 0, Config.OfflineHours * 3600)
	for key, nest in self.data.nests do
		nest.left = math.max(0, nest.left - away * Economy.baseRate(self.data.up.warmth or 0))
		self:showNest(tonumber(key) :: number, clock, 1)
	end
	local coins = math.floor(self.income * away * Config.OfflineShare)
	self.data.coins += coins
	self:refresh()
	return coins
end

function Farm.state(self: Farm, today: number): { [string]: any }
	local data = self.data
	local ready, day = self:dailyReady(today)
	return {
		items = data.items, basket = data.basket, stands = data.stands, nestCount = data.nestCount, up = data.up, decor = data.decor,
		index = data.index, rebirths = data.rebirths, quest = data.quest, daily = ready, day = day, played = self.played, gifts = self.gifts,
		hatched = data.stats.hatched or 0,
	}
end

-- Kopie zum Speichern, nicht abgeholte Münzen zählen mit
function Farm.snapshot(self: Farm, now: number): Data
	local copy = table.clone(self.data)
	copy.coins += math.floor(self.bank)
	copy.lastSeen = now
	copy.items = {}
	for i, item in self.data.items do
		copy.items[i] = table.clone(item)
	end
	copy.nests = {}
	for key, nest in self.data.nests do
		copy.nests[key] = table.clone(nest)
	end
	for _, key in { "basket", "up", "index", "stats" } do
		(copy :: any)[key] = table.clone((self.data :: any)[key])
	end
	return copy
end

function Farm.destroy(self: Farm)
	for _, folder in self.nestFolders do
		folder:SetAttribute("Egg", nil)
	end
	for _, folder in self.standFolders do
		folder:SetAttribute("C", nil)
	end
	for _, seat in self.seats do
		seat.Disabled = true
		if seat.Occupant then
			seat.Occupant.Sit = false
		end
	end
	for _, name in { "Owner", "OwnerName", "Income", "Bank", "Stands", "Nests", "Decor", "Rebirths", "Found", "Coins", "QuestDone" } do
		self.folder:SetAttribute(name, nil)
	end
end

return Farm
