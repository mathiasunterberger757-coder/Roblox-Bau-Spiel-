--!strict
-- Alle Fenster: Kreaturen, Eierbuch, Verbesserungen, Geschenke, Tausch, Umzug.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Format = require(Shared:WaitForChild("Format"))
local Text = require(Shared:WaitForChild("Text"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local t = Text.t

local Windows = {}

export type Context = {
	send: (string, any?, any?) -> (),
	state: () -> any, -- eigener Stand vom Server
	coins: () -> number,
	income: () -> number,
	event: () -> string?,
	played: () -> number,
	others: () -> { { id: number, name: string } },
}

local W, H = 820, 540
local ctx: Context
local root: Frame
local window: Frame? = nil
local body: Frame
local current: string? = nil
local selected: string? = nil -- gewählter Stapel in der Tasche
local sure = 0 -- Zeitpunkt des ersten Tippens auf "Rest verkaufen"
local deal: any = nil
local drawers: { [string]: () -> () } = {}
local tickers: { () -> () } = {}

local TITLES = {
	items = { "🐣", t("Kreaturen", "Creatures"), Ui.pink }, book = { "📖", t("Eierbuch", "Egg Book"), Ui.blue },
	upgrades = { "⬆️", t("Verbesserungen", "Upgrades"), Ui.green }, gifts = { "🎁", t("Geschenke", "Gifts"), Ui.orange },
	trade = { "🤝", t("Tauschen", "Trade"), Ui.violet }, rebirth = { "🏡", t("Umzug", "Move House"), Ui.red },
}

local function stars(n: number): string
	return string.rep("⭐", n)
end

function Windows.fullName(c: string, m: string?): string
	local name = Config.Creatures[c].name
	return if m then `{Text.pick(Config.Mutations[m].name)} {name}` else name
end

-- Karte einer Kreatur; onClick macht sie anklickbar
local function creatureCard(parent: Instance, x: number, y: number, w: number, h: number, item: any, onClick: (() -> ())?): Frame
	local creature = Config.Creatures[item.c]
	local color = Config.Rarities[creature.rarity].color
	local card = Ui.card(parent, x, y, w, h, Ui.cream, 14)
	Ui.shade(card, color)
	local mutation = item.m and Config.Mutations[item.m]
	if mutation then
		(card:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = mutation.color
	end
	local pic = Ui.new("Frame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(w - 8, h - 46), BackgroundTransparency = 1 }, card)
	Icons.creature(pic, item.c, item.m)
	Ui.fit(Ui.label(card, 4, h - 44, w - 8, 20, creature.name, 14, Ui.white, "Center", true), 14)
	Ui.fit(Ui.label(card, 4, h - 25, w - 8, 21, `🪙 {Format.number(Economy.itemIncome(item))}/s`, 15, Ui.white, "Center", true), 15)
	if item.s > 0 then
		Ui.label(card, 2, 2, w - 4, 20, stars(item.s), 14, nil, "Left")
	end
	if onClick then
		local hit = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, card)
		hit.Activated:Connect(onClick)
	end
	return card
end

type Stack = { key: string, item: any, all: { any }, placed: number, locked: boolean }
local function stacks(items: { any }): { Stack }
	local byKey, list = {}, {}
	for _, item in items do
		local key = item.c .. "|" .. (item.m or "") .. "|" .. item.s
		local stack = byKey[key]
		if not stack then
			stack = { key = key, item = item, all = {}, placed = 0, locked = false }
			byKey[key] = stack
			table.insert(list, stack)
		end
		table.insert(stack.all, item)
		stack.placed += if item.p then 1 else 0
		stack.locked = stack.locked or item.l == true
	end
	table.sort(list, function(a, b)
		local x, y = Economy.itemIncome(a.item), Economy.itemIncome(b.item)
		return if x == y then a.key < b.key else x > y
	end)
	return list
end

---------------------------------------------------------------- Kreaturen

function drawers.items()
	local state = ctx.state()
	local list = stacks(state.items)
	local placed = 0
	for _, stack in list do
		placed += stack.placed
	end
	Ui.label(body, 20, 6, 330, 36, t(`{placed}/{state.stands} aufgestellt · {#state.items}/{Config.MaxItems}`, `{placed}/{state.stands} on stands · {#state.items}/{Config.MaxItems}`), 19)
	Ui.button(body, 330, 4, 220, 40, t("Beste aufstellen", "Equip best"), 19, Ui.green, function()
		ctx.send("best")
	end)
	local rest
	rest = Ui.button(body, 562, 4, 236, 40, t("Rest verkaufen", "Sell the rest"), 19, Ui.orange, function()
		if os.clock() - sure < 4 then
			sure = 0
			ctx.send("sellRest")
		else
			sure = os.clock()
			Ui.setButton(rest, t("Sicher? Nochmal tippen", "Sure? Tap again"), Ui.red)
		end
	end)
	local scroll = Ui.scroll(body, 14, 54, 560, 408)
	local chosen: Stack? = nil
	for i, stack in list do
		local x, y = 6 + (i - 1) % 4 * 136, 6 + (i - 1) // 4 * 152
		if stack.key == selected or (not chosen and i == 1) then
			chosen = stack
		end
		local card = creatureCard(scroll, x, y, 126, 142, stack.item, function()
			selected = stack.key
			Windows.redraw()
		end)
		if #stack.all > 1 then
			Ui.label(card, 70, 2, 52, 24, `×{#stack.all}`, 20, Ui.white, "Right", true)
		end
		if stack.placed > 0 then
			Ui.label(card, 4, 72, 60, 22, `✅ {stack.placed}`, 14, Ui.white, "Left", true)
		end
		if stack.locked then
			Ui.label(card, 92, 72, 30, 22, "🔒", 16, nil, "Right")
		end
	end
	scroll.CanvasSize = UDim2.fromOffset(0, 12 + math.ceil(#list / 4) * 152)
	if not chosen then
		Ui.label(body, 60, 180, 460, 60, t("Noch leer. Brüte dein erstes Ei aus!", "Empty. Hatch your first egg!"), 24, nil, "Center")
		return
	end

	local item = chosen.item
	local creature = Config.Creatures[item.c]
	local rarity = Config.Rarities[creature.rarity]
	local info = Ui.card(body, 588, 58, 212, 404, Ui.white, 18)
	local pic = Ui.new("Frame", { Position = UDim2.fromOffset(26, 4), Size = UDim2.fromOffset(160, 136), BackgroundTransparency = 1 }, info)
	Icons.creature(pic, item.c, item.m)
	Ui.fit(Ui.label(info, 8, 138, 196, 44, Windows.fullName(item.c, item.m), 21, nil, "Center"), 21)
	Ui.label(info, 8, 180, 196, 24, Text.pick(rarity.name) .. " " .. stars(item.s), 17, rarity.color:Lerp(Ui.ink, 0.25), "Center")
	local function pick(test: (any) -> boolean): any
		for _, entry in chosen.all do
			if test(entry) then
				return entry
			end
		end
		return nil
	end
	local free = pick(function(e)
		return not e.p
	end)
	Ui.button(info, 12, 210, 188, 40, if free then t("Aufstellen", "Place") else t("Wegnehmen", "Remove"), 19, Ui.green, function()
		ctx.send("place", (free or item).u)
	end)
	local enough = #chosen.all >= Config.FuseCount and item.s < Config.MaxStars and not chosen.locked
	Ui.button(info, 12, 256, 188, 48, if item.s >= Config.MaxStars then t("Höchste Stufe", "Max level") else t(`Verschmelzen {math.min(#chosen.all, 3)}/3`, `Fuse {math.min(#chosen.all, 3)}/3`), 19, if enough then Ui.violet else Ui.gray, function()
		if enough then
			selected = `{item.c}|{item.m or ""}|{item.s + 1}`
			ctx.send("fuse", item.u)
		end
	end)
	Ui.button(info, 12, 310, 188, 38, if chosen.locked then t("🔓 Freigeben", "🔓 Unlock") else t("🔒 Schützen", "🔒 Lock"), 18, Ui.blue, function()
		ctx.send("lock", item.u)
	end)
	Ui.button(info, 12, 354, 188, 40, `{t("Verkaufen", "Sell")} 🪙{Format.number(Economy.sellValue(item))}`, 18, if chosen.locked then Ui.gray else Ui.orange, function()
		if not chosen.locked then
			ctx.send("sell", (free or item).u)
		end
	end)
end

---------------------------------------------------------------- Eierbuch

function drawers.book()
	local state = ctx.state()
	local luck = Economy.luck(state.up.luck or 0, state.rebirths)
	local odds = Economy.odds(luck)
	local found = 0
	for _ in state.index do
		found += 1
	end
	Ui.label(body, 20, 4, 500, 38, t(`{found}/{#Config.CreatureOrder} entdeckt · volle Reihe = +10 % Münzen`, `{found}/{#Config.CreatureOrder} discovered · full row = +10% coins`), 19)
	Ui.label(body, 520, 4, 280, 38, `🍀 {t("Glück", "Luck")} +{math.floor(luck * 100 + 0.5)} %`, 19, nil, "Right")
	local scroll = Ui.scroll(body, 14, 46, 792, 418)
	local y = 6
	for _, egg in Config.Eggs do
		local row = Ui.card(scroll, 6, y, 768, 178, egg.color:Lerp(Ui.white, 0.62), 18)
		local pic = Ui.new("Frame", { Position = UDim2.fromOffset(6, 26), Size = UDim2.fromOffset(118, 104), BackgroundTransparency = 1 }, row)
		Icons.egg(pic, egg.id)
		Ui.fit(Ui.label(row, 6, 4, 120, 26, Text.pick(egg.name), 18, nil, "Center"), 18)
		Ui.label(row, 6, 130, 118, 22, `🪙 {Format.number(egg.price)}`, 17, nil, "Center")
		Ui.label(row, 6, 150, 118, 22, `⏱ {Format.time(egg.time)}`, 15, nil, "Center")
		local all = true
		for slot, id in egg.creatures do
			local creature = Config.Creatures[id]
			local x = 130 + (slot - 1) * 126
			local known = state.index[id]
			all = all and known ~= nil
			local color = Config.Rarities[creature.rarity].color
			local card = Ui.card(row, x, 10, 118, 158, Ui.white, 14)
			Ui.shade(card, if known then color else Ui.gray)
			local frame = Ui.new("Frame", { Position = UDim2.fromOffset(8, 2), Size = UDim2.fromOffset(102, 88), BackgroundTransparency = 1 }, card)
			Icons.creature(frame, id, if known then nil else "shadow")
			Ui.fit(Ui.label(card, 4, 88, 110, 22, if known then creature.name else "???", 14, Ui.white, "Center", true), 14)
			Ui.fit(Ui.label(card, 4, 109, 110, 20, Text.pick(Config.Rarities[creature.rarity].name), 13, Ui.white, "Center", true), 13)
			Ui.label(card, 4, 130, 110, 24, Format.percent(odds[slot]), 18, Ui.white, "Center", true)
			if known then
				Ui.label(card, 60, 2, 54, 20, `×{Format.number(known)}`, 14, Ui.white, "Right", true)
			end
		end
		if all then
			Ui.label(row, 88, 22, 40, 34, "✅", 24, nil, "Center")
		end
		y += 188
	end
	-- Mutationen mit den gerade gültigen Chancen
	local box = Ui.card(scroll, 6, y, 768, 96, Ui.white, 18)
	Ui.label(box, 16, 6, 730, 28, t("Jede Kreatur kann besonders schlüpfen (Chance jetzt gerade):", "Any creature can hatch special (chance right now):"), 17)
	for i, id in { "gold", "diamond", "rainbow" } do
		local m = Config.Mutations[id]
		Ui.fit(Ui.label(box, 16 + (i - 1) * 250, 40, 240, 44, `{Text.pick(m.name)} ×{m.factor}: {Format.percent(Economy.mutationChance(id, ctx.event()))}`, 19, m.color:Lerp(Ui.ink, 0.35), "Center"), 19)
	end
	scroll.CanvasSize = UDim2.fromOffset(0, y + 106)
end

---------------------------------------------------------------- Verbesserungen

function drawers.upgrades()
	local state = ctx.state()
	for i, u in Config.Upgrades do
		local x, y = 20 + (i - 1) % 2 * 396, 12 + (i - 1) // 2 * 152
		local level = state.up[u.id] or 0
		local price = Economy.upgradePrice(u.id, level)
		local card = Ui.card(body, x, y, 384, 140, Ui.white, 18)
		Ui.label(card, 10, 14, 70, 70, u.icon, 52, nil, "Center")
		Ui.label(card, 86, 10, 220, 28, Text.pick(u.name), 23)
		Ui.label(card, 304, 10, 70, 28, `{level}/{u.max}`, 18, Ui.gray:Lerp(Ui.ink, 0.4), "Right")
		Ui.fit(Ui.label(card, 86, 38, 288, 26, Text.pick(u.text), 17, Ui.ink:Lerp(Ui.white, 0.25)), 17)
		local _, fill = Ui.bar(card, 88, 68, 280, 12, Ui.green)
		fill.Size = UDim2.fromScale(level / u.max, 1)
		local b = Ui.button(card, 86, 90, 284, 40, if price then `🪙 {Format.number(price)}` else t("Fertig ausgebaut", "Maxed out"), 21, Ui.gray, function()
			ctx.send("upgrade", u.id)
		end)
		table.insert(tickers, function()
			b.BackgroundColor3 = if price and ctx.coins() >= price then Ui.green else Ui.gray
		end)
	end
end

---------------------------------------------------------------- Geschenke

function drawers.gifts()
	local state = ctx.state()
	Ui.label(body, 20, 4, 780, 30, t("Tagesbonus: Komm jeden Tag wieder, dann wird er größer", "Daily bonus: come back every day and it grows"), 20)
	for day, reward in Config.Daily do
		local today = day == state.day
		local done = day < state.day or (today and not state.daily)
		local card = Ui.card(body, 20 + (day - 1) * 112, 40, 104, 128, if today then Ui.yellow elseif done then Ui.sand else Ui.white, 16)
		Ui.label(card, 0, 6, 104, 22, `{t("Tag", "Day")} {day}`, 17, nil, "Center")
		Ui.label(card, 0, 30, 104, 48, if done then "✅" elseif reward.egg then "🥚" else "🪙", 38, nil, "Center")
		Ui.fit(Ui.label(card, 4, 82, 96, 40, if reward.egg then `{reward.egg} × {t("Ei", "Egg")}` else t(`{reward.minutes} min Einkommen`, `{reward.minutes} min income`), 16, nil, "Center"), 16)
	end
	Ui.button(body, 260, 180, 300, 50, if state.daily then t("Tagesbonus abholen", "Claim daily bonus") else t("Morgen wieder", "Back tomorrow"), 24, if state.daily then Ui.green else Ui.gray, function()
		ctx.send("daily")
	end)
	Ui.label(body, 20, 250, 780, 30, t("Geschenke fürs Dabeibleiben", "Gifts for staying"), 20)
	for i, minutes in Config.Gifts do
		local card = Ui.card(body, 20 + (i - 1) * 131, 288, 122, 160, Ui.white, 16)
		Ui.label(card, 0, 8, 122, 60, if i % 2 == 0 then "🥚" else "🪙", 44, nil, "Center")
		Ui.fit(Ui.label(card, 4, 66, 114, 34, if i % 2 == 0 then `{i // 2} × {t("Ei", "Egg")}` else t(`{i + 1} min Einkommen`, `{i + 1} min income`), 16, nil, "Center"), 16)
		local b = Ui.button(card, 8, 108, 106, 42, "", 19, Ui.gray, function()
			ctx.send("gift", i)
		end)
		table.insert(tickers, function()
			local left = minutes * 60 - ctx.played()
			if state.gifts[i] or state.gifts[tostring(i)] then
				Ui.setButton(b, "✅", Ui.gray)
			elseif left <= 0 then
				Ui.setButton(b, t("Holen", "Claim"), Ui.green)
			else
				Ui.setButton(b, Format.time(left), Ui.gray)
			end
		end)
	end
end

---------------------------------------------------------------- Umzug

function drawers.rebirth()
	local state = ctx.state()
	local price = Economy.rebirthPrice(state.rebirths)
	Ui.label(body, 0, 4, W, 80, "🏡", 64, nil, "Center")
	Ui.label(body, 40, 86, W - 80, 36, t("Zieh auf einen besseren Hof um", "Move to a better farm"), 30, nil, "Center")
	local good = Ui.card(body, 60, 134, 340, 176, Color3.fromRGB(214, 246, 206), 18)
	Ui.label(good, 16, 8, 310, 28, t("Du bekommst für immer", "You get forever"), 20)
	Ui.label(good, 16, 40, 310, 126, t(`🪙 +50 % Münzen\n🍀 +5 % Glück\n🐣 alle Kreaturen bleiben\n🌸 deine Deko bleibt`, `🪙 +50% coins\n🍀 +5% luck\n🐣 you keep all creatures\n🌸 you keep decorations`), 20)
	local bad = Ui.card(body, 420, 134, 340, 176, Color3.fromRGB(255, 222, 214), 18)
	Ui.label(bad, 16, 8, 310, 28, t("Beginnt von vorne", "Starts over"), 20)
	Ui.label(bad, 16, 40, 310, 126, t("🪙 Münzen\n🪺 Nester und ihre Eier\n🔘 Podeste\n⬆️ Verbesserungen", "🪙 Coins\n🪺 Nests and their eggs\n🔘 Stands\n⬆️ Upgrades"), 20)
	local _, fill = Ui.bar(body, 110, 330, 600, 28, Ui.yellow)
	local count = Ui.label(body, 110, 330, 600, 28, "", 18, Ui.white, "Center", true)
	local b = Ui.button(body, 250, 378, 320, 66, t("Umziehen!", "Move house!"), 30, Ui.gray, function()
		if ctx.coins() >= price then
			ctx.send("rebirth")
			Windows.close()
		end
	end)
	table.insert(tickers, function()
		local have = ctx.coins()
		fill.Size = UDim2.fromScale(math.clamp(have / price, 0, 1), 1)
		count.Text = `{Format.number(have)} / {Format.number(price)}`
		b.BackgroundColor3 = if have >= price then Ui.green else Ui.gray
	end)
end

---------------------------------------------------------------- Tausch

function drawers.trade()
	if not deal then
		Ui.label(body, 20, 8, 780, 34, t("Mit wem möchtest du tauschen?", "Who do you want to trade with?"), 22, nil, "Center")
		local others = ctx.others()
		if #others == 0 then
			Ui.label(body, 60, 170, 700, 80, t("Gerade ist sonst niemand hier. Lade doch Freunde ein!", "Nobody else is here right now. Invite some friends!"), 24, nil, "Center")
		end
		for i, other in others do
			local x, y = 60 + (i - 1) % 2 * 356, 60 + (i - 1) // 2 * 84
			local card = Ui.card(body, x, y, 344, 72, Ui.white, 18)
			Ui.fit(Ui.label(card, 16, 14, 180, 44, other.name, 22), 22)
			Ui.button(card, 206, 14, 124, 44, t("Fragen", "Ask"), 20, Ui.violet, function()
				ctx.send("tradeAsk", other.id)
			end)
		end
		return
	end
	local state = ctx.state()
	local byU = {}
	for _, item in state.items do
		byU[item.u] = item
	end
	for s = 0, 1 do
		local ready = if s == 0 then deal.ready else deal.theirReady
		local side = Ui.card(body, 16 + s * 398, 6, 390, 194, if ready then Color3.fromRGB(206, 246, 196) else Ui.white, 18)
		Ui.fit(Ui.label(side, 12, 4, 260, 28, if s == 0 then t("Du gibst", "You give") else `{deal.name} {t("gibt", "gives")}`, 19), 19)
		Ui.label(side, 250, 4, 130, 28, if ready then t("✅ Bereit", "✅ Ready") else "", 18, nil, "Right")
		local list = {}
		if s == 0 then
			for _, u in deal.mine do
				table.insert(list, byU[u])
			end
		else
			list = deal.theirs
		end
		local worth = 0
		for i = 1, Config.TradeSlots do
			local item = list[i]
			if item then
				worth += Economy.itemIncome(item)
				creatureCard(side, 10 + (i - 1) * 94, 34, 88, 122, item, if s == 0 then function()
					ctx.send("tradeOffer", item.u)
				end else nil)
			else
				Ui.card(side, 10 + (i - 1) * 94, 34, 88, 122, Ui.sand, 14)
			end
		end
		Ui.label(side, 12, 162, 366, 26, `🪙 {Format.number(worth)}/s`, 18, nil, "Center")
	end
	local scroll = Ui.scroll(body, 14, 208, 792, 196)
	local n = 0
	for _, stack in stacks(state.items) do
		for _, item in stack.all do
			if not item.l and not table.find(deal.mine, item.u) then
				creatureCard(scroll, 6 + n % 8 * 97, 6 + n // 8 * 124, 90, 116, item, function()
					ctx.send("tradeOffer", item.u)
				end)
				n += 1
				break -- je Stapel eine, sonst wird es unübersichtlich
			end
		end
	end
	scroll.CanvasSize = UDim2.fromOffset(0, 12 + math.ceil(n / 8) * 124)
	Ui.button(body, 150, 414, 340, 50, if deal.left then t(`Tausch in {math.ceil(deal.left)} … (Stopp)`, `Trading in {math.ceil(deal.left)} … (stop)`) elseif deal.ready then t("Doch nicht", "Not yet") else t("Ich bin bereit", "I'm ready"), 23, if deal.ready then Ui.orange else Ui.green, function()
		ctx.send("tradeReady")
	end)
	Ui.button(body, 510, 414, 160, 50, t("Abbrechen", "Cancel"), 20, Ui.red, function()
		ctx.send("tradeCancel")
	end)
end

function Windows.trade(message: any)
	if message.kind == "deal" then
		deal = message
		if current ~= "trade" then
			Windows.open("trade")
		else
			Windows.redraw()
		end
	elseif message.kind == "closed" or message.kind == "done" then
		local was = deal ~= nil
		deal = nil
		if was and current == "trade" then
			Windows.close()
		end
	end
end

-- kleine Ja/Nein-Karte für eingehende Anfragen
function Windows.ask(name: string, yes: () -> ())
	local old = root:FindFirstChild("Anfrage")
	if old then
		old:Destroy()
	end
	local card = Ui.card(root, 0, 0, 360, 128, Ui.cream, 20)
	card.Name = "Anfrage"
	card.AnchorPoint = Vector2.new(1, 1)
	card.Position = UDim2.new(1, -20, 1, -150)
	Ui.fit(Ui.label(card, 14, 8, 332, 48, t(`🤝 {name} möchte tauschen`, `🤝 {name} wants to trade`), 22, nil, "Center"), 22)
	Ui.button(card, 16, 66, 158, 48, t("Ja, gern", "Sure"), 21, Ui.green, function()
		card:Destroy()
		yes()
	end)
	Ui.button(card, 186, 66, 158, 48, t("Nein", "No"), 21, Ui.red, function()
		card:Destroy()
	end)
	Ui.pop(card)
	task.delay(20, function()
		card:Destroy()
	end)
end

---------------------------------------------------------------- Rahmen

function Windows.init(parent: Frame, context: Context)
	root = parent
	ctx = context
end

function Windows.close()
	if current == "trade" and deal then
		ctx.send("tradeCancel")
	end
	if window then
		window:Destroy()
	end
	window, current = nil, nil
	tickers = {}
end

function Windows.redraw()
	if not window or not current then
		return
	end
	-- gleiche Stelle beim Blättern behalten
	local old = body:FindFirstChildOfClass("ScrollingFrame")
	local at = old and old.CanvasPosition
	Ui.clear(body)
	tickers = {}
	drawers[current]()
	Windows.step()
	local new = body:FindFirstChildOfClass("ScrollingFrame")
	if new and at then
		new.CanvasPosition = at
	end
end

function Windows.open(name: string)
	if not ctx.state() then
		return
	end
	if current == name then
		Windows.close()
		return
	end
	if window then
		Windows.close()
	end
	current = name
	local title = TITLES[name]
	local frame = Ui.card(root, 0, 0, W, H, Ui.cream, 26)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 40, 0.53, 0)
	frame.ZIndex = 10
	Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true }, frame)
	local head = Ui.card(frame, 0, 0, W, 58, title[3] :: Color3, 26)
	Ui.shade(head, title[3] :: Color3)
	head.BackgroundColor3 = Ui.white
	Ui.label(head, 20, 4, 600, 50, `{title[1]} {title[2]}`, 32, Ui.white, "Left", true)
	Ui.button(head, W - 58, 7, 46, 44, "X", 26, Ui.red, Windows.close)
	body = Ui.new("Frame", { Position = UDim2.fromOffset(0, 66), Size = UDim2.fromOffset(W, H - 72), BackgroundTransparency = 1 }, frame)
	window = frame
	Windows.redraw()
	Ui.pop(frame, 0.85)
end

function Windows.current(): string?
	return current
end

function Windows.step()
	for _, tick in tickers do
		tick()
	end
end

return Windows
