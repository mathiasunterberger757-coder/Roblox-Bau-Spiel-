--!strict
-- Tauschen: Anfrage, Angebote auf beiden Seiten, beide bestätigen, kurzer Countdown.
-- Jede Änderung am Angebot löscht beide Bestätigungen, damit niemand im letzten Moment betrogen wird.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)

local Trade = {}
Trade.__index = Trade

local COUNTDOWN = 4
local REQUEST_SECONDS = 25

type Side = { player: any, offer: { number }, ready: boolean }
type Deal = { a: Side, b: Side, left: number? }
export type Hooks = {
	farm: (player: any) -> any,
	send: (player: any, message: { [string]: any }) -> (),
	done: (a: any, b: any) -> (),
}
export type Trade = typeof(setmetatable({} :: { deals: { [any]: Deal }, requests: { [any]: { to: any, at: number } }, hooks: Hooks }, Trade))

function Trade.new(hooks: Hooks): Trade
	return setmetatable({ deals = {}, requests = {}, hooks = hooks }, Trade)
end

local function sides(deal: Deal, player: any): (Side, Side)
	if deal.a.player == player then
		return deal.a, deal.b
	end
	return deal.b, deal.a
end

function Trade.show(self: Trade, deal: Deal)
	for _, side in { deal.a, deal.b } do
		local mine, theirs = sides(deal, side.player)
		local farm = self.hooks.farm(theirs.player)
		local items = {}
		for _, u in theirs.offer do
			local item = farm and farm:find(u)
			if item then
				table.insert(items, { u = item.u, c = item.c, m = item.m, s = item.s })
			end
		end
		self.hooks.send(side.player, {
			kind = "deal", name = theirs.player.DisplayName, mine = mine.offer, theirs = items,
			ready = mine.ready, theirReady = theirs.ready, left = deal.left,
		})
	end
end

function Trade.request(self: Trade, from: any, to: any, now: number)
	if from == to or self.deals[from] or self.deals[to] or not self.hooks.farm(from) or not self.hooks.farm(to) then
		return
	end
	local back = self.requests[to]
	if back and back.to == from and now - back.at < REQUEST_SECONDS then
		self:accept(from, to, now)
		return
	end
	local old = self.requests[from]
	if old and old.to == to and now - old.at < 5 then
		return
	end
	self.requests[from] = { to = to, at = now }
	self.hooks.send(to, { kind = "request", id = from.UserId, name = from.DisplayName })
	self.hooks.send(from, { kind = "sent", name = to.DisplayName })
end

function Trade.accept(self: Trade, player: any, from: any, now: number)
	local request = self.requests[from]
	if not request or request.to ~= player or now - request.at > REQUEST_SECONDS or self.deals[player] or self.deals[from] then
		return
	end
	self.requests[from] = nil
	self.requests[player] = nil
	local deal: Deal = { a = { player = from, offer = {}, ready = false }, b = { player = player, offer = {}, ready = false }, left = nil }
	self.deals[from] = deal
	self.deals[player] = deal
	self:show(deal)
end

function Trade.offer(self: Trade, player: any, u: any)
	local deal = self.deals[player]
	local farm = self.hooks.farm(player)
	if not deal or not farm then
		return
	end
	local mine = sides(deal, player)
	local at = table.find(mine.offer, u)
	if at then
		table.remove(mine.offer, at)
	else
		local item = farm:find(u)
		if not item or item.l or #mine.offer >= Config.TradeSlots then
			return
		end
		table.insert(mine.offer, u)
	end
	deal.a.ready, deal.b.ready, deal.left = false, false, nil
	self:show(deal)
end

function Trade.ready(self: Trade, player: any)
	local deal = self.deals[player]
	if not deal or #deal.a.offer + #deal.b.offer == 0 then
		return
	end
	local mine, theirs = sides(deal, player)
	mine.ready = not mine.ready
	deal.left = if mine.ready and theirs.ready then COUNTDOWN else nil
	self:show(deal)
end

function Trade.cancel(self: Trade, player: any)
	self.requests[player] = nil
	local deal = self.deals[player]
	if deal then
		for _, side in { deal.a, deal.b } do
			self.deals[side.player] = nil
			self.hooks.send(side.player, { kind = "closed" })
		end
	end
end

function Trade.finish(self: Trade, deal: Deal)
	local a, b = deal.a, deal.b
	local farmA, farmB = self.hooks.farm(a.player), self.hooks.farm(b.player)
	local function collect(farm: any, side: Side): { any }?
		local list = {}
		for _, u in side.offer do
			local item = farm:find(u)
			if not item or item.l then
				return nil
			end
			table.insert(list, item)
		end
		return list
	end
	local fromA, fromB = farmA and collect(farmA, a), farmB and collect(farmB, b)
	local ok = fromA and fromB
		and #farmA.data.items - #fromA + #fromB <= Config.MaxItems
		and #farmB.data.items - #fromB + #fromA <= Config.MaxItems
	self.deals[a.player] = nil
	self.deals[b.player] = nil
	if ok then
		-- erst alles herausnehmen, dann verteilen
		for _, side in { { farmA, fromA }, { farmB, fromB } } do
			for _, item in side[2] do
				local _, at = side[1]:find(item.u)
				table.remove(side[1].data.items, at)
			end
		end
		for _, side in { { farmA, fromB }, { farmB, fromA } } do
			for _, item in side[2] do
				side[1]:addItem(item.c, item.m, item.s)
				side[1].data.index[item.c] = side[1].data.index[item.c] or 1
			end
			side[1]:refresh()
		end
		self.hooks.done(a.player, b.player)
	end
	for _, side in { a, b } do
		self.hooks.send(side.player, { kind = if ok then "done" else "closed" })
	end
end

function Trade.step(self: Trade, dt: number)
	local seen: { [Deal]: boolean } = {}
	for _, deal in table.clone(self.deals) do
		if deal.left and not seen[deal] then
			seen[deal] = true
			local before = math.ceil(deal.left)
			deal.left -= dt
			if deal.left <= 0 then
				self:finish(deal)
			elseif math.ceil(deal.left) ~= before then
				self:show(deal)
			end
		end
	end
end


return Trade
