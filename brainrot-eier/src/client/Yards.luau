--!strict
-- Baut die Höfe beim Spieler auf: Nester, Eier, Kreaturen, Deko, Kaufplatten, Schilder.
-- Der Server verschickt nur Attribute, so bleibt alles flüssig.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Build = require(Shared:WaitForChild("Build"))
local Config = require(Shared:WaitForChild("Config"))
local Creatures = require(Shared:WaitForChild("Creatures"))
local Economy = require(Shared:WaitForChild("Economy"))
local Eggs = require(Shared:WaitForChild("Eggs"))
local Format = require(Shared:WaitForChild("Format"))
local Props = require(Shared:WaitForChild("Props"))
local Text = require(Shared:WaitForChild("Text"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local t = Text.t

local Yards = {}

type Mover = { root: BasePart, base: CFrame, kind: string, phase: number, nest: NestView? }
type NestView = {
	folder: Instance, model: Model?, info: BillboardGui?, bar: Frame?, text: TextLabel?, prompt: ProximityPrompt?,
	mover: Mover?, sparks: ParticleEmitter?, ready: boolean, i: number, yard: Yard,
}
type Yard = {
	folder: Instance, cf: CFrame, nr: number, props: Folder, nests: { NestView }, stands: { Model? }, creatures: { Mover? },
	decor: number, standCount: number, nestCount: number, gate: TextLabel, sub: TextLabel, bank: TextLabel, padFolder: Folder, mine: boolean,
}
local yards: { Yard } = {}
local movers: { [Mover]: boolean } = {}
local send: (string, any?, any?) -> ()
local player = Players.LocalPlayer
Yards.own = nil :: Yard?

-- Schwebeschild; Größe in Studs, damit es in der Ferne kleiner wird
function Yards.billboard(parent: BasePart, height: number, w: number, h: number, distance: number): BillboardGui
	return Ui.new("BillboardGui", {
		Size = UDim2.fromScale(w, h), StudsOffsetWorldSpace = Vector3.new(0, height, 0), MaxDistance = distance, DistanceLowerLimit = 22, LightInfluence = 0, AlwaysOnTop = false,
	}, parent)
end

function Yards.line(gui: Instance, y: number, h: number, text: string, color: Color3): TextLabel
	local l = Ui.label(gui, 0, 0, 0, 0, text, 20, color, "Center", true)
	l.Position = UDim2.fromScale(0, y)
	l.Size = UDim2.fromScale(1, h)
	l.TextScaled = true
	return l
end

function Yards.prompt(parent: Instance, action: string, object: string, distance: number, onUse: () -> ()): ProximityPrompt
	local prompt = Ui.new("ProximityPrompt", {
		ActionText = action, ObjectText = object, MaxActivationDistance = distance, HoldDuration = 0, RequiresLineOfSight = false, KeyboardKeyCode = Enum.KeyCode.E,
	}, parent)
	prompt.Triggered:Connect(onUse)
	return prompt
end

---------------------------------------------------------------- Kreaturen

local function drawStand(yard: Yard, i: number)
	local folder = yard.folder:FindFirstChild("S" .. i) :: Instance
	local c = folder:GetAttribute("C") :: string?
	local old = yard.creatures[i]
	if old then
		movers[old] = nil
		if old.root.Parent then
			old.root.Parent:Destroy()
		end
		yard.creatures[i] = nil
	end
	local oldStand = yard.stands[i]
	if oldStand then
		oldStand:Destroy()
		yard.stands[i] = nil
	end
	if i > yard.standCount then
		return
	end
	local creature = c and Config.Creatures[c]
	local color = if creature then Config.Rarities[creature.rarity].color else Ui.gray
	local at = yard.cf * CFrame.new(Config.standAt(i))
	local stand = Props.stand(color)
	stand:PivotTo(at)
	stand.Parent = yard.props
	yard.stands[i] = stand
	if not c or not creature then
		return
	end
	local m, s = folder:GetAttribute("M") :: string?, folder:GetAttribute("Stars") :: number? or 0
	local scale = 1 + s * 0.14
	local model = Creatures.make(c, scale, m)
	local root = model.PrimaryPart :: BasePart
	local base = at * CFrame.new(0, 1.05, 0)
	root.CFrame = base
	model.Parent = yard.props
	local mover: Mover = { root = root, base = base, kind = "creature", phase = i * 1.7, nest = nil }
	movers[mover] = true
	yard.creatures[i] = mover
	local gui = Yards.billboard(root, 6 * scale, 7, 2.2, 70)
	local mutation = m and Config.Mutations[m]
	Yards.line(gui, 0, 0.36, creature.name, if mutation then mutation.color else color:Lerp(Ui.white, 0.35))
	Yards.line(gui, 0.36, 0.3, (if mutation then Text.pick(mutation.name) .. " " else "") .. string.rep("⭐", s), Ui.white)
	Yards.line(gui, 0.66, 0.34, `💰 {Format.rate(Economy.itemIncome({ u = 0, c = c, m = m, s = s }))}/s`, Ui.yellow)
end

---------------------------------------------------------------- Nester

local function clearNest(nest: NestView)
	if nest.mover then
		movers[nest.mover] = nil
	end
	if nest.model then
		nest.model:Destroy()
	end
	nest.model, nest.mover, nest.info, nest.prompt, nest.sparks = nil, nil, nil, nil, nil
end

local function drawNest(nest: NestView)
	clearNest(nest)
	local e = nest.folder:GetAttribute("Egg") :: number?
	if not e then
		return
	end
	local egg = Config.Eggs[e]
	local model = Eggs.make(egg.id)
	local root = model.PrimaryPart :: BasePart
	local base = nest.yard.cf * CFrame.new(Config.nestAt(nest.i) + Vector3.new(0, 0.4, 0))
	root.CFrame = base
	model.Parent = nest.yard.props
	nest.model = model
	nest.ready = false
	nest.mover = { root = root, base = base, kind = "egg", phase = nest.i, nest = nest }
	movers[nest.mover :: Mover] = true
	local gui = Yards.billboard(root, 6.6, 5.4, 1.7, 80)
	nest.info = gui
	nest.text = Yards.line(gui, 0, 0.58, "", Ui.white)
	local back = Ui.new("Frame", { Position = UDim2.fromScale(0.05, 0.64), Size = UDim2.fromScale(0.9, 0.3), BackgroundColor3 = Ui.ink, BorderSizePixel = 0 }, gui)
	Ui.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, back)
	nest.bar = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.orange, BorderSizePixel = 0 }, back)
	Ui.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, nest.bar)
	local holder = Ui.new("Attachment", { Position = Vector3.new(0, 2.5, 0) }, root)
	nest.sparks = Ui.new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 170, 60)), Rate = 0,
		Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.5, 0), LightEmission = 0.7,
	}, holder)
	nest.prompt = Yards.prompt(holder, t("Draufsetzen", "Sit on it"), Text.pick(egg.name), 9, function()
		if nest.ready then
			send("crack", nest.i)
		else
			send("sit", nest.yard.nr, nest.i)
		end
	end)
