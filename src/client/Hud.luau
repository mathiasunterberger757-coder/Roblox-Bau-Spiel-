--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)

local Hud = {}

local player = Players.LocalPlayer
local GOLD = Color3.fromRGB(250, 200, 80)
local GREEN = Color3.fromRGB(110, 235, 140)
local RED = Color3.fromRGB(255, 110, 120)
local WHITE = Color3.fromRGB(245, 242, 235)
local PANEL = Color3.fromRGB(38, 20, 54)

local shownCash = 0

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function label(parent: Instance, size: UDim2, position: UDim2, color: Color3, textSize: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = position
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = color
	l.TextSize = textSize
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = ""
	l.Parent = parent
	return l
end

local function button(parent: Instance, size: UDim2, position: UDim2, color: Color3, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = color
	b.Font = Enum.Font.FredokaOne
	b.TextColor3 = Color3.fromRGB(30, 18, 40)
	b.TextSize = 20
	b.Text = text
	b.Parent = parent
	corner(b, 10)
	return b
end

local gui: ScreenGui
local cashLabel: TextLabel
local rateLabel: TextLabel
local guestLabel: TextLabel
local goalLabel: TextLabel
local goalBar: Frame
local rebirthButton: TextButton
local toastFrame: Frame

local function sound(pitch: number)
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- liegt jedem Roblox-Client bei
	s.Volume = 0.35
	s.PlaybackSpeed = pitch
	s.Parent = gui
	s.Ended:Connect(function()
		s:Destroy()
	end)
	s:Play()
end

local function buildRebirthPanel(remote: RemoteEvent): Frame
	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.45)
	panel.Size = UDim2.fromOffset(340, 210)
	panel.BackgroundColor3 = PANEL
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 16)
	stroke(panel, GOLD)
	local title = label(panel, UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 12), GOLD, 26)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Text = "Neueröffnung"
	local text = label(panel, UDim2.new(1, -32, 0, 88), UDim2.fromOffset(16, 50), WHITE, 17)
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Center
	text.Text = `Du fängst mit einem neuen Casino von vorne an. Geld und Gebäude sind weg, dafür verdienst du für immer {Config.RebirthBonus * 100} % mehr.`
	local yes = button(panel, UDim2.fromOffset(148, 46), UDim2.new(0, 16, 1, -60), GREEN, "Neu eröffnen")
	local no = button(panel, UDim2.fromOffset(148, 46), UDim2.new(1, -164, 1, -60), WHITE, "Lieber nicht")
	yes.Activated:Connect(function()
		remote:FireServer()
		panel.Visible = false
	end)
	no.Activated:Connect(function()
		panel.Visible = false
	end)
	return panel
end

function Hud.toast(kind: string, text: string)
	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.fromOffset(340, 38)
	toast.BackgroundColor3 = PANEL
	toast.BackgroundTransparency = 0.1
	toast.Font = Enum.Font.FredokaOne
	toast.TextColor3 = if kind == "fehler" then RED elseif kind == "neueroeffnung" then GOLD else GREEN
	toast.TextSize = 18
	toast.TextWrapped = true
	toast.AutomaticSize = Enum.AutomaticSize.Y
	toast.Text = text
	toast.LayoutOrder = math.floor(os.clock() * 100)
	toast.Parent = toastFrame
	corner(toast, 10)
	sound(if kind == "fehler" then 0.6 else 1.4)
	task.delay(if #text > 40 then 6 else 2.5, function()
		local tween = TweenService:Create(toast, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 })
		tween.Completed:Connect(function()
			toast:Destroy()
		end)
		tween:Play()
	end)
end

-- "+120 $" steigt über dem Gerät auf
function Hud.collected(position: Vector3, amount: number)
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
	board.Parent = anchor
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextColor3 = GREEN
	text.TextStrokeTransparency = 0.3
	text.Text = "+" .. Format.money(amount)
	text.Parent = board
	anchor.Parent = Workspace
	sound(1.8)
	TweenService:Create(board, TweenInfo.new(1.1), { StudsOffsetWorldSpace = Vector3.new(0, 4, 0) }):Play()
	local fade = TweenService:Create(text, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 })
	fade.Completed:Connect(function()
		anchor:Destroy()
	end)
	fade:Play()
end

