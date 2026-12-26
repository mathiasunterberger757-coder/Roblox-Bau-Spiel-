--!strict
-- Die Arcade eines Spielers: Käufe, Geräte, Gäste, Einnahmen.
-- Die Uhrzeit kommt von außen (`now`), dadurch lässt sich alles im Test vorspulen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)
local GuestPath = require(Shared.GuestPath)
local Theme = require(Shared.Theme)
local Building = require(script.Parent.Building)
local Car = require(script.Parent.Car)
local Decor = require(script.Parent.Decor)
local Kit = require(script.Parent.Kit)
local Stations = require(script.Parent.Stations)

local Tycoon = {}
Tycoon.__index = Tycoon

export type Data = {
	cash: number,
	owned: { [string]: boolean },
	levels: { [string]: number },
	rebirths: number,
	lastSeen: number,
	quest: number, -- Nummer des laufenden Auftrags
	questBase: number, -- Zählerstand beim Start eines Endlos-Auftrags
	guests: number,
	rides: number,
	upgrades: number,
	dailyDay: number, -- Tag der letzten Abholung
	dailyStreak: number,
}

type Station = {
	id: string,
	item: Config.Item,
	info: Config.StationType,
	cf: CFrame,
	model: Model,
	label: TextLabel,
	tag: TextLabel, -- Stufe und Preis der nächsten Verbesserung
	prompt: ProximityPrompt,
	till: number,
	busy: number,
	seats: { boolean },
	lastUsed: number,
}

type Guest = {
	node: Configuration,
	vip: boolean,
	stops: number,
	phase: "walk" | "play" | "leave",
	untilTime: number,
	pos: Vector3,
	station: Station?,
	seat: number,
}

export type Hooks = {
	notify: (kind: string, text: string) -> (),
	collected: (position: Vector3, amount: number, register: boolean) -> (), -- register: an der Kasse abgeholt
	now: () -> number,
}

-- "Lena" wird zu "LENAS ARCADE", "Mathias" zu "MATHIAS' ARCADE"
function Tycoon.title(name: string): string
	local upper = string.upper(name)
	return upper .. (if string.find(upper, "[SXZ]$") then "' ARCADE" else "S ARCADE")
end

function Tycoon.newData(): Data
	return { cash = Config.StartCash, owned = {}, levels = {}, rebirths = 0, lastSeen = 0, quest = 1, questBase = 0, guests = 0, rides = 0, upgrades = 0, dailyDay = 0, dailyStreak = 0 }
end

function Tycoon.new(player: Player, cf: CFrame, data: Data, hooks: Hooks)
	local self = setmetatable({}, Tycoon)
	self.player = player
	self.cf = cf
	self.data = data
	self.hooks = hooks
	self.destroyed = false

	local folder = Instance.new("Folder")
	folder.Name = "Arcade_" .. player.UserId
	folder:SetAttribute("Besitzer", player.UserId)
	self.folder = folder
	local pads = Instance.new("Folder")
	pads.Name = "Kaufplatten"
	pads.Parent = folder
	self.padFolder = pads
	local previews = Instance.new("Folder")
	previews.Name = "Vorschau"
	previews.Parent = folder
	self.previewFolder = previews
	local guests = Instance.new("Folder")
	guests.Name = "Gaeste"
	guests.Parent = folder
	self.guestFolder = guests
	folder.Parent = workspace

	self.stations = {} :: { [string]: Station }
	self.guests = {} :: { Guest }
	self.pads = {} :: { [string]: Model }
	self.previews = {} :: { [string]: Model }
	self.decor = {} :: { [string]: Model }
	self.building = nil :: Model?
	self.board = nil :: Part?
	self.boardLabels = {} :: { TextLabel }
	self.guestCount = 0
	self.nextGuest = 0
	self.car = nil :: Car.Car?
	self.marker = nil :: Model?
	self.ridePhase = "wait" :: "wait" | "pickup" | "deliver"
	self.rideReady = 0
	self.rideSide = 1
	self.register = 0 -- Geld, das an der Kasse auf den Besitzer wartet
	self.registerLabel = nil :: TextLabel?
	self.atRegister = false
	self:rebuild()
	return self