end

-- Schalen fliegen weg
function Yards.burst(i: number, e: number)
	local yard = Yards.own
	if not yard then
		return
	end
	local color = Eggs.Colors[Config.Eggs[e].id]
	local at = yard.cf * CFrame.new(Config.nestAt(i) + Vector3.new(0, 2.5, 0))
	for k = 1, 12 do
		local a = k * math.pi / 6
		local part = Ui.new("WedgePart", {
			Size = Vector3.new(0.3, 1, 1.1), Color = color, Material = Enum.Material.SmoothPlastic, CanCollide = false, CastShadow = false,
			CFrame = at * CFrame.Angles(a, a * 2, 0) * CFrame.new(0, 0, 0.8),
		}, Workspace)
		part.AssemblyLinearVelocity = Vector3.new(math.cos(a) * 22, 32 + k % 3 * 8, math.sin(a) * 22)
		part.AssemblyAngularVelocity = Vector3.new(k, 12, -k)
		task.delay(1.4, function()
			part:Destroy()
		end)
	end
end

---------------------------------------------------------------- Kaufplatten (nur im eigenen Hof)

local padLabels: { { label: TextLabel, price: number, top: BasePart } } = {}
local function drawPads(yard: Yard)
	yard.padFolder:ClearAllChildren()
	padLabels = {}
	local pads: { { kind: string, at: Vector3, price: number, name: string } } = {}
	local price = Economy.nestPrice(yard.nestCount)
	if price then
		table.insert(pads, { kind = "nest", at = Config.nestAt(yard.nestCount + 1), price = price, name = t("🥚 Nest", "🥚 Nest") })
	end
	price = Economy.standPrice(yard.standCount)
	if price then
		table.insert(pads, { kind = "stand", at = Config.standAt(yard.standCount + 1), price = price, name = t("Podest", "Stand") })
	end
	local decor = Config.Decor[yard.decor + 1]
	if decor then
		table.insert(pads, { kind = "decor", at = Vector3.new(decor.x, 0.5, decor.z), price = decor.price, name = Text.pick(decor.name) })
	end
	for _, pad in pads do
		local b = Build.new("Platte", 1)
		b:cyl(0, 0.12, 0, 0.24, 5.6, Ui.white)
		local top = b:cyl(0, 0.2, 0, 0.24, 4.9, Ui.green)
		local model = b:finish()
		b.root.CFrame = yard.cf * CFrame.new(pad.at)
		model.Parent = yard.padFolder
		local gui = Yards.billboard(b.root, 3.4, 6.6, 2.6, 90)
		Yards.line(gui, 0, 0.36, pad.name, Ui.white)
		if pad.kind == "decor" then
			Yards.line(gui, 0.34, 0.24, t("+3 % Münzen", "+3% coins"), Ui.green:Lerp(Ui.white, 0.4))
		end
		local label = Yards.line(gui, 0.58, 0.42, `💰 {Format.number(pad.price)}`, Ui.yellow)
		table.insert(padLabels, { label = label, price = pad.price, top = top })
	end
