--!strict
-- Dauerhafte Anzeige: Münzen, Knöpfe, Aufgabe, Ereignis und kurze Meldungen.
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Format = require(Shared:WaitForChild("Format"))
local Text = require(Shared:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local t = Text.t

local Hud = {}

export type Actions = { open: (string) -> (), music: () -> boolean, invite: () -> () }

local coins: TextLabel, income: TextLabel, eggs: TextLabel
local coinCard: Frame
local questCard: Frame, questText: TextLabel, questFill: Frame, questCount: TextLabel, questReward: TextLabel
local eventCard: Frame, eventText: TextLabel
local toasts: Frame
local badges: { [string]: GuiObject } = {}
local shownCoins, targetCoins = 0, 0
Hud.root = nil :: any

function Hud.build(root: Frame, actions: Actions)
	Hud.root = root
	-- links: Münzen und Knöpfe
	local left = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.43, 0), Size = UDim2.fromOffset(216, 402), BackgroundTransparency = 1 }, root)
	coinCard = Ui.card(left, 0, 0, 216, 92, Ui.cream, 20)
	Ui.shade(coinCard, Ui.yellow)
	Ui.label(coinCard, 10, 8, 44, 44, "🪙", 34, nil, "Center")
	coins = Ui.label(coinCard, 56, 6, 152, 46, "0", 36, Ui.white, "Left", true)
	Ui.fit(coins, 36)
	income = Ui.label(coinCard, 14, 52, 110, 32, "", 18, Ui.white, "Left", true)
	eggs = Ui.label(coinCard, 120, 52, 84, 32, "", 18, Ui.white, "Right", true)
	local list = {
		{ "items", "🐣", t("Kreaturen", "Creatures"), Ui.pink }, { "book", "📖", t("Eierbuch", "Egg Book"), Ui.blue },
		{ "upgrades", "⬆️", t("Verbessern", "Upgrades"), Ui.green }, { "gifts", "🎁", t("Geschenke", "Gifts"), Ui.orange },
		{ "trade", "🤝", t("Tauschen", "Trade"), Ui.violet }, { "rebirth", "🏡", t("Umzug", "Move"), Ui.red },
	}
	for i, entry in list do
		local x, y = (i - 1) % 2 * 110, 106 + (i - 1) // 2 * 100
		local b = Ui.button(left, x, y, 104, 92, "", 18, entry[4] :: Color3, function()
			actions.open(entry[1] :: string)
		end)
		Ui.label(b, 0, 6, 104, 50, entry[2] :: string, 38, nil, "Center")
		Ui.fit(Ui.label(b, 4, 58, 96, 28, entry[3] :: string, 19, Ui.white, "Center", true), 19)
		local badge = Ui.new("Frame", { Position = UDim2.fromOffset(82, -8), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Ui.red, Visible = false, ZIndex = 3 }, b)
		Ui.round(badge, 15)
		Ui.edge(badge, 3)
		local mark = Ui.label(badge, 0, 0, 30, 30, "!", 22, Ui.white, "Center")
		mark.ZIndex = 4
		badges[entry[1] :: string] = badge
	end

	-- rechts unten: Freunde einladen, Musik
	local right = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(92, 170), BackgroundTransparency = 1 }, root)
	local invite = Ui.button(right, 0, 0, 92, 84, "", 18, Ui.blue, actions.invite)
	Ui.label(invite, 0, 4, 92, 44, "👋", 34, nil, "Center")
	Ui.fit(Ui.label(invite, 4, 48, 84, 32, t("Freunde\n+10 %", "Friends\n+10%"), 16, Ui.white, "Center", true), 16)
	local music: TextButton
	music = Ui.button(right, 22, 100, 48, 48, "🔊", 24, Ui.cream, function()
		Ui.setButton(music, if actions.music() then "🔊" else "🔇")
	end)

	-- oben: Aufgabe und Ereignis
	local top = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(500, 120), BackgroundTransparency = 1 }, root)
	questCard = Ui.card(top, 0, 0, 500, 68, Ui.cream, 18)
	Ui.label(questCard, 8, 12, 48, 44, "🎯", 34, nil, "Center")
	questText = Ui.label(questCard, 60, 5, 330, 34, "", 21)
	Ui.fit(questText, 21)
	local back
	back, questFill = Ui.bar(questCard, 62, 44, 326, 14, Ui.green)
	back.Name = "Balken"
	questCount = Ui.label(questCard, 396, 36, 94, 26, "", 18, nil, "Center")
	questReward = Ui.label(questCard, 396, 6, 94, 28, "", 20, Ui.white, "Center", true)
	eventCard = Ui.card(top, 90, 78, 320, 34, Ui.ink, 17)
	eventText = Ui.label(eventCard, 8, 0, 304, 34, "", 17, Ui.white, "Center")
	Ui.fit(eventText, 17)

	toasts = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -110), Size = UDim2.fromOffset(560, 220), BackgroundTransparency = 1 }, root)
	Ui.new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