end

export type Tycoon = typeof(Tycoon.new(nil :: any, nil :: any, nil :: any, nil :: any))

local function floorY(item: Config.Item): number
	return ((item.floor or 1) - 1) * Config.FloorHeight + 0.2
end

local function place(self: Tycoon, item: Config.Item, x: number, z: number): CFrame
	return self.cf * CFrame.new(x, floorY(item), z)
end

function Tycoon.factor(self: Tycoon): number
	return Economy.incomeFactor(self.data.owned, self.data.rebirths)
end

function Tycoon.level(self: Tycoon, id: string): number
	return self.data.levels[id] or 1
end

function Tycoon.perMinute(self: Tycoon): number
	return Economy.incomePerSecond(self.data.owned, self.data.levels, self.data.rebirths) * 60
end

function Tycoon.publish(self: Tycoon)
	local player, data = self.player, self.data
	local perMinute = self:perMinute()
	player:SetAttribute("Geld", data.cash)
	player:SetAttribute("Neueroeffnungen", data.rebirths)
	player:SetAttribute("ProMinute", perMinute)
	player:SetAttribute("Etagen", Economy.floorCount(data.owned))
	player:SetAttribute("GoldeneFassade", data.owned.gold == true)
	player:SetAttribute("HatAuto", data.owned.car == true)
	player:SetAttribute("Gaeste", #self.guests)
	local bought = {}
	for _, item in Config.Items do
		if data.owned[item.id] then
			table.insert(bought, item.id)
		end
	end
	player:SetAttribute("Besitz", table.concat(bought, ","))

	local machines = 0
	for _ in self.stations do
		machines += 1
	end
	local stars = if data.rebirths > 0 then ` ★{data.rebirths}` else ""
	self.boardLabels[1].Text = self.player.DisplayName .. stars
	self.boardLabels[2].Text = `{machines} {if machines == 1 then "Gerät" else "Geräte"}  |  {Format.money(perMinute)} pro Minute`
end

function Tycoon.addCash(self: Tycoon, amount: number)
	self.data.cash += amount
	self:publish()
end

----------------------------------------------------------------------
-- Aufbau

function Tycoon.rebuildShell(self: Tycoon)
	if self.building then
		self.building:Destroy()
	end
	local owned = self.data.owned
	local floors = Economy.floorCount(owned)
	local model = Building.build(self.cf, {
		floors = floors,
		title = Tycoon.title(self.player.DisplayName),
		neon = owned.neon == true,
		gold = owned.gold == true,
		onLift = function(player, level)
			self:lift(player, level)
		end,
	})
	model.Parent = self.folder
	self.building = model

	if self.board then
		self.board:Destroy()
	end
	local board, labels = Building.board(self.cf, Building.height(floors) + 20)
	board.Parent = self.folder
	self.board, self.boardLabels = board, labels
end

function Tycoon.lift(self: Tycoon, player: Player, level: number)
	local character = player.Character
	if self.destroyed or not character or level > Economy.floorCount(self.data.owned) then
		return
	end
	-- vor dem Lift ankommen, mit Blick in den Saal
	character:PivotTo(self.cf * CFrame.new(0, (level - 1) * Config.FloorHeight + 3.6, Config.LiftZ + 5) * CFrame.Angles(0, math.pi, 0))
end

function Tycoon.refreshStation(self: Tycoon, station: Station)
	local level = self:level(station.id)
	local factor = self:factor()
	local cap = Economy.tillCap(station.id, level, factor)
	local full = station.till >= cap
	if self.data.owned.cashier then -- Gäste zahlen direkt an der Kasse
		station.label.Text = `{Format.money(Economy.fee(station.id, level, factor))} pro Spiel`
		station.label.TextColor3 = Theme.cyan
		station.model:SetAttribute("Belegt", station.busy)
		return
	end
	station.label.Text = if full then `VOLL! {Format.money(station.till)}` else Format.money(station.till)
	station.label.TextColor3 = if full then Theme.pink else Theme.goldLight
	station.model:SetAttribute("Belegt", station.busy)
end

function Tycoon.refreshPrompt(self: Tycoon, station: Station)
	local level = self:level(station.id)
	local cost = Economy.upgradeCost(station.id, level)
	station.prompt.Enabled = cost ~= nil
	station.prompt.ObjectText = `{station.item.name} (Stufe {level})`
	if cost then
		station.prompt.ActionText = `Verbessern: {Format.money(cost)}`
		station.tag.Text = `⬆ Stufe {level + 1}: {Format.money(cost)}`
	else
		station.tag.Text = "★ Höchste Stufe ★"
	end
	station.model:SetAttribute("VerbessernKosten", cost)
end

function Tycoon.stationModel(self: Tycoon, id: string, kind: string, cf: CFrame): (Model, TextLabel, TextLabel, ProximityPrompt)
	local model = Stations.build(kind, cf, self:level(id), tonumber(id:match("%d+")) or 1)
	model:SetAttribute("Art", kind)
	model:SetAttribute("Belegt", 0)

	-- unsichtbarer Anker für Kassenanzeige und Verbessern-Knopf
	local anchor = Kit.box(model, cf * CFrame.new(0, 3.5, -2), Vector3.new(1, 1, 1), Theme.gold, { Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Name = "Anker" })
	local gui = Instance.new("BillboardGui")
	gui.Name = "Kasse"
	gui.Size = UDim2.fromScale(7.5, 2.7)
	gui.StudsOffsetWorldSpace = Vector3.new(0, Stations.LabelHeight[kind] - 3.5, 2 - (Stations.LabelFront[kind] or 2))
	gui.MaxDistance = 75
	gui.LightInfluence = 0
	local label = Kit.label(gui, "", Theme.goldLight, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.55))
	Kit.stroke(label, Theme.night, 2)
	-- Preisschild für die nächste Verbesserung, die Clients färben es grün, sobald das Geld reicht
	local pill = Kit.frame(gui, Theme.night, UDim2.fromScale(0.06, 0.58), UDim2.fromScale(0.88, 0.4), 0.5)
	pill.Name = "Preisschild"
	pill.BackgroundTransparency = 0.15
	Kit.stroke(pill, Theme.cyan, 1.5)
	local tag = Kit.label(pill, "", Theme.white, UDim2.fromScale(0.07, 0.12), UDim2.fromScale(0.86, 0.76))
	gui.Parent = anchor

	local prompt = Instance.new("ProximityPrompt")
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	prompt.Triggered:Connect(function(player)
		if player == self.player then
			self:upgrade(id)
		end
	end)
	model.Parent = self.folder
	return model, label, tag, prompt