end

function Yards.setCoins(coins: number)
	for _, pad in padLabels do
		local ok = coins >= pad.price
		pad.label.TextColor3 = if ok then Ui.yellow else Color3.fromRGB(255, 130, 130)
		pad.top.Color = if ok then Ui.green else Ui.gray
	end
end

---------------------------------------------------------------- ganzer Hof

local function drawCounts(yard: Yard)
	local f = yard.folder
	local stands, nests, decor = f:GetAttribute("Stands") or 0, f:GetAttribute("Nests") or 0, f:GetAttribute("Decor") or 0
	local changed = false
	if stands ~= yard.standCount then
		local from, to = math.min(stands, yard.standCount), math.max(stands, yard.standCount)
		yard.standCount = stands
		for i = from + 1, to do
			drawStand(yard, i)
		end
		changed = true
	end
	if nests ~= yard.nestCount then
		for _, child in yard.props:GetChildren() do
			local nr = child.Name == "Nest" and child:GetAttribute("Nr")
			if nr and nr > nests then
				child:Destroy()
			end
		end
		for i = yard.nestCount + 1, nests do
			local model = Eggs.nest()
			model:SetAttribute("Nr", i)
			model:PivotTo(yard.cf * CFrame.new(Config.nestAt(i)))
			model.Parent = yard.props
		end
		yard.nestCount = nests
		changed = true
	end
	if decor ~= yard.decor then
		for _, child in yard.props:GetChildren() do
			local nr = child:GetAttribute("Deko")
			if nr and nr > decor then
				child:Destroy()
			end
		end
		for i = yard.decor + 1, decor do
			local entry = Config.Decor[i]
			local model = Props.decor(entry.id)
			model:SetAttribute("Deko", i)
			model:PivotTo(yard.cf * CFrame.new(entry.x, 0.42, entry.z) * CFrame.Angles(0, math.rad(entry.turn), 0))
			model.Parent = yard.props
		end
		yard.decor = decor
		changed = true
	end
	if yard.mine and changed then
		drawPads(yard)
	end
