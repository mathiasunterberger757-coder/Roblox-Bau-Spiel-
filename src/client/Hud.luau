--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Cars = require(script.Parent:WaitForChild("Cars"))
local Music = require(script.Parent:WaitForChild("Music"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)
local Theme = require(Shared.Theme)

local Hud = {}

local player = Players.LocalPlayer
local PURE = Color3.new(1, 1, 1)
local shownCash = 0
local lastPrices = "" -- letzter Stand der Preisliste

local gui: ScreenGui
local cashLabel: TextLabel
local coin: Frame
local rateLabel: TextLabel
local guestLabel: TextLabel
local floorLabel: TextLabel
local doneLabel: TextLabel
local pricePanel: Frame
local priceRows: { [string]: { row: Frame, state: TextLabel, price: TextLabel } } = {}
local goalIcon: TextLabel
local goalTitle: TextLabel
local goalLabel: TextLabel
local goalBar: Frame
local rebirthButton: TextButton
local toastFrame: Frame
local questTitle: TextLabel
local questLabel: TextLabel
local questCount: TextLabel
local questBar: Frame
local carButton: TextButton
local dailyPanel: Frame
local dailyButton: TextButton
local dailyTiles: { { face: Frame, amount: TextLabel, check: TextLabel, edge: UIStroke } } = {}
local dailyClosed = 0 -- Tag, den der Spieler schon weggeklickt oder abgeholt hat
local registerHolder: Frame
local registerLabel: TextLabel
local rushHolder: Frame
local rushLabel: TextLabel

----------------------------------------------------------------------
-- Bausteine

local function corner(parent: Instance, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

local function gradient(parent: Instance, from: Color3, to: Color3, rotation: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from, to)
	g.Rotation = rotation
	g.Parent = parent
end

local function neonEdge(parent: Instance, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = PURE
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	gradient(s, Theme.cyan, Theme.pink, 25)
end

local function frame(parent: Instance, size: UDim2, position: UDim2, color: Color3, radius: UDim?): Frame
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Parent = parent
	if radius then
		corner(f, radius)
	end
	return f
end

-- Karte mit Schatten, Verlauf und Neonrand
local function panel(parent: Instance, size: UDim2, position: UDim2, anchor: Vector2?): Frame
	local holder = frame(parent, size, position, Theme.black)
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = anchor or Vector2.zero
	local shadow = frame(holder, UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 5), Theme.black, UDim.new(0, 18))
	shadow.BackgroundTransparency = 0.55
	local face = frame(holder, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), PURE, UDim.new(0, 18))
	face.BackgroundTransparency = 0.04
	gradient(face, Color3.fromRGB(58, 46, 138), Color3.fromRGB(16, 15, 44), 80)
	neonEdge(face, 2)
	local shine = frame(face, UDim2.new(1, -20, 0, 2), UDim2.fromOffset(10, 4), PURE, UDim.new(1, 0))
	shine.BackgroundTransparency = 0.75
	return holder
end

local function label(parent: Instance, size: UDim2, position: UDim2, color: Color3, textSize: number, font: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = position
	l.Font = font or Enum.Font.FredokaOne
	l.TextColor3 = color
	l.TextSize = textSize
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Text = ""
	l.ZIndex = 3
	l.Parent = parent
	if textSize >= 18 then -- große Schrift mit dunkler Kontur
		local outline = Instance.new("UIStroke")
		outline.Color = Theme.night
		outline.Thickness = 1.6
		outline.Parent = l
	end
	return l
end

local function button(parent: Instance, size: UDim2, position: UDim2, from: Color3, to: Color3, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = PURE
	b.AutoButtonColor = true
	b.Font = Enum.Font.FredokaOne
	b.TextColor3 = Theme.night
	b.TextSize = 19
	b.Text = text
	b.ZIndex = 4
	b.Parent = parent
	corner(b, UDim.new(0, 14))
	gradient(b, from, to, 90)
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.night
	edge.Thickness = 2
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = b
	local scale = Instance.new("UIScale")
	scale.Parent = b
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	return b
end

----------------------------------------------------------------------

local function buildRebirthPanel(remote: RemoteEvent): Frame
	local holder = panel(gui, UDim2.fromOffset(400, 260), UDim2.fromScale(0.5, 0.46), Vector2.new(0.5, 0.5))
	holder.Visible = false
	local crown = label(holder, UDim2.new(1, 0, 0, 50), UDim2.fromOffset(0, 12), PURE, 42)
	crown.TextXAlignment = Enum.TextXAlignment.Center
	crown.Text = "👑"
	local title = label(holder, UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 62), Theme.goldLight, 28)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Text = "Neueröffnung"
	local text = label(holder, UDim2.new(1, -44, 0, 84), UDim2.fromOffset(22, 98), Theme.white, 17, Enum.Font.GothamMedium)
	text.TextWrapped = true
	text.TextTruncate = Enum.TextTruncate.None
	text.TextXAlignment = Enum.TextXAlignment.Center
	text.Text = `Du fängst mit einer neuen Arcade von vorne an. Geld und Gebäude sind weg, Autos und Garage bleiben. Dafür verdienst du für immer {Config.RebirthBonus * 100} % mehr.`
	local yes = button(holder, UDim2.fromOffset(172, 50), UDim2.new(0, 20, 1, -68), Theme.goldLight, Theme.gold, "Neu eröffnen")
	local no = button(holder, UDim2.fromOffset(172, 50), UDim2.new(1, -192, 1, -68), Theme.white, Theme.silver, "Lieber nicht")
	yes.Activated:Connect(function()
		remote:FireServer()
		holder.Visible = false
	end)
	no.Activated:Connect(function()
		holder.Visible = false
	end)
	return holder
end

local TOAST_ICONS: { [string]: string } = { neueroeffnung = "👑", auftrag = "🎯", tagesbonus = "🎁", fahrt = "🚗" }

local function buildDailyPanel(remote: RemoteEvent): Frame
	local holder = panel(gui, UDim2.fromOffset(700, 300), UDim2.fromScale(0.5, 0.46), Vector2.new(0.5, 0.5))
	holder.Visible = false
	local title = label(holder, UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 16), Theme.goldLight, 32)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Text = "🎁 Tagesbonus"
	local text = label(holder, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 56), Theme.white, 16, Enum.Font.GothamMedium)
	text.TextXAlignment = Enum.TextXAlignment.Center
	text.Text = "Komm jeden Tag wieder, dann wird der Bonus größer."
	for day = 1, #Config.Daily do
		local face = frame(holder, UDim2.fromOffset(86, 116), UDim2.fromOffset(26 + (day - 1) * 94, 94), PURE, UDim.new(0, 14))
		gradient(face, Theme.plumLight, Theme.night, 90)
		face.ZIndex = 3
		local edge = Instance.new("UIStroke")
		edge.Thickness = 2
		edge.Color = Theme.plumLight
		edge.Parent = face
		local head = label(face, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 6), Theme.white, 15)
		head.TextXAlignment = Enum.TextXAlignment.Center
		head.Text = `Tag {day}`
		local check = label(face, UDim2.new(1, 0, 0, 48), UDim2.fromOffset(0, 28), PURE, 36)
		check.TextXAlignment = Enum.TextXAlignment.Center
		local amount = label(face, UDim2.new(1, -6, 0, 24), UDim2.fromOffset(3, 84), Theme.goldLight, 16)
		amount.TextXAlignment = Enum.TextXAlignment.Center
		dailyTiles[day] = { face = face, amount = amount, check = check, edge = edge }
	end
	local claim = button(holder, UDim2.fromOffset(240, 52), UDim2.new(0.5, -120, 1, -70), Color3.fromRGB(150, 255, 180), Color3.fromRGB(40, 176, 96), "Abholen")
	claim.TextSize = 24
	claim.Activated:Connect(function()
		remote:FireServer()
		dailyClosed = player:GetAttribute("TagesTag") :: number? or 0
	end)
	local close = button(holder, UDim2.fromOffset(38, 38), UDim2.new(1, -50, 0, 12), Theme.white, Theme.silver, "X")
	close.Activated:Connect(function()
		dailyClosed = player:GetAttribute("TagesTag") :: number? or 0
	end)
	return holder