function Hud.start(rebirthRemote: RemoteEvent)
	gui = Instance.new("ScreenGui")
	gui.Name = "CasinoHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local box = Instance.new("Frame")
	box.Position = UDim2.new(0, 14, 0, 14)
	box.Size = UDim2.fromOffset(220, 96)
	box.BackgroundColor3 = PANEL
	box.BackgroundTransparency = 0.1
	box.Parent = gui
	corner(box, 14)
	stroke(box, GOLD)
	cashLabel = label(box, UDim2.new(1, -28, 0, 36), UDim2.fromOffset(14, 8), GOLD, 30)
	rateLabel = label(box, UDim2.new(1, -28, 0, 20), UDim2.fromOffset(14, 44), GREEN, 16)
	guestLabel = label(box, UDim2.new(1, -28, 0, 20), UDim2.fromOffset(14, 66), WHITE, 16)

	local goal = Instance.new("Frame")
	goal.AnchorPoint = Vector2.new(0.5, 0)
	goal.Position = UDim2.new(0.5, 0, 0, 14)
	goal.Size = UDim2.fromOffset(300, 46)
	goal.BackgroundColor3 = PANEL
	goal.BackgroundTransparency = 0.1
	goal.Parent = gui
	corner(goal, 12)
	goalLabel = label(goal, UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 4), WHITE, 16)
	goalLabel.TextXAlignment = Enum.TextXAlignment.Center
	goalLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 12, 1, -15)
	track.Size = UDim2.new(1, -24, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(80, 56, 100)
	track.Parent = goal
	corner(track, 4)
	goalBar = Instance.new("Frame")
	goalBar.Size = UDim2.fromScale(0, 1)
	goalBar.BackgroundColor3 = GREEN
	goalBar.Parent = track
	corner(goalBar, 4)

	-- auf kleinen Bildschirmen wandert das Ziel unter die Geldanzeige
	local camera = Workspace.CurrentCamera
	local function layout()
		if camera.ViewportSize.X < 800 then
			goal.AnchorPoint = Vector2.zero
			goal.Position = UDim2.fromOffset(14, 118)
			goal.Size = UDim2.fromOffset(220, 46)
			goalLabel.TextSize = 13
		else
			goal.AnchorPoint = Vector2.new(0.5, 0)
			goal.Position = UDim2.new(0.5, 0, 0, 14)
			goal.Size = UDim2.fromOffset(300, 46)
			goalLabel.TextSize = 16
		end
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
	layout()

	toastFrame = Instance.new("Frame")
	toastFrame.AnchorPoint = Vector2.new(0.5, 1)
	toastFrame.Position = UDim2.new(0.5, 0, 1, -110)
	toastFrame.Size = UDim2.fromOffset(340, 200)
	toastFrame.BackgroundTransparency = 1
	toastFrame.Parent = gui
	local list = Instance.new("UIListLayout")
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = toastFrame

	local panel = buildRebirthPanel(rebirthRemote)
	rebirthButton = button(gui, UDim2.fromOffset(220, 42), UDim2.fromOffset(14, 172), GOLD, "Neueröffnung")
	rebirthButton.TextSize = 17
	rebirthButton.Visible = false
	rebirthButton.Activated:Connect(function()
		local rebirths = player:GetAttribute("Neueroeffnungen") :: number? or 0
		local cost = Economy.rebirthCost(rebirths)
		local cash = player:GetAttribute("Geld") :: number? or 0
		if cash >= cost then
			panel.Visible = not panel.Visible
		else
			Hud.toast("fehler", `Für die Neueröffnung brauchst du {Format.money(cost)}`)
		end
	end)
end

-- `goalPad`: günstigste offene Kaufplatte
function Hud.update(dt: number, goalPad: Instance?)
	local cash = player:GetAttribute("Geld") :: number? or 0
	shownCash += (cash - shownCash) * math.min(1, dt * 10)
	if math.abs(cash - shownCash) < 1 then
		shownCash = cash
	end
	cashLabel.Text = Format.money(shownCash + 1e-6)
	rateLabel.Text = `ca. {Format.money(player:GetAttribute("ProMinute") :: number? or 0)} pro Minute`
	guestLabel.Text = `{player:GetAttribute("Gaeste") or 0} Gäste im Casino`

	local rebirths = player:GetAttribute("Neueroeffnungen") :: number? or 0
	rebirthButton.Visible = player:GetAttribute("GoldeneFassade") == true
	rebirthButton.Text = `Neueröffnung ({Format.money(Economy.rebirthCost(rebirths))})`

	if goalPad then
		local price = goalPad:GetAttribute("Kosten") :: number
		goalLabel.Text = if cash >= price
			then `Jetzt kaufen: {goalPad:GetAttribute("Titel")}!`
			else `Nächstes Ziel: {goalPad:GetAttribute("Titel")} ({Format.money(price)})`
		goalBar.Size = UDim2.fromScale(math.clamp(cash / price, 0, 1), 1)
	elseif player:GetAttribute("Bereit") then
		local cost = Economy.rebirthCost(rebirths)
		goalLabel.Text = `Nächstes Ziel: Neueröffnung ({Format.money(cost)})`
		goalBar.Size = UDim2.fromScale(math.clamp(cash / cost, 0, 1), 1)
	else
		goalLabel.Text = "Spielstand wird geladen ..."
		goalBar.Size = UDim2.fromScale(0, 1)
	end
end

return Hud
