--!strict
-- Eier auf dem Fließband. Jeder sieht seine eigene Fassung: Gekauftes fliegt ins Nest.
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Eggs = require(Shared:WaitForChild("Eggs"))
local Format = require(Shared:WaitForChild("Format"))
local Text = require(Shared:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Yards = require(script.Parent:WaitForChild("Yards"))
local t = Text.t

local Belt = {}
type View = { model: Model, root: BasePart, t: number, e: number, price: TextLabel, fly: number?, from: Vector3?, prompt: ProximityPrompt }
local views: { [string]: View } = {}
local arrows: { BasePart } = {}
local props: Folder
local SCALE = 0.82

local function add(egg: Instance, send: (string, any?) -> ())
	local e = egg:GetAttribute("Egg") :: number?
	if not e or views[egg.Name] then
		return
	end
	local info = Config.Eggs[e]
	local model = Eggs.make(info.id, SCALE)
	local root = model.PrimaryPart :: BasePart
	model.Parent = props
	local gui = Yards.billboard(root, 5.7, 6, 2, 120)
	Yards.line(gui, 0, 0.45, Text.pick(info.name), info.color:Lerp(Ui.white, 0.4))
	local price = Yards.line(gui, 0.45, 0.55, `💰 {Format.number(info.price)}`, Ui.yellow)
	local holder = Ui.new("Attachment", { Position = Vector3.new(0, 2, 0) }, root)
	local prompt = Yards.prompt(holder, `{t("Kaufen", "Buy")} 💰 {Format.number(info.price)}`, Text.pick(info.name), 15, function()
		send("buy", egg.Name)
	end)
	views[egg.Name] = { model = model, root = root, t = egg:GetAttribute("T") :: number, e = e, price = price, prompt = prompt }
end

function Belt.start(folder: Instance, send: (string, any?) -> ())
	props = Ui.new("Folder", { Name = "Bandansicht" }, Workspace)
	folder.ChildAdded:Connect(function(egg)
		add(egg, send)
	end)
	folder.ChildRemoved:Connect(function(egg)
		local view = views[egg.Name]
		if view and not view.fly then
			view.model:Destroy()
			views[egg.Name] = nil
		end
	end)
	for _, egg in folder:GetChildren() do
		add(egg, send)
	end
	-- helle Streifen zeigen die Laufrichtung
	for i = 1, 33 do
		arrows[i] = Ui.new("Part", {
			Size = Vector3.new(1.2, 0.05, 6.2), Color = Color3.fromRGB(128, 134, 172), Material = Enum.Material.SmoothPlastic, Anchored = true,
			CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
		}, props)
	end
end

function Belt.bought(id: string)
	local view = views[id]
	if view then
		view.fly = 0
		view.from = view.root.CFrame.Position
		view.prompt.Enabled = false
	end
end

function Belt.setCoins(coins: number)
	for _, view in views do
		local enough = coins >= Config.Eggs[view.e].price
		view.price.TextColor3 = if enough then Ui.yellow else Color3.fromRGB(255, 130, 130)
		-- zu teure Eier drängeln sich sonst vor das Ei, das man kaufen will
		view.prompt.Enabled = enough and not view.fly
	end
end

function Belt.step(dt: number, now: number)
	local parts, cframes = {}, {}
	local half = Config.BeltLength / 2
	for id, view in views do
		local x = -half + (now - view.t) * Config.BeltSpeed
		local cf = CFrame.new(x, 1.2, 0) * CFrame.Angles(math.sin(now * 5 + view.t) * 0.04, math.pi * 0.5, 0)
		if view.fly then
			view.fly += dt / 0.7
			local to = Yards.target("nest") or view.from :: Vector3
			local k = math.min(view.fly, 1)
			cf = CFrame.new((view.from :: Vector3):Lerp(to, k) + Vector3.new(0, math.sin(k * math.pi) * 16, 0)) * CFrame.Angles(k * 6, 0, 0)
			if k >= 1 then
				view.model:Destroy()
				views[id] = nil
				continue
			end
		end
		table.insert(parts, view.root)
		table.insert(cframes, cf)
	end
	for i, arrow in arrows do
		table.insert(parts, arrow)
		table.insert(cframes, CFrame.new(-half + (i * 10 + now * Config.BeltSpeed) % Config.BeltLength, 1.16, 0))
	end
	Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

return Belt