end

local function drawSign(yard: Yard)
	local f = yard.folder
	local name = f:GetAttribute("OwnerName") :: string?
	yard.gate.Text = name or t("Freier Hof", "Free farm")
	yard.sub.Text = if name
		then `💰 {Format.rate(f:GetAttribute("Income") or 0)}/s   📖 {f:GetAttribute("Found") or 0}/{#Config.CreatureOrder}   🏡 {f:GetAttribute("Rebirths") or 0}`
		else ""
	yard.bank.Text = if name then `💰 {Format.number(f:GetAttribute("Bank") or 0)}` else ""
end

local function newYard(folder: Instance): Yard
	local nr = folder:GetAttribute("Nr") :: number
	local cf = Config.plotAt(nr)
	local props = Ui.new("Folder", { Name = "Ansicht" .. nr }, Workspace)
	local gate = Props.gate(Config.PlotColors[nr])
	gate:PivotTo(cf * CFrame.new(0, 0, -Config.PlotSize.Z / 2))
	local sign = gate:FindFirstChild("Schild") :: BasePart
	gate.Parent = props
	local labels = {}
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Ui.new("SurfaceGui", { Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, MaxDistance = 260 }, sign)
		table.insert(labels, Yards.line(gui, 0.04, 0.56, "", Ui.white))
		table.insert(labels, Yards.line(gui, 0.62, 0.32, "", Ui.white))
	end
	-- Rückseite zeigt immer dasselbe wie vorne
	for i = 1, 2 do
		labels[i]:GetPropertyChangedSignal("Text"):Connect(function()
			labels[i + 2].Text = labels[i].Text
		end)
	end
	local piggy = Props.piggy()
	piggy:PivotTo(cf * CFrame.new(Config.PiggyAt) * CFrame.Angles(0, 0.35, 0))
	piggy.Parent = props
	local bank = Yards.line(Yards.billboard(piggy.PrimaryPart :: BasePart, 7.6, 8, 2, 110), 0, 1, "", Ui.yellow)
	local yard: Yard = {
		folder = folder, cf = cf, nr = nr, props = props, nests = {}, stands = {}, creatures = {}, decor = 0, standCount = 0, nestCount = 0,
		gate = labels[1], sub = labels[2], bank = bank, padFolder = Ui.new("Folder", { Name = "Platten" }, props), mine = false,
	}
	for i = 1, Config.StartNests + #Config.NestPrices do
		local nest: NestView = { folder = folder:WaitForChild("N" .. i), ready = false, i = i, yard = yard } :: any
		yard.nests[i] = nest
		for _, name in { "Egg", "Id" } do
			nest.folder:GetAttributeChangedSignal(name):Connect(function()
				drawNest(nest)
			end)
		end
		drawNest(nest)
	end
	for i = 1, Config.StartStands + #Config.StandPrices do
		local stand = folder:WaitForChild("S" .. i)
		local waiting = false
		-- mehrere Attribute ändern sich zusammen, einmal zeichnen reicht
		local function later()
			if not waiting then
				waiting = true
				task.defer(function()
					waiting = false
					drawStand(yard, i)
				end)
			end
		end
		for _, name in { "C", "M", "Stars" } do
			stand:GetAttributeChangedSignal(name):Connect(later)
		end
	end
	for _, name in { "Stands", "Nests", "Decor" } do
		folder:GetAttributeChangedSignal(name):Connect(function()
			drawCounts(yard)
		end)
	end
	for _, name in { "OwnerName", "Income", "Found", "Rebirths", "Bank" } do
		folder:GetAttributeChangedSignal(name):Connect(function()
			drawSign(yard)
		end)
	end
	local function owner()
		if yard.mine then
			padLabels = {}
			Yards.own = nil
		end
		yard.mine = folder:GetAttribute("Owner") == player.UserId
		if yard.mine then
			Yards.own = yard
			drawPads(yard)
		else
			yard.padFolder:ClearAllChildren()
		end
	end
	folder:GetAttributeChangedSignal("Owner"):Connect(owner)
	drawCounts(yard)
	owner()
	drawSign(yard)
	return yard