end

function Tycoon.addStation(self: Tycoon, item: Config.Item)
	local kind = item.station :: string
	local info = Config.Stations[kind]
	local at = self.cf * Vector3.new(item.x, floorY(item), item.z)
	local cf = CFrame.lookAt(at, self.cf * Vector3.new(0, floorY(item), item.z))
	local model, label, tag, prompt = self:stationModel(item.id, kind, cf)
	local station: Station = {
		id = item.id,
		item = item,
		info = info,
		cf = cf,
		model = model,
		label = label,
		tag = tag,
		prompt = prompt,
		till = 0,
		busy = 0,
		seats = table.create(#info.seats, false),
		lastUsed = 0,
	}
	self.stations[item.id] = station
	self:refreshStation(station)
	self:refreshPrompt(station)
end

function Tycoon.addDecor(self: Tycoon, item: Config.Item)
	local inside = item.small and item.z < 0 -- der Saalboden liegt etwas höher
	local model = Decor.build(item.id, self.cf * CFrame.new(item.x, if inside then 0.18 else 0, item.z))
	if model then
		model.Parent = self.folder
		self.decor[item.id] = model
	end
	if item.id == "cashier" then
		self.registerLabel = Building.registerSign(model :: Model, self.cf * CFrame.new(item.x, 0, item.z))
		self:refreshRegister()
	end
end

function Tycoon.refreshRegister(self: Tycoon)
	local label = self.registerLabel
	if label then
		label.Text = Format.money(self.register)
		label.TextColor3 = if self.register > 0 then Theme.goldLight else Theme.white
	end
	self.player:SetAttribute("Kasse", if label then self.register else nil)
end

function Tycoon.padPosition(self: Tycoon, item: Config.Item): CFrame
	if item.kind == "station" then
		local info = Config.Stations[item.station :: string]
		local dist = info.seats[math.ceil(#info.seats / 2)].Y
		return place(self, item, item.x - math.sign(item.x) * dist, item.z)
	end
	return place(self, item, item.padX or item.x, item.padZ or item.z)
end

function Tycoon.refreshPads(self: Tycoon)
	local owned = self.data.owned
	for id, pad in self.pads do
		if not Economy.isAvailable(owned, id) then
			pad:Destroy()
			self.pads[id] = nil
		end
	end
	local used: { [string]: boolean } = {} -- Stellen, an denen schon ein Preis steht
	local function key(item: Config.Item): string
		local at = self.cf:PointToObjectSpace(self:padPosition(item).Position)
		return `{math.round(at.X)}/{math.round(at.Y)}/{math.round(at.Z)}`
	end
	for _, item in Economy.available(owned) do
		used[key(item)] = true
		if not self.pads[item.id] then
			local id = item.id
			local pad, plate = Building.pad(self:padPosition(item), item.name, Format.money(item.price), item.hint, item.icon, item.small)
			pad:SetAttribute("Kauf", id)
			pad:SetAttribute("Kosten", item.price)
			pad:SetAttribute("Titel", item.name)
			pad:SetAttribute("Symbol", item.icon)
			pad.Parent = self.padFolder
			self.pads[id] = pad
			plate.Touched:Connect(function(hit)
				local character = self.player.Character
				if character and hit:IsDescendantOf(character) then
					self:buy(id)
				end
			end)
		end
	end

	-- kleine Preisschilder für alles, was auf den gebauten Etagen noch kommt
	local floors = Economy.floorCount(owned)
	local wanted: { [string]: boolean } = {}
	for _, item in Config.Items do
		if not item.small and not owned[item.id] and not self.pads[item.id] and (item.floor or 1) <= floors then
			local at = key(item)
			if not used[at] then
				used[at], wanted[item.id] = true, true
				if not self.previews[item.id] then
					local preview = Building.preview(self:padPosition(item), item.name, Format.money(item.price), item.icon)
					preview.Parent = self.previewFolder
					self.previews[item.id] = preview
				end
			end
		end
	end
	for id, preview in self.previews do
		if not wanted[id] then
			preview:Destroy()
			self.previews[id] = nil
		end
	end
end

function Tycoon.rebuild(self: Tycoon)
	for _, station in self.stations do
		station.model:Destroy()
	end
	for _, model in self.decor do
		model:Destroy()
	end
	for _, pad in self.pads do
		pad:Destroy()
	end
	self:removeCar()
	self.registerLabel = nil
	table.clear(self.stations)
	table.clear(self.decor)
	table.clear(self.pads)
	for _, preview in self.previews do
		preview:Destroy()
	end
	table.clear(self.previews)
	self:rebuildShell()
	for _, item in Config.Items do
		if self.data.owned[item.id] then
			if item.kind == "station" then
				self:addStation(item)
			elseif item.kind == "decor" then
				self:addDecor(item)
			end
		end
	end
	self:parkCar()
	self:refreshRegister()
	self:refreshPads()
	self:publish()
end

----------------------------------------------------------------------
-- Kaufen, Verbessern, Neueröffnung

function Tycoon.buy(self: Tycoon, id: string): boolean
	local data = self.data
	local item = Economy.item(id)
	if self.destroyed or not item or not Economy.isAvailable(data.owned, id) or data.cash < item.price then
		return false
	end
	data.cash -= item.price
	data.owned[id] = true
	if item.kind == "station" then
		self:addStation(item)
	elseif item.kind == "decor" then
		self:addDecor(item)
	end
	if id == "cashier" then -- was noch in den Geräten liegt, wandert an die Kasse
		for _, station in self.stations do
			self.register += station.till
			station.till = 0
		end
		self:refreshRegister()
	end
	if id == "cashier" or item.incomeBonus then
		for _, station in self.stations do
			self:refreshStation(station)
		end
	end
	if item.kind == "car" or id == "garage" then
		self:parkCar()
	end
	if item.kind == "floor" or id == "neon" or id == "gold" then
		self:rebuildShell()
	end
	self:refreshPads()
	self:publish()
	self.hooks.notify("kauf", `{item.name} gekauft!`)
	return true
end

function Tycoon.upgrade(self: Tycoon, id: string): boolean
	local data = self.data
	local station = self.stations[id]
	if self.destroyed or not station then
		return false
	end
	local level = self:level(id)
	local cost = Economy.upgradeCost(id, level)
	if not cost then
		return false
	end
	if data.cash < cost then
		self.hooks.notify("fehler", `Dir fehlen noch {Format.money(cost - data.cash)}`)
		return false
	end
	data.cash -= cost
	data.levels[id] = level + 1
	data.upgrades += 1
	if level + 1 == 5 or level + 1 == 10 then
		-- neue Optik (Silber, Gold)
		station.model:Destroy()
		station.model, station.label, station.tag, station.prompt = self:stationModel(id, station.item.station :: string, station.cf)
	end
	self:refreshStation(station)
	self:refreshPrompt(station)
	self:publish()
	self.hooks.notify("kauf", `{station.item.name} ist jetzt Stufe {level + 1}!`)
	return true
end

function Tycoon.rebirth(self: Tycoon): boolean
	local data = self.data
	if self.destroyed or not Economy.canRebirth(data.owned, data.cash, data.rebirths) then
		return false
	end
	self:clearGuests()
	data.cash = Config.StartCash
	local kept = {}
	for _, item in Config.Items do
		if item.keep and data.owned[item.id] then
			kept[item.id] = true
		end
	end
	data.owned = kept
	data.levels = {}
	data.rebirths += 1
	self.register = 0
	self:rebuild()
	self.hooks.notify("neueroeffnung", `Neueröffnung! Dauerhaft +{Config.RebirthBonus * 100 * data.rebirths} % Einnahmen`)
	return true
end

----------------------------------------------------------------------
-- Auto und Gästefahrten

function Tycoon.removeCar(self: Tycoon)
	if self.car then
		self.car.model:Destroy()
		self.car = nil
	end
	self:setMarker(nil, "")
	self.ridePhase = "wait"
end

-- bestes Auto an den Parkplatz stellen (nach Kauf oder über "Auto zurückholen")
function Tycoon.parkCar(self: Tycoon)
	self:removeCar()
	local owned = self.data.owned
	for _, id in Config.CarOrder do
		if owned[id] then
			local z = if owned.garage then Config.CarHome else Config.CarHomeOutside
			local car = Car.build(id, self.player, self.cf * CFrame.new(Config.GarageX, 0, z) * CFrame.Angles(0, math.pi, 0))
			car.root.Anchored = true
			car.model.Parent = self.folder
			self.car = car
			return
		end
	end
end

function Tycoon.setMarker(self: Tycoon, position: Vector3?, text: string)
	if self.marker then
		self.marker:Destroy()
		self.marker = nil
	end
	if position then
		local marker = Building.marker(CFrame.new(position), text)
		marker.Parent = self.folder
		self.marker = marker
	end
end

local function flatDistance(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

function Tycoon.stepRide(self: Tycoon, now: number)
	local car = self.car
	local humanoid = car and car.seat.Occupant
	if not car or not humanoid or humanoid.Parent ~= self.player.Character then
		return
	end
	local dropOff = self.cf * Vector3.new(Config.GarageX, 0, 24)
	local stop = Config.stopPosition(self.rideSide)
	local position = car.root.Position
	if self.ridePhase == "wait" and now >= self.rideReady then
		self.ridePhase = "pickup"
		self:setMarker(stop, "👥 Gäste abholen")
	elseif self.ridePhase == "pickup" and flatDistance(position, stop) < Config.RideRadius then
		self.ridePhase = "deliver"
		self:setMarker(dropOff, "🕹️ Gäste absetzen")
		self.hooks.notify("fahrt", "Gäste eingestiegen! Bring sie zu deiner Arcade.")
	elseif self.ridePhase == "deliver" and flatDistance(position, dropOff) < Config.RideRadius then
		local reward = Economy.rideReward(self.data.owned, self:perMinute())
		self.ridePhase = "wait"
		self.rideReady = now + Config.RideCooldown
		self.rideSide = -self.rideSide
		self:setMarker(nil, "")
		self.data.rides += 1
		self:addCash(reward)
		self.hooks.collected(dropOff + Vector3.new(0, 7, 0), reward, false)
		self.hooks.notify("fahrt", `Gästefahrt geschafft: +{Format.money(reward)}`)
	end
end

----------------------------------------------------------------------
-- Aufträge und Tagesbonus

function Tycoon.questProgress(self: Tycoon): (Config.Quest, number)
	local data = self.data
	local quest, endless = Economy.quest(data.quest)
	local value = 0
	if quest.kind == "item" then
		value = if data.owned[quest.id :: string] then 1 else 0
	elseif quest.kind == "stations" then
		for _ in self.stations do
			value += 1
		end
	elseif quest.kind == "level" then
		for id in self.stations do
			value = math.max(value, self:level(id))
		end
	else
		value = (data :: any)[quest.kind]
	end
	if endless then
		value -= data.questBase
	end
	return quest, math.clamp(value, 0, quest.target)
end

function Tycoon.stepQuest(self: Tycoon)
	local data = self.data
	local quest, value = self:questProgress()
	if value >= quest.target then
		local reward = self:questReward()
		data.quest += 1
		local nextQuest, endless = Economy.quest(data.quest)
		data.questBase = if endless then (data :: any)[nextQuest.kind] else 0
		self:addCash(reward)
		self.hooks.notify("auftrag", `Auftrag geschafft: +{Format.money(reward)}`)
		quest, value = self:questProgress()
	end
	local player = self.player
	player:SetAttribute("Auftrag", quest.text)
	player:SetAttribute("AuftragStand", value)
	player:SetAttribute("AuftragZiel", quest.target)
	player:SetAttribute("AuftragLohn", self:questReward())
	player:SetAttribute("TagesTag", self:dailyDay())
end

function Tycoon.questReward(self: Tycoon): number
	local quest, endless = Economy.quest(self.data.quest)
	if endless then
		return math.floor(math.max(quest.reward, self:perMinute() * Config.QuestLoopMinutes))
	end
	return quest.reward
end

-- Welcher Tag der Serie liegt bereit? 0 = heute schon abgeholt
function Tycoon.dailyDay(self: Tycoon): number
	local data = self.data
	local today = math.floor(self.hooks.now() / 86400)
	if data.quest <= 3 or data.dailyDay >= today then
		return 0 -- neue Spieler erst einmal ankommen lassen
	end
	return if data.dailyDay == today - 1 then data.dailyStreak % #Config.Daily + 1 else 1
end

function Tycoon.claimDaily(self: Tycoon): boolean
	local day = self:dailyDay()
	if self.destroyed or day == 0 then
		return false
	end
	self.data.dailyDay = math.floor(self.hooks.now() / 86400)
	self.data.dailyStreak = day
	local reward = Economy.dailyReward(day, self:perMinute())
	self:addCash(reward)
	self.player:SetAttribute("TagesTag", 0)
	self.hooks.notify("tagesbonus", `Tagesbonus Tag {day}: +{Format.money(reward)}`)
	return true
end

----------------------------------------------------------------------
-- Einnahmen

function Tycoon.collect(self: Tycoon, station: Station): number
	local amount = station.till
	if amount <= 0 then
		return 0
	end
	station.till = 0
	self:refreshStation(station)
	self:addCash(amount)
	return amount
end

function Tycoon.collectAll(self: Tycoon): number
	local total = 0
	for _, station in self.stations do
		total += self:collect(station)
	end
	return total + self:collectRegister()
end

function Tycoon.collectRegister(self: Tycoon): number
	local amount = self.register
	if amount <= 0 then
		return 0
	end
	self.register = 0
	self:refreshRegister()
	self:addCash(amount)
	return amount
end

----------------------------------------------------------------------
-- Gäste

local function seatPosition(station: Station, seat: number): Vector3
	local offset = station.info.seats[seat]
	return station.cf * Vector3.new(offset.X, 0, -offset.Y)
end

-- Am längsten ungenutztes Gerät mit freiem Platz, möglichst auf der Etage des Gastes
local function freeSeat(self: Tycoon, preferredFloor: number?): (Station?, number)
	local best: Station? = nil
	local bestSeat = 0
	local bestHere = false
	for _, item in Config.Items do -- feste Reihenfolge statt Zufall
		local station = self.stations[item.id]
		if station then
			local here = (item.floor or 1) == preferredFloor
			local better = not best or (here and not bestHere) or (here == bestHere and station.lastUsed < best.lastUsed)
			local seat = table.find(station.seats, false)
			if better and seat and station.till < Economy.tillCap(station.id, self:level(station.id), self:factor()) then
				best, bestSeat, bestHere = station, seat, here
			end
		end
	end
	return best, bestSeat
end

local function walk(guest: Guest, points: { Vector3 }, face: Vector3, sit: boolean, now: number)
	table.insert(points, 1, guest.pos)
	guest.untilTime = now + GuestPath.duration(points, Config.GuestSpeed)
	guest.pos = points[#points]
	guest.node:SetAttribute("Weg", GuestPath.encode(now, Config.GuestSpeed, face, sit, points))
end

local function aisle(self: Tycoon, position: Vector3): Vector3
	local localPos = self.cf:PointToObjectSpace(position)
	return self.cf * Vector3.new(0, localPos.Y, localPos.Z)
end

-- Weg im Mittelgang von `from` bis auf Höhe von `to`, bei Bedarf mit dem Lift
local function route(self: Tycoon, points: { Vector3 }, from: Vector3, to: Vector3)
	local a, b = self.cf:PointToObjectSpace(from), self.cf:PointToObjectSpace(to)
	table.insert(points, aisle(self, from))
	if math.abs(a.Y - b.Y) > 1 then
		table.insert(points, self.cf * Vector3.new(0, a.Y, Config.LiftZ))
		table.insert(points, self.cf * Vector3.new(0, b.Y, Config.LiftZ))
	end
	table.insert(points, aisle(self, to))
end

local function sendTo(self: Tycoon, guest: Guest, station: Station, seat: number, now: number, fromOutside: boolean)
	station.seats[seat] = true
	station.lastUsed = now
	guest.station, guest.seat, guest.phase = station, seat, "walk"
	local target = seatPosition(station, seat)
	local points = {}
	local from = if fromOutside then self.cf * Vector3.new(0, 0.2, Config.SidewalkZ) else guest.pos
	route(self, points, from, target)
	table.insert(points, target)
	walk(guest, points, target + station.cf.LookVector * -5, station.info.sit, now)
end

local function sendHome(self: Tycoon, guest: Guest, now: number)
	guest.phase = "leave"
	local side = if self.guestCount % 2 == 0 then 1 else -1
	local exit = self.cf * Vector3.new(side * 34, 0.2, Config.SidewalkZ)
	local points = {}
	route(self, points, guest.pos, self.cf * Vector3.new(0, 0.2, Config.SidewalkZ))
	table.insert(points, exit)
	walk(guest, points, exit, false, now)
end

function Tycoon.spawnGuest(self: Tycoon, now: number): boolean
	local station, seat = freeSeat(self)
	if not station then
		return false
	end
	self.guestCount += 1
	self.data.guests += 1
	local vip = self.data.owned.vip == true and self.guestCount % Config.VipEvery == 0
	local node = Instance.new("Configuration")
	node.Name = "Gast"
	node:SetAttribute("Aussehen", self.guestCount)
	node:SetAttribute("Vip", vip)
	local side = if self.guestCount % 2 == 0 then -1 else 1
	local guest: Guest = {
		node = node,
		vip = vip,
		stops = Config.GuestStops,
		phase = "walk",
		untilTime = 0,
		pos = self.cf * Vector3.new(side * 34, 0.2, Config.SidewalkZ),
		station = nil,
		seat = 0,
	}
	sendTo(self, guest, station, seat, now, true)
	node.Parent = self.guestFolder
	table.insert(self.guests, guest)
	return true
end

function Tycoon.clearGuests(self: Tycoon)
	for _, guest in self.guests do
		guest.node:Destroy()
	end
	table.clear(self.guests)
end

-- gibt false zurück, wenn der Gast weg ist
local function stepGuest(self: Tycoon, guest: Guest, now: number): boolean
	if now < guest.untilTime then
		return true
	end
	if guest.phase == "leave" then
		guest.node:Destroy()
		return false
	end
	local station = guest.station :: Station
	if guest.phase == "walk" then
		guest.phase = "play"
		guest.untilTime = now + station.info.playTime
		station.busy += 1
		self:refreshStation(station)
		return true
	end
	-- Runde vorbei: fester Betrag in die Gerätekasse, mit Kassierer an die Kasse
	local level, factor = self:level(station.id), self:factor()
	local fee = Economy.fee(station.id, level, factor) * (if guest.vip then Config.VipFactor else 1)
	if Economy.rush(now) then
		fee *= Config.RushFactor
	end
	if self.data.owned.cashier then
		self.register += fee
		self:refreshRegister()
	else
		station.till = math.min(station.till + fee, Economy.tillCap(station.id, level, factor))
	end
	station.busy -= 1
	station.seats[guest.seat] = false
	self:refreshStation(station)
	guest.stops -= 1
	guest.station = nil
	local floor = station.item.floor or 1
	local nextStation, seat = nil, 0
	if guest.stops > 0 then
		nextStation, seat = freeSeat(self, floor)
	end
	if nextStation then
		sendTo(self, guest, nextStation, seat, now, false)
	else
		sendHome(self, guest, now)
	end
	return true
end

function Tycoon.step(self: Tycoon, now: number, ownerPosition: Vector3?)
	if self.destroyed then
		return
	end
	local before = #self.guests
	for i = #self.guests, 1, -1 do
		if not stepGuest(self, self.guests[i], now) then
			table.remove(self.guests, i)
		end
	end
	if now >= self.nextGuest and self:spawnGuest(now) then
		self.nextGuest = now + Economy.guestInterval(self.data.owned)
	end
	if #self.guests ~= before then
		self.player:SetAttribute("Gaeste", #self.guests)
	end

	if ownerPosition then
		for _, station in self.stations do
			local offset = station.cf.Position - ownerPosition
			local sameFloor = math.abs(offset.Y) < Config.FloorHeight / 2
			if sameFloor and (offset * Vector3.new(1, 0, 1)).Magnitude <= Config.CollectRadius then
				local amount = self:collect(station)
				if amount > 0 then
					self.hooks.collected(station.cf.Position + Vector3.new(0, 8, 0), amount, false)
				end
			end
		end
	end
	-- Kasse: einmal abholen pro Besuch, wer stehen bleibt, bekommt nichts nach
	local offset = if ownerPosition and self.data.owned.cashier then self.cf:PointToObjectSpace(ownerPosition) - Config.RegisterSpot else nil
	local near = offset ~= nil and math.abs(offset.Y) < Config.FloorHeight / 2 and (offset * Vector3.new(1, 0, 1)).Magnitude <= Config.RegisterRadius
	if near and not self.atRegister then
		local amount = self:collectRegister()
		if amount > 0 then
			self.atRegister = true
			self.hooks.collected(self.cf * Vector3.new(13, 7, -5), amount, true)
		end
	elseif not near then
		self.atRegister = false
	end
	self:stepRide(now)
	self:stepQuest()
end

-- Stand zum Speichern: Geld in den Geräten und an der Kasse zählt mit
function Tycoon.snapshot(self: Tycoon): Data
	local till = self.register
	for _, station in self.stations do
		till += station.till
	end
	local copy = table.clone(self.data)
	copy.cash += till
	copy.owned = table.clone(copy.owned)
	copy.levels = table.clone(copy.levels)
	copy.lastSeen = self.hooks.now()
	return copy
end

function Tycoon.destroy(self: Tycoon)
	self.destroyed = true
	self:clearGuests()
	self.folder:Destroy()
end

return Tycoon
