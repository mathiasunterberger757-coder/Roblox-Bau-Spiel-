--!strict
-- Ladebildschirm, bis der eigene Hof bereit ist.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")

local MIN_SECONDS, MAX_SECONDS = 2, 20
local player = Players.LocalPlayer
local german = player.LocaleId:lower():sub(1, 2) == "de"

local gui = Instance.new("ScreenGui")
gui.Name = "Ladebildschirm"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.ResetOnSpawn = false
local back = Instance.new("CanvasGroup")
back.Size = UDim2.fromScale(1, 1)
back.BackgroundColor3 = Color3.new(1, 1, 1)
back.BorderSizePixel = 0
back.Parent = gui
local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Color = ColorSequence.new(Color3.fromRGB(96, 196, 255), Color3.fromRGB(255, 170, 214))
sky.Parent = back

local function text(content: string, y: number, h: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, y)
	l.Size = UDim2.fromScale(0.9, h)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color
	l.Text = content
	local edge = Instance.new("UIStroke")
	edge.Thickness = 4
	edge.Color = Color3.fromRGB(44, 32, 84)
	edge.Parent = l
	l.Parent = back
	return l
end
local egg = text("🥚", 0.36, 0.26, Color3.new(1, 1, 1))
text(if german then "BRÜTE EIN BRAINROT" else "SIT ON A BRAINROT EGG", 0.6, 0.13, Color3.fromRGB(255, 212, 66))
text(if german then "Tipp: Setz dich auf dein Ei, dann schlüpft es schneller!" else "Tip: sit on your egg to hatch it faster!", 0.74, 0.05, Color3.new(1, 1, 1))
gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

local start = os.clock()
while os.clock() - start < MIN_SECONDS or (not player:GetAttribute("Bereit") and os.clock() - start < MAX_SECONDS) do
	egg.Rotation = math.sin((os.clock() - start) * 9) * 12
	task.wait()
end
TweenService:Create(back, TweenInfo.new(0.5), { GroupTransparency = 1 }):Play()
task.wait(0.55)
gui:Destroy()
