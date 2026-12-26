--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Text = require(Shared:WaitForChild("Text"))
local player = Players.LocalPlayer
Text.setLocale(player.LocaleId)
local t = Text.t

local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Format = require(Shared:WaitForChild("Format"))
local Belt = require(script.Parent:WaitForChild("Belt"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Music = require(script.Parent:WaitForChild("Music"))
local Reveal = require(script.Parent:WaitForChild("Reveal"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Yards = require(script.Parent:WaitForChild("Yards"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local action = remotes:WaitForChild("Action")
local function send(name: string, a: any?, b: any?)
	action:FireServer(name, a, b)
end

---------------------------------------------------------------- Bildschirm

local gui = Ui.new("ScreenGui", { Name = "Spiel", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local root = Ui.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
local scale = Ui.new("UIScale", {}, root)
local camera = Workspace.CurrentCamera
local function fit()
	local size = camera.ViewportSize
	-- 58 Bildpunkte oben gehören der Roblox-Leiste
	local s = math.clamp(math.min(size.X / 1280, (size.Y - 58) / 690), 0.4, 1.5)
	scale.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
fit()

local state: any = nil
local stateAt = 0
local belt = Workspace:WaitForChild("Band")

local function own(name: string): any
	local yard = Yards.own
	return yard and yard.folder:GetAttribute(name)
end
local function money(): number
	return own("Coins") or 0
end

Hud.build(root, {
	open = function(name)
		Music.click()
		Windows.open(name)
	end,
	music = Music.toggle,
	invite = function()
		pcall(function()
			SocialService:PromptGameInvite(player)
		end)
	end,
})
Reveal.init(root)
Windows.init(root, {
	send = send,
	state = function() return state end,
	coins = money,
	income = function() return own("Income") or 0 end,
	event = function() return belt:GetAttribute("Event") end,
	played = function() return if state then state.played + os.clock() - stateAt else 0 end,
	others = function()
		local list = {}
		for _, other in Players:GetPlayers() do
			if other ~= player and other:GetAttribute("Bereit") then
				table.insert(list, { id = other.UserId, name = other.DisplayName })
			end
		end
		return list
	end,
})
gui.Parent = player:WaitForChild("PlayerGui")
Yards.start(Workspace:WaitForChild("Hoefe"), send)
Belt.start(belt, send)
Music.start()

---------------------------------------------------------------- Nachrichten vom Server

local redraw = false
remotes:WaitForChild("State").OnClientEvent:Connect(function(new)
	state = new
	stateAt = os.clock()
	redraw = true
end)

local function eggName(e: number): string
	return Text.pick(Config.Eggs[e].name)
end

local TOASTS: { [string]: (any) -> (string, Color3) } = {
	poor = function() return t("Dafür fehlen dir noch Münzen", "You need more coins for that"), Ui.red end,
	nonest = function() return t("Kein Nest frei und der Korb ist voll", "No free nest and your basket is full"), Ui.red end,
	bought = function(a) return `🥚 {eggName(a.e)} {t("gekauft", "bought")}`, Ui.green end,
	sold = function(a) return `{t("Verkauft für", "Sold for")} 🪙 {Format.number(a.n)}`, Ui.orange end,
	full = function(a) return t(`Tasche voll, schwächste verkauft für 🪙 {Format.number(a.n)}`, `Bag full, sold the weakest for 🪙 {Format.number(a.n)}`), Ui.orange end,
	quest = function(a) return `🎯 {t("Aufgabe geschafft!", "Quest done!")} +🪙 {Format.number(a.n)}`, Ui.violet end,
	upgrade = function(a) return `{Config.UpgradeById[a.id].icon} {Text.pick(Config.UpgradeById[a.id].name)} {t("verbessert", "upgraded")}`, Ui.green end,
	gift = function(a) return `🎁 +🪙 {Format.number(a.n)}`, Ui.violet end,
	giftEgg = function(a) return `🎁 {a.n} × {eggName(a.e)}`, Ui.violet end,
	rebirth = function() return t("🏡 Willkommen auf deinem neuen Hof! +50 % Münzen", "🏡 Welcome to your new farm! +50% coins"), Ui.pink end,
	offline = function(a) return t(`Während du weg warst: +🪙 {Format.number(a.n)}`, `While you were away: +🪙 {Format.number(a.n)}`), Ui.violet end,
	nosave = function() return t("Speicher nicht erreichbar, diese Runde wird nicht gespeichert", "Saving is unavailable, this session won't be saved"), Ui.red end,
	pad = function(a)
		if a.kind == "decor" then
			return `✨ {Text.pick(Config.Decor[a.i].name)}! {t("+3 % Münzen", "+3% coins")}`, Ui.green
		end
		return if a.kind == "nest" then t("🪺 Neues Nest!", "🪺 New nest!") else t("✨ Neues Podest!", "✨ New stand!"), Ui.green
	end,
}
remotes:WaitForChild("Toast").OnClientEvent:Connect(function(kind: string, args: any)
	if kind == "coins" then
		Music.coins()
		local at = Yards.target("piggy")
		if at then
			local spot = camera:WorldToViewportPoint(at)
			Hud.coinBurst(Vector2.new(spot.X, spot.Y) / scale.Scale)
		end
		return
	end
	local make = TOASTS[kind]
	if make then
		if kind ~= "poor" and kind ~= "nonest" then
			Music.buy()
		end
		Hud.toast(make(args))
	end
end)

remotes:WaitForChild("Hatched").OnClientEvent:Connect(function(info)
	if info.nest then
		Yards.burst(info.nest, info.e)
	end
	if not Reveal.add(info) then
		Hud.toast(`🐣 {Windows.fullName(info.c, info.m)}`, Config.Rarities[Config.Creatures[info.c].rarity].color)
	end
end)
remotes:WaitForChild("Announce").OnClientEvent:Connect(function(info)
	if info.name ~= player.DisplayName then
		Hud.toast(t(`🎉 {info.name} hat {Windows.fullName(info.c, info.m)} ausgebrütet!`, `🎉 {info.name} hatched {Windows.fullName(info.c, info.m)}!`), Config.Rarities[Config.Creatures[info.c].rarity].color)
	end
end)
remotes:WaitForChild("Bought").OnClientEvent:Connect(Belt.bought)
remotes:WaitForChild("Trade").OnClientEvent:Connect(function(message)
	if message.kind == "request" then
		Windows.ask(message.name, function()
			send("tradeYes", message.id)
		end)
	elseif message.kind == "sent" then
		Hud.toast(t(`Anfrage an {message.name} geschickt`, `Request sent to {message.name}`), Ui.violet)
	else
		if message.kind == "done" then
			Hud.toast(t("🤝 Getauscht!", "🤝 Trade complete!"), Ui.green)
		elseif message.kind == "closed" then
			Hud.toast(t("Tausch abgebrochen", "Trade cancelled"), Ui.orange)
		end
		Windows.trade(message)
	end
end)

---------------------------------------------------------------- Wegweiser für die ersten Aufgaben

local arrowPart = Ui.new("Part", { Size = Vector3.one, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, Workspace)
local arrowGui = Ui.new("BillboardGui", { Size = UDim2.fromOffset(70, 70), AlwaysOnTop = true, LightInfluence = 0, Enabled = false }, arrowPart)
Ui.label(arrowGui, 0, 0, 70, 70, "⬇️", 54, nil, "Center")
local beamEnd = Ui.new("Attachment", {}, arrowPart)
local beam = Ui.new("Beam", {
	Attachment1 = beamEnd, Width0 = 0.5, Width1 = 1.2, FaceCamera = true, LightEmission = 0.6, Enabled = false,
	Color = ColorSequence.new(Ui.yellow, Ui.orange), Transparency = NumberSequence.new(0.35),
}, arrowPart)

local function guide(now: number)
	local quest = state and state.quest <= 7 and Config.Quests[state.quest]
	local target: Vector3? = nil
	if quest and quest.target then
		target = if quest.target == "pad" then Yards.padTarget(quest) else Yards.target(quest.target)
	end
	local character = player.Character
	local body = character and character:FindFirstChild("HumanoidRootPart")
	local start = body and body:FindFirstChild("RootAttachment")
	arrowGui.Enabled = target ~= nil
	beam.Enabled = target ~= nil and start ~= nil
	if target then
		arrowPart.CFrame = CFrame.new(target + Vector3.new(0, 1, 0))
		arrowGui.StudsOffsetWorldSpace = Vector3.new(0, 9 + math.sin(now * 5), 0)
		beam.Attachment0 = start
	end
end

---------------------------------------------------------------- Himmel bei Ereignissen

local tint = Ui.new("ColorCorrectionEffect", { Name = "Ereignis" }, Lighting)
local shownEvent: string? = nil
local function sky(id: string?)
	if id == shownEvent then
		return
	end
	shownEvent = id
	local color = Color3.new(1, 1, 1)
	for _, event in Config.Events do
		if event.id == id then
			color = Color3.new(1, 1, 1):Lerp(event.color, 0.22)
			Hud.toast(`{event.icon} {Text.pick(event.name)}! {Text.pick(event.text)}`, event.color)
		end
	end
	TweenService:Create(tint, TweenInfo.new(2), { TintColor = color }):Play()
end

---------------------------------------------------------------- jedes Bild

local slow = 0
local lastCoins = -1
RunService.RenderStepped:Connect(function(dt)
	local now = Workspace:GetServerTimeNow()
	Yards.step(dt, now, camera.CFrame.Position)
	Belt.step(dt, now)
	Hud.step(dt)
	guide(now % 1000)
	slow -= dt
	if slow > 0 then
		return
	end
	slow = 0.2
	local coins = money()
	if coins ~= lastCoins then
		lastCoins = coins
		Hud.setCoins(coins)
		Yards.setCoins(coins)
	end
	Belt.setCoins(coins)
	local income = own("Income") or 0
	Hud.setFarm(income, state)
	local event = belt:GetAttribute("Event")
	Hud.setEvent(event, belt:GetAttribute("Coming"), (belt:GetAttribute("Next") or now) - now)
	sky(event)
	if state then
		Hud.setQuest(state.quest, own("QuestDone") or 0, income)
		Hud.badge("upgrades", Hud.canUpgrade(state, coins))
		Hud.badge("rebirth", coins >= Economy.rebirthPrice(state.rebirths))
		local gift = state.daily
		local played = state.played + os.clock() - stateAt
		for i, minutes in Config.Gifts do
			gift = gift or (played >= minutes * 60 and not state.gifts[i] and not state.gifts[tostring(i)])
		end
		Hud.badge("gifts", gift)
	end
	if redraw then
		redraw = false
		Windows.redraw()
	end
	Windows.step()
end)