end

-- Liste aller Käufe mit Preis
local function buildPricePanel(): Frame
	local holder = panel(gui, UDim2.fromOffset(460, 520), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	holder.Visible = false
	local title = label(holder, UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 14), Theme.cyan, 30)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Text = "🛒 Preisliste"
	local close = button(holder, UDim2.fromOffset(38, 38), UDim2.new(1, -50, 0, 14), Theme.white, Theme.silver, "X")
	close.Activated:Connect(function()
		holder.Visible = false
	end)
	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -36, 1, -80)
	list.Position = UDim2.fromOffset(18, 64)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 8
	list.ScrollBarImageColor3 = Theme.cyan
	list.CanvasSize = UDim2.fromOffset(0, #Config.Items * 48)
	list.ZIndex = 3
	list.Parent = holder
	for i, item in Config.Items do
		local row = frame(list, UDim2.new(1, -16, 0, 42), UDim2.fromOffset(0, (i - 1) * 48), Theme.plumLight:Lerp(Theme.night, 0.45), UDim.new(0, 12))
		row.ZIndex = 3
		local icon = label(row, UDim2.fromOffset(36, 42), UDim2.fromOffset(8, 0), PURE, 24)
		icon.TextXAlignment = Enum.TextXAlignment.Center
		icon.Text = item.icon
		local name = label(row, UDim2.new(1, -200, 1, 0), UDim2.fromOffset(52, 0), Theme.white, 18)
		name.Text = item.name
		local price = label(row, UDim2.fromOffset(96, 42), UDim2.new(1, -144, 0, 0), Theme.goldLight, 18)
		price.TextXAlignment = Enum.TextXAlignment.Right
		price.Text = Format.money(item.price)
		local state = label(row, UDim2.fromOffset(34, 42), UDim2.new(1, -42, 0, 0), PURE, 20)
		state.TextXAlignment = Enum.TextXAlignment.Center
		priceRows[item.id] = { row = row, state = state, price = price }
	end
	return holder
end

function Hud.toast(kind: string, text: string)
	local isError = kind == "fehler"
	-- höchstens drei Meldungen zugleich, die älteste macht Platz
	local oldest: GuiObject? = nil
	local shown = 0
	for _, child in toastFrame:GetChildren() do
		if child:IsA("GuiObject") then
			shown += 1
			if not oldest or child.LayoutOrder < oldest.LayoutOrder then
				oldest = child
			end
		end
	end
	if oldest and shown >= 3 then
		oldest:Destroy()
	end
	local toast = frame(toastFrame, UDim2.fromOffset(400, if #text > 42 then 62 else 46), UDim2.fromScale(0, 0), PURE, UDim.new(0, 14))
	toast.LayoutOrder = math.floor(os.clock() * 100)
	gradient(toast, if isError then Color3.fromRGB(150, 34, 58) else Color3.fromRGB(70, 56, 168), Theme.night, 60)
	neonEdge(toast, 1.5)
	local icon = label(toast, UDim2.new(0, 40, 1, 0), UDim2.fromOffset(12, 0), PURE, 24)
	icon.Text = if isError then "⚠️" else TOAST_ICONS[kind] or "✨"
	local message = label(toast, UDim2.new(1, -66, 1, 0), UDim2.fromOffset(54, 0), Theme.white, 18)
	message.TextWrapped = true
	message.TextTruncate = Enum.TextTruncate.None
	message.Text = text
	local scale = Instance.new("UIScale")
	scale.Scale = 0.6
	scale.Parent = toast
	TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(if #text > 40 then 6 else 2.6, function()
		local tween = TweenService:Create(scale, TweenInfo.new(0.2), { Scale = 0 })
		tween.Completed:Connect(function()
			toast:Destroy()
		end)
		tween:Play()
	end)
	if not isError then
		Hud.confetti()
	end
end

-- Goldregen um die Spielfigur nach einem Kauf
function Hud.confetti()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(Theme.goldLight, Theme.pink)
	emitter.LightEmission = 0.8
	emitter.Size = NumberSequence.new(0.7, 0)
	emitter.Lifetime = NumberRange.new(0.8, 1.4)
	emitter.Speed = NumberRange.new(10, 18)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, -22, 0)
	emitter.Enabled = false
	emitter.Parent = root
	emitter:Emit(45)
	task.delay(2, function()
		emitter:Destroy()
	end)
end

-- "+120 $" steigt auf. Geklingelt wird nur beim Abholen an der Kasse.
function Hud.collected(position: Vector3, amount: number, register: boolean?)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = CFrame.new(position)
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromScale(8, 2)
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	board.MaxDistance = 120
	board.Parent = anchor
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = Theme.goldLight
	text.TextStrokeColor3 = Theme.night
	text.TextStrokeTransparency = 0.1
	text.Text = "+" .. Format.money(amount)
	text.Parent = board
	anchor.Parent = Workspace
	if register then
		Music.cash()
	end
	TweenService:Create(board, TweenInfo.new(1.1, Enum.EasingStyle.Quad), { StudsOffsetWorldSpace = Vector3.new(0, 4, 0) }):Play()
	local fade = TweenService:Create(text, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 })
	fade.Completed:Connect(function()
		anchor:Destroy()
	end)
	fade:Play()
end

function Hud.start(rebirthRemote: RemoteEvent, dailyRemote: RemoteEvent, carRemote: RemoteEvent)
	gui = Instance.new("ScreenGui")
	gui.Name = "ArcadeHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- alles skaliert mit der Bildschirmgröße
	local left = frame(gui, UDim2.fromOffset(300, 480), UDim2.fromOffset(16, 12), PURE)
	left.BackgroundTransparency = 1
	local scales: { UIScale } = {}
	local function scaled(target: Instance)
		local scale = Instance.new("UIScale")
		scale.Parent = target
		table.insert(scales, scale)
	end
	scaled(left)

	-- Geldkarte mit Münze
	local money = panel(left, UDim2.fromOffset(300, 112), UDim2.fromOffset(0, 0))
	coin = frame(money, UDim2.fromOffset(58, 58), UDim2.fromOffset(43, 41), PURE, UDim.new(1, 0))
	coin.AnchorPoint = Vector2.new(0.5, 0.5)
	coin.ZIndex = 3
	gradient(coin, Theme.goldLight, Theme.goldDeep, 60)
	local inner = frame(coin, UDim2.fromScale(0.78, 0.78), UDim2.fromScale(0.11, 0.11), PURE, UDim.new(1, 0))
	inner.ZIndex = 3
	gradient(inner, Theme.gold, Theme.goldLight, 60)
	local sign = label(coin, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Theme.goldDeep, 34)
	sign.TextXAlignment = Enum.TextXAlignment.Center
	sign.Text = "$"
	cashLabel = label(money, UDim2.fromOffset(204, 42), UDim2.fromOffset(84, 8), PURE, 38)
	gradient(cashLabel, Theme.goldLight, Theme.gold, 90)
	rateLabel = label(money, UDim2.fromOffset(204, 20), UDim2.fromOffset(84, 48), Theme.green, 16)
	local line = frame(money, UDim2.new(1, -32, 0, 1), UDim2.fromOffset(16, 77), Theme.gold)
	line.BackgroundTransparency = 0.6
	line.ZIndex = 3
	guestLabel = label(money, UDim2.fromOffset(90, 24), UDim2.fromOffset(16, 82), Theme.white, 16)
	floorLabel = label(money, UDim2.fromOffset(84, 24), UDim2.fromOffset(112, 82), Theme.white, 16)
	doneLabel = label(money, UDim2.fromOffset(90, 24), UDim2.fromOffset(202, 82), Theme.goldLight, 16)

	-- nächstes Ziel
	local goal = panel(left, UDim2.fromOffset(300, 82), UDim2.fromOffset(0, 126))
	goalIcon = label(goal, UDim2.fromOffset(44, 44), UDim2.fromOffset(14, 8), PURE, 34)
	goalIcon.TextXAlignment = Enum.TextXAlignment.Center
	goalTitle = label(goal, UDim2.fromOffset(220, 18), UDim2.fromOffset(68, 9), Theme.goldLight, 14)
	goalLabel = label(goal, UDim2.fromOffset(220, 24), UDim2.fromOffset(68, 27), Theme.white, 19)
	local track = frame(goal, UDim2.new(1, -28, 0, 14), UDim2.new(0, 14, 1, -24), Theme.night, UDim.new(1, 0))
	track.ZIndex = 3
	goalBar = frame(track, UDim2.fromScale(0, 1), UDim2.fromScale(0, 0), PURE, UDim.new(1, 0))
	goalBar.ZIndex = 3
	gradient(goalBar, Color3.fromRGB(150, 255, 180), Color3.fromRGB(40, 176, 96), 90)

	-- laufender Auftrag
	local quest = panel(left, UDim2.fromOffset(300, 82), UDim2.fromOffset(0, 222))
	local questIcon = label(quest, UDim2.fromOffset(44, 44), UDim2.fromOffset(14, 8), PURE, 32)
	questIcon.TextXAlignment = Enum.TextXAlignment.Center
	questIcon.Text = "🎯"
	questTitle = label(quest, UDim2.fromOffset(220, 18), UDim2.fromOffset(68, 9), Theme.pink, 14)
	questLabel = label(quest, UDim2.fromOffset(222, 24), UDim2.fromOffset(68, 27), Theme.white, 16)
	local questTrack = frame(quest, UDim2.new(1, -28, 0, 16), UDim2.new(0, 14, 1, -25), Theme.night, UDim.new(1, 0))
	questTrack.ZIndex = 3
	questBar = frame(questTrack, UDim2.fromScale(0, 1), UDim2.fromScale(0, 0), PURE, UDim.new(1, 0))
	questBar.ZIndex = 3
	gradient(questBar, Color3.fromRGB(255, 150, 210), Color3.fromRGB(200, 40, 130), 90)
	questCount = label(questTrack, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), PURE, 13)
	questCount.TextXAlignment = Enum.TextXAlignment.Center

	local priceButton = button(left, UDim2.fromOffset(300, 42), UDim2.fromOffset(0, 318), Theme.cyan, Color3.fromRGB(40, 140, 230), "🛒 Preisliste")
	priceButton.Activated:Connect(function()
		pricePanel.Visible = not pricePanel.Visible
		lastPrices = ""
	end)

	carButton = button(left, UDim2.fromOffset(300, 42), UDim2.fromOffset(0, 370), Theme.white, Theme.silver, "🚗 Auto zurückholen")
	carButton.Visible = false
	carButton.Activated:Connect(function()
		carRemote:FireServer()
	end)

	-- weggeklickter Tagesbonus bleibt abholbar
	dailyButton = button(left, UDim2.fromOffset(62, 62), UDim2.fromOffset(314, 0), Theme.goldLight, Theme.gold, "🎁")
	dailyButton.TextSize = 34
	dailyButton.Visible = false
	dailyButton.Activated:Connect(function()
		dailyClosed = 0
	end)

	-- was an der Kasse wartet, direkt neben der Geldkarte
	registerHolder = panel(left, UDim2.fromOffset(196, 44), UDim2.fromOffset(312, 68))
	registerLabel = label(registerHolder, UDim2.new(1, -20, 1, 0), UDim2.fromOffset(12, 0), Theme.goldLight, 18)
	registerHolder.Visible = false

	-- Musik an und aus
	local musicButton = button(gui, UDim2.fromOffset(46, 46), UDim2.new(1, -16, 1, -16), Theme.cyan, Color3.fromRGB(40, 140, 230), "🎵")
	musicButton.AnchorPoint = Vector2.new(1, 1)
	musicButton.TextSize = 24
	musicButton.Activated:Connect(function()
		local on = Music.toggle()
		musicButton.Text = if on then "🎵" else "🔇"
	end)

	-- Goldene Minute
	rushHolder = panel(gui, UDim2.fromOffset(430, 50), UDim2.new(0.5, 0, 0, 12), Vector2.new(0.5, 0))
	rushLabel = label(rushHolder, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Theme.goldLight, 20)
	rushLabel.TextXAlignment = Enum.TextXAlignment.Center
	rushHolder.Visible = false
	scaled(rushHolder)

	pricePanel = buildPricePanel()
	scaled(pricePanel)

	dailyPanel = buildDailyPanel(dailyRemote)
	scaled(dailyPanel)

	local dialog = buildRebirthPanel(rebirthRemote)
	scaled(dialog)
	rebirthButton = button(left, UDim2.fromOffset(300, 48), UDim2.fromOffset(0, 422), Theme.goldLight, Theme.gold, "Neueröffnung")
	rebirthButton.Visible = false
	rebirthButton.Activated:Connect(function()
		local cost = Economy.rebirthCost(player:GetAttribute("Neueroeffnungen") :: number? or 0)
		if (player:GetAttribute("Geld") :: number? or 0) >= cost then
			dialog.Visible = not dialog.Visible
		else
			Hud.toast("fehler", `Für die Neueröffnung brauchst du {Format.money(cost)}`)
		end
	end)

	toastFrame = frame(gui, UDim2.fromOffset(400, 220), UDim2.new(0.5, 0, 1, -120), PURE)
	toastFrame.AnchorPoint = Vector2.new(0.5, 1)
	toastFrame.BackgroundTransparency = 1
	scaled(toastFrame)
	local list = Instance.new("UIListLayout")
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = toastFrame

	local camera = Workspace.CurrentCamera
	local function layout()
		local size = camera.ViewportSize
		for _, scale in scales do
			scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 760), 0.55, 1.25)
		end
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
	layout()