end

local order = 0
function Hud.toast(text: string, color: Color3?)
	order += 1
	local children = toasts:GetChildren()
	if #children > 4 then
		for _, child in children do
			if child:IsA("Frame") then
				child:Destroy()
				break
			end
		end
	end
	local card = Ui.card(toasts, 0, 0, 540, 44, color or Ui.ink, 22)
	card.LayoutOrder = order
	Ui.fit(Ui.label(card, 14, 2, 512, 40, text, 22, Ui.white, "Center", true), 22)
	Ui.pop(card, 0.6)
	task.delay(2.6, function()
		card:Destroy()
	end)
end

function Hud.setCoins(value: number)
	if value > targetCoins and targetCoins > 0 then
		Ui.pop(coinCard, 1.08)
	end
	targetCoins = value
end

function Hud.setFarm(incomePerSecond: number, state: any)
	income.Text = `+{Format.number(incomePerSecond)}/s`
	if state then
		eggs.Text = `🧺 {#state.basket}/{Config.BasketStart + (state.up.basket or 0)}`
	end
end

function Hud.setQuest(nr: number, done: number, incomePerSecond: number)
	local quest = Config.Quests[nr]
	questCard.Visible = quest ~= nil
	if quest then
		questText.Text = Text.pick(quest.text)
		questCount.Text = `{done}/{quest.n}`
		questFill.Size = UDim2.fromScale(math.clamp(done / quest.n, 0, 1), 1)
		questReward.Text = "🪙 " .. Format.number(math.max(quest.reward, incomePerSecond * 45))
	end
end

function Hud.badge(name: string, on: boolean)
	badges[name].Visible = on
end

function Hud.setEvent(id: string?, coming: string?, seconds: number)
	local shown = id or coming
	for _, event in Config.Events do
		if event.id == shown then
			if id then
				eventCard.BackgroundColor3 = event.color:Lerp(Ui.ink, 0.35)
				eventText.Text = `{event.icon} {Text.pick(event.name)}: {Text.pick(event.text)}  {Format.time(seconds)}`
			else
				eventCard.BackgroundColor3 = Ui.ink
				eventText.Text = `{event.icon} {Text.pick(event.name)} in {Format.time(seconds)}`
			end
		end
	end
end

function Hud.step(dt: number)
	local gap = targetCoins - shownCoins
	shownCoins = if math.abs(gap) < 1 then targetCoins else shownCoins + gap * math.min(1, dt * 9)
	coins.Text = Format.number(shownCoins + 0.5)
end

-- Luft nach oben: gibt es etwas Bezahlbares?
function Hud.canUpgrade(state: any, money: number): boolean
	for _, u in Config.Upgrades do
		local price = Economy.upgradePrice(u.id, state.up[u.id] or 0)
		if price and price <= money then
			return true
		end
	end
	return false
end

-- Münzflug vom Sparschwein zur Anzeige
function Hud.coinBurst(from: Vector2)
	for i = 1, 9 do
		local coin = Ui.label(Hud.root, 0, 0, 40, 40, "🪙", 30, nil, "Center")
		coin.Position = UDim2.fromOffset(from.X + math.random(-50, 50), from.Y + math.random(-40, 40))
		task.delay(i * 0.035, function()
			TweenService:Create(coin, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0, 30, 0.43, -190) }):Play()
			task.delay(0.52, function()
				coin:Destroy()
			end)
		end)
	end
end

return Hud
