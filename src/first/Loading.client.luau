--!strict
-- Ladebildschirm: Hintergrundbild und Balken, bis die eigene Arcade steht.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- bilder/Hintergrundbild.png, bei Roblox hochgeladen
local IMAGE = "rbxassetid://96065399343981"
local MIN_SECONDS, MAX_SECONDS = 3, 20

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Ladebildschirm"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.ResetOnSpawn = false

local back = Instance.new("CanvasGroup")
back.Size = UDim2.fromScale(1, 1)
back.BackgroundTransparency = 1
back.BorderSizePixel = 0
back.Parent = gui
-- eigener Rahmen für den Verlauf, auf der Gruppe würde er auch das Bild einfärben
local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.new(1, 1, 1)
backdrop.BorderSizePixel = 0
backdrop.Parent = back
local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Color = ColorSequence.new(Color3.fromRGB(22, 14, 74), Color3.fromRGB(150, 50, 190))
sky.Parent = backdrop

if IMAGE == "" then
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(0.8, 0.2)
	title.Position = UDim2.fromScale(0.1, 0.32)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.LuckiestGuy
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 214, 74)
	title.Text = "ARCADE TYCOON"
	title.Parent = back
else
	local picture = Instance.new("ImageLabel")
	picture.Size = UDim2.fromScale(1, 1)
	picture.BackgroundTransparency = 1
	picture.ScaleType = Enum.ScaleType.Crop
	picture.Image = IMAGE
	picture.Parent = back
end

local track = Instance.new("Frame")
track.AnchorPoint = Vector2.new(0.5, 1)
track.Position = UDim2.new(0.5, 0, 1, -36)
track.Size = UDim2.new(0.6, 0, 0, 26)
track.BackgroundColor3 = Color3.fromRGB(18, 12, 48)
track.Parent = back
local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(0.05, 1)
bar.BackgroundColor3 = Color3.new(1, 1, 1)
bar.Parent = track
local shine = Instance.new("UIGradient")
shine.Color = ColorSequence.new(Color3.fromRGB(64, 214, 255), Color3.fromRGB(255, 92, 190))
shine.Parent = bar
for _, frame in { track, bar } do
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
end
local edge = Instance.new("UIStroke")
edge.Color = Color3.new(1, 1, 1)
edge.Thickness = 3
edge.Parent = track
local text = Instance.new("TextLabel")
text.Size = UDim2.fromScale(1, 1)
text.BackgroundTransparency = 1
text.Font = Enum.Font.FredokaOne
text.TextSize = 18
text.TextColor3 = Color3.new(1, 1, 1)
text.TextStrokeTransparency = 0.4
text.Text = "Deine Arcade wird aufgebaut …"
text.Parent = track

gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

local function fill(share: number, seconds: number)
	TweenService:Create(bar, TweenInfo.new(seconds, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(share, 1) }):Play()
end

local start = os.clock()
fill(0.85, MIN_SECONDS)
if IMAGE ~= "" then
	task.spawn(function()
		ContentProvider:PreloadAsync({ back })
	end)
end
local function ready(): boolean
	return game:IsLoaded() and Workspace:FindFirstChild("Arcade_" .. player.UserId) ~= nil
end
while os.clock() - start < MIN_SECONDS or (not ready() and os.clock() - start < MAX_SECONDS) do
	task.wait(0.1)
end
fill(1, 0.3)
task.wait(0.35)
TweenService:Create(back, TweenInfo.new(0.6), { GroupTransparency = 1 }):Play()
task.wait(0.7)
gui:Destroy()
