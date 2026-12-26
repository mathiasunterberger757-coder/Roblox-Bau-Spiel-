--!strict
-- Großer Auftritt für frisch geschlüpfte Kreaturen.
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Format = require(Shared:WaitForChild("Format"))
local Text = require(Shared:WaitForChild("Text"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Music = require(script.Parent:WaitForChild("Music"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local t = Text.t

local Reveal = {}
local root: Frame
local queue: { any } = {}
local open: Frame? = nil

function Reveal.init(parent: Frame)
	root = parent
end

local nextOne: () -> ()

local function show(info: any)
	local creature = Config.Creatures[info.c]
	local rarity = Config.Rarities[creature.rarity]
	local mutation = info.m and Config.Mutations[info.m]
	local color = if mutation then mutation.color else rarity.color
	local big = creature.rarity >= 4 or mutation ~= nil
	local holder: TextButton = Ui.new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromOffset(420, 430), BackgroundTransparency = 1, ZIndex = 20,
	}, root)
	open = holder :: any
	-- Strahlen
	local rays = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(210, 180), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, holder)
	for i = 0, if big then 11 else 7 do
		local ray = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(if big then 660 else 460, 34),
			Rotation = i * (if big then 15 else 22.5), BackgroundColor3 = color, BackgroundTransparency = 0.35, BorderSizePixel = 0,
		}, rays)
		Ui.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }) }, ray)
	end
	TweenService:Create(rays, TweenInfo.new(4, Enum.EasingStyle.Linear), { Rotation = 90 }):Play()
	local card = Ui.card(holder, 60, 30, 300, 380, Ui.white, 28)
	Ui.shade(card, color)
	local pic = Ui.new("Frame", { Position = UDim2.fromOffset(20, 16), Size = UDim2.fromOffset(260, 214), BackgroundTransparency = 1 }, card)
	Icons.creature(pic, info.c, info.m)
	if info.new then
		local tag = Ui.card(card, 206, -14, 108, 42, Ui.red, 20)
		tag.Rotation = 9
		Ui.label(tag, 0, 0, 108, 42, t("NEU!", "NEW!"), 26, Ui.white, "Center", true)
	end
	if info.s > 0 then
		Ui.label(card, 0, 8, 300, 30, string.rep("⭐", info.s), 26, nil, "Center")
	end
	Ui.fit(Ui.label(card, 10, 230, 280, 36, creature.name, 28, Ui.white, "Center", true), 28)
	Ui.fit(Ui.label(card, 10, 266, 280, 30, (if mutation then Text.pick(mutation.name) .. " · " else "") .. Text.pick(rarity.name), 23, Ui.white, "Center", true), 23)
	Ui.label(card, 10, 298, 280, 34, `🪙 {Format.number(Economy.itemIncome(info))}/s`, 26, Ui.white, "Center", true)
	if info.fused then
		Ui.label(card, 10, 336, 280, 28, t("Verschmolzen!", "Fused!"), 20, Ui.white, "Center", true)
	else
		Ui.label(card, 10, 336, 280, 28, t("Grundchance ", "Base chance ") .. Format.percent(creature.chance * (if mutation then mutation.chance else 1)), 18, Ui.white, "Center", true)
	end
	Ui.pop(holder, 0.2)
	Music.hatch(creature.rarity + (if mutation then mutation.order else 0))
	local done = false
	local function finish()
		if done then
			return
		end
		done = true
		holder:Destroy()
		open = nil
		nextOne()
	end
	holder.Activated:Connect(finish)
	task.delay(if big then 3.2 else 1.9, finish)
end

function nextOne()
	local info = table.remove(queue, 1)
	if info then
		show(info)
	end
end

-- Bekannte gewöhnliche Kreaturen bekommen nur eine kurze Meldung, sonst nervt es
function Reveal.add(info: any): boolean
	if not info.new and not info.m and not info.fused and Config.Creatures[info.c].rarity <= 2 then
		Music.hatch(1)
		return false
	end
	if #queue < 4 then
		table.insert(queue, info)
	end
	if not open then
		nextOne()
	end
	return true
end

return Reveal