end

function Yards.start(farms: Instance, sender: (string, any?, any?) -> ())
	send = sender
	for i = 1, Config.PlotsPerSide * 2 do
		yards[i] = newYard(farms:WaitForChild("Hof" .. i))
	end
end

---------------------------------------------------------------- jedes Bild

local slow = 0
function Yards.step(dt: number, now: number, eye: Vector3)
	slow -= dt
	local fresh = slow <= 0
	if fresh then
		slow = 0.2
	end
	for _, yard in yards do
		for _, nest in yard.nests do
			local left = nest.folder:GetAttribute("Left") :: number?
			if nest.model and left and fresh then
				local rate = nest.folder:GetAttribute("Rate") :: number
				local rest = math.max(0, left - (now - (nest.folder:GetAttribute("T") :: number)) * rate)
				local egg = Config.Eggs[nest.folder:GetAttribute("Egg") :: number]
				local ready = left <= 0;
				(nest.bar :: Frame).Size = UDim2.fromScale(math.clamp(1 - rest / egg.time, 0, 1), 1);
				(nest.text :: TextLabel).Text = if ready then t("Knack mich!", "Crack me!") else `{if rate >= 3 then "🔥 " else ""}{Format.time(rest / rate)}`
				if nest.sparks then
					nest.sparks.Rate = if ready then 14 elseif (nest.folder:GetAttribute("Near") or 0) > 0 then 8 else 0
				end
				if ready ~= nest.ready then
					nest.ready = ready;
					(nest.bar :: Frame).BackgroundColor3 = Ui.green
					local prompt = nest.prompt :: ProximityPrompt
					prompt.ActionText = t("Aufknacken!", "Crack it!")
					prompt.Enabled = yard.mine
				end
			end
		end
	end
	local parts, cframes = {}, {}
	for mover in movers do
		if (mover.base.Position - eye).Magnitude < 130 then
			local time = now % 1000 * 3 + mover.phase
			local cf
			if mover.kind == "egg" then
				local shake = if mover.nest and mover.nest.ready then 0.13 else 0.03
				cf = mover.base * CFrame.Angles(math.sin(time * 1.3) * shake, 0, math.sin(time * 2.1) * shake)
			else
				local hop = math.max(0, math.sin(time * 1.6)) * 0.45
				cf = mover.base * CFrame.new(0, hop, 0) * CFrame.Angles(0, math.sin(time * 0.35) * 0.45, math.sin(time * 1.6) * 0.05)
			end
			table.insert(parts, mover.root)
			table.insert(cframes, cf)
		end
	end
	Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Ziel für den Wegweiser
function Yards.target(kind: string): Vector3?
	local yard = Yards.own
	if not yard then
		return nil
	end
	if kind == "nest" then
		return yard.cf:PointToWorldSpace(Config.nestAt(1))
	elseif kind == "piggy" then
		return yard.cf:PointToWorldSpace(Config.PiggyAt)
	elseif kind == "belt" then
		return Vector3.new(yard.cf.X, 1, 0)
	end
	return nil
end

function Yards.padTarget(quest: any): Vector3?
	local yard = Yards.own
	if not yard then
		return nil
	end
	local at: Vector3? = nil
	if quest.have == "decor" then
		local entry = Config.Decor[yard.decor + 1]
		at = entry and Vector3.new(entry.x, 0.5, entry.z)
	elseif quest.have == "nests" and Economy.nestPrice(yard.nestCount) then
		at = Config.nestAt(yard.nestCount + 1)
	elseif quest.have == "stands" and Economy.standPrice(yard.standCount) then
		at = Config.standAt(yard.standCount + 1)
	end
	return at and yard.cf:PointToWorldSpace(at)
end

return Yards