end

local lastCash = 0

-- Preisliste und Fortschritt, nur wenn sich etwas geändert hat
local function updatePrices(cash: number)
	local bought = player:GetAttribute("Besitz") :: string? or ""
	local owned: { [string]: boolean } = {}
	local count = 0
	for id in bought:gmatch("[^,]+") do
		owned[id] = true
		count += 1
	end
	doneLabel.Text = `🏆 {math.floor(count / #Config.Items * 100)} %`
	local affordable = 0
	for _, item in Config.Items do
		if cash >= item.price then
			affordable += 1
		end
	end
	local key = `{bought}|{affordable}`
	if not pricePanel.Visible or key == lastPrices then
		return
	end
	lastPrices = key
	for _, item in Config.Items do
		local entry = priceRows[item.id]
		local ready = Economy.isAvailable(owned, item.id)
		entry.state.Text = if owned[item.id] then "✅" elseif ready then "🛒" else "🔒"
		entry.price.TextColor3 = if owned[item.id] then Theme.silver elseif cash >= item.price then Theme.green else Theme.goldLight
		entry.row.BackgroundTransparency = if owned[item.id] then 0.75 elseif ready then 0.1 else 0.45
	end
end

-- `goalPad`: günstigste offene Kaufplatte
function Hud.update(dt: number, goalPad: Instance?)
	local cash = player:GetAttribute("Geld") :: number? or 0
	if cash > lastCash then
		coin.Size = UDim2.fromOffset(68, 68) -- Münze hüpft bei Einnahmen
		TweenService:Create(coin, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(58, 58) }):Play()
	end
	lastCash = cash
	shownCash += (cash - shownCash) * math.min(1, dt * 10)
	if math.abs(cash - shownCash) < 1 then
		shownCash = cash
	end
	cashLabel.Text = Format.money(shownCash + 1e-6)
	rateLabel.Text = `▲ {Format.money(player:GetAttribute("ProMinute") :: number? or 0)} pro Minute`
	local guests = player:GetAttribute("Gaeste") :: number? or 0
	guestLabel.Text = `👥 {guests}`
	local waiting = player:GetAttribute("Kasse") :: number?
	registerHolder.Visible = waiting ~= nil
	registerLabel.Text = `💰 Kasse: {Format.money(waiting or 0)}`
	local floors = player:GetAttribute("Etagen") :: number? or 1
	floorLabel.Text = `🏢 {floors} / 4`

	updatePrices(cash)

	local rebirths = player:GetAttribute("Neueroeffnungen") :: number? or 0
	local rebirthCost = Economy.rebirthCost(rebirths)
	rebirthButton.Visible = player:GetAttribute("GoldeneFassade") == true
	rebirthButton.Text = `👑 Neueröffnung ({Format.money(rebirthCost)})`

	carButton.Visible = player:GetAttribute("HatAuto") == true

	local target = player:GetAttribute("AuftragZiel") :: number? or 1
	local value = player:GetAttribute("AuftragStand") :: number? or 0
	questTitle.Text = `AUFTRAG: +{Format.money(player:GetAttribute("AuftragLohn") :: number? or 0)}`
	questLabel.Text = player:GetAttribute("Auftrag") :: string? or ""
	questCount.Text = `{value} / {target}`
	questBar.Size = UDim2.fromScale(math.clamp(value / target, 0, 1), 1)

	local rush, seconds = Economy.rush(Workspace:GetServerTimeNow())
	rushHolder.Visible = rush or seconds < 15
	rushLabel.Text = if rush then `✨ GOLDENE MINUTE: doppelte Einnahmen! {math.ceil(seconds)} s` else `Goldene Minute in {math.ceil(seconds)} s`

	local day = player:GetAttribute("TagesTag") :: number? or 0
	if day == 0 then
		dailyClosed = 0
	end
	dailyPanel.Visible = day > 0 and dailyClosed ~= day and not Cars.driving()
	dailyButton.Visible = day > 0 and not dailyPanel.Visible
	if dailyPanel.Visible then
		local perMinute = player:GetAttribute("ProMinute") :: number? or 0
		for i, tile in dailyTiles do
			tile.amount.Text = Format.money(Economy.dailyReward(i, perMinute))
			tile.check.Text = if i < day then "✅" elseif i == #dailyTiles then "👑" else "💰"
			tile.edge.Color = if i == day then Theme.goldLight else Theme.plumLight
			tile.face.BackgroundTransparency = if i < day then 0.5 else 0
		end
	end

	local price, title, icon = nil :: number?, "Spielstand wird geladen", "⏳"
	if goalPad then
		price, title, icon = goalPad:GetAttribute("Kosten") :: number, goalPad:GetAttribute("Titel") :: string, goalPad:GetAttribute("Symbol") :: string
	elseif player:GetAttribute("Bereit") then
		price, title, icon = rebirthCost, "Neueröffnung", "👑"
	end
	goalIcon.Text = icon
	goalLabel.Text = title
	if price then
		goalTitle.Text = if cash >= price then "JETZT KAUFEN!" elseif cash + (waiting or 0) >= price then "HOL DEIN GELD AN DER KASSE!" else `NÄCHSTES ZIEL: {Format.money(price)}`
		goalBar.Size = UDim2.fromScale(math.clamp(cash / price, 0.04, 1), 1)
	else
		goalTitle.Text = "EINEN MOMENT"
		goalBar.Size = UDim2.fromScale(0, 1)
	end
end

return Hud
