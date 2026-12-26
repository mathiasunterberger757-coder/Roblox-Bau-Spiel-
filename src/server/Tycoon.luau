--!strict
-- Das Casino eines Spielers: Käufe, Geräte, Gäste, Einnahmen.
-- Die Uhrzeit kommt von außen (`now`), dadurch lässt sich alles im Test vorspulen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local Format = require(Shared.Format)
local GuestPath = require(Shared.GuestPath)
local Models = require(script.Parent.Models)

local Tycoon = {}
Tycoon.__index = Tycoon

export type Data = {
	cash: number,
	owned: { [string]: boolean },
	levels: { [string]: number },
	rebirths: number,
	lastSeen: number,
}

type Station = {
	id: string,
	item: Config.Item,
	info: Config.StationType,
	cf: CFrame,
	model: Model,
	label: TextLabel,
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
	collected: (position: Vector3, amount: number) -> (),
	now: () -> number,
}

function Tycoon.newData(): Data
	return { cash = Config.StartCash, owned = {}, levels = {}, rebirths = 0, lastSeen = 0 }
end

function Tycoon.new(player: Player, cf: CFrame, data: Data, hooks: Hooks)
	local self = setmetatable({}, Tycoon)
	self.player = player
	self.cf = cf
	self.data = data
	self.hooks = hooks
	self.destroyed = false

	local folder = Instance.new("Folder")
	folder.Name = "Casino_" .. player.UserId
	folder:SetAttribute("Besitzer", player.UserId)
	self.folder = folder
	local pads = Instance.new("Folder")
	pads.Name = "Kaufplatten"
	pads.Parent = folder
	self.padFolder = pads
	local guests = Instance.new("Folder")
	guests.Name = "Gaeste"
	guests.Parent = folder
	self.guestFolder = guests
	folder.Parent = workspace

	self.stations = {} :: { [string]: Station }
	self.guests = {} :: { Guest }
	self.pads = {} :: { [string]: Model }
	self.decor = {} :: { [string]: Model }
	self.building = nil :: Model?
	self.board = nil :: Part?
	self.boardLabels = {} :: { TextLabel }
	self.guestCount = 0
	self.nextGuest = 0
	self.nextCashier = 0
	self:rebuild()
	return self
end

export type Tycoon = typeof(Tycoon.new(nil :: any, nil :: any, nil :: any, nil :: any))

local function place(self: Tycoon, x: number, z: number): CFrame
	return self.cf * CFrame.new(x, 0.2, z)
end

function Tycoon.factor(self: Tycoon): number
	return Economy.incomeFactor(self.data.owned, self.data.rebirths)
end

function Tycoon.level(self: Tycoon, id: string): number
	return self.data.levels[id] or 1
end

function Tycoon.publish(self: Tycoon)
	local player, data = self.player, self.data
	local perMinute = Economy.incomePerSecond(data.owned, data.levels, data.rebirths) * 60
	player:SetAttribute("Geld", data.cash)
	player:SetAttribute("Neueroeffnungen", data.rebirths)
	player:SetAttribute("ProMinute", perMinute)
	player:SetAttribute("GoldeneFassade", data.owned.gold == true)
	player:SetAttribute("Gaeste", #self.guests)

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
	local halls = Economy.hallCount(owned)
	local title = string.upper(self.player.DisplayName) .. "S CASINO"
	local model = Models.building(self.cf, halls, Economy.hallDepth(halls), title, owned.neon == true, owned.gold == true)
	model.Parent = self.folder
	self.building = model

	if self.board then
		self.board:Destroy()
	end
	local board, labels = Models.board(self.cf, Models.buildingHeight(halls) + 11)
	board.Parent = self.folder
	self.board, self.boardLabels = board, labels
end

function Tycoon.refreshStation(self: Tycoon, station: Station)
	local level = self:level(station.id)
	local factor = self:factor()
	local cap = Economy.tillCap(station.id, level, factor)
	local full = station.till >= cap
	station.label.Text = if full then `VOLL! {Format.money(station.till)}` else Format.money(station.till)
	station.label.TextColor3 = if full then Models.Colors.pink else Models.Colors.gold
	station.model:SetAttribute("Belegt", station.busy)
end

function Tycoon.refreshPrompt(self: Tycoon, station: Station)
	local level = self:level(station.id)
	local cost = Economy.upgradeCost(station.id, level)
	station.prompt.Enabled = cost ~= nil
	station.prompt.ObjectText = `{station.info.name} (Stufe {level})`
	if cost then
		station.prompt.ActionText = `Verbessern: {Format.money(cost)}`
	end
end

function Tycoon.stationModel(self: Tycoon, id: string, kind: string, cf: CFrame): (Model, TextLabel, ProximityPrompt)
	local model = Models.station(kind, cf, self:level(id))
	model:SetAttribute("Art", kind)
	model:SetAttribute("Belegt", 0)

	-- unsichtbarer Anker für Kassenanzeige und Verbessern-Knopf
	local anchor = Models.part(model, cf * CFrame.new(0, 3.5, -2), Vector3.new(1, 1, 1), Models.Colors.gold, { Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Name = "Anker" })
	local gui = Instance.new("BillboardGui")
	gui.Name = "Kasse"
	gui.Size = UDim2.fromScale(7, 1.5)
	gui.StudsOffsetWorldSpace = Vector3.new(0, if kind == "wheel" then 11.5 else 7, 0)
	gui.MaxDistance = 70
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0.2
	label.Parent = gui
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
	return model, label, prompt
end

function Tycoon.addStation(self: Tycoon, item: Config.Item)
	local kind = item.station :: string
	local info = Config.Stations[kind]
	local at = self.cf * Vector3.new(item.x, 0.2, item.z)
	local cf = CFrame.lookAt(at, self.cf * Vector3.new(0, 0.2, item.z))
	local model, label, prompt = self:stationModel(item.id, kind, cf)
	local station: Station = {
		id = item.id,
		item = item,
		info = info,
		cf = cf,
		model = model,
		label = label,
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
	local model = Models.decor(item.id, place(self, item.x, item.z))
	if model then
		model.Parent = self.folder
		self.decor[item.id] = model
	end
end

function Tycoon.padPosition(self: Tycoon, item: Config.Item): CFrame
	if item.kind == "station" then
		local info = Config.Stations[item.station :: string]
		local dist = info.seats[math.ceil(#info.seats / 2)].Y
		return place(self, item.x - math.sign(item.x) * dist, item.z)
	end
	return place(self, item.padX or item.x, item.padZ or item.z)
end

function Tycoon.refreshPads(self: Tycoon)
	for id, pad in self.pads do
		if not Economy.isAvailable(self.data.owned, id) then
			pad:Destroy()
			self.pads[id] = nil
		end
	end
	for _, item in Economy.available(self.data.owned) do
		if not self.pads[item.id] then
			local id = item.id
			local pad, plate = Models.pad(self:padPosition(item), item.name, Format.money(item.price), item.hint)
			pad:SetAttribute("Kauf", id)
			pad:SetAttribute("Kosten", item.price)
			pad:SetAttribute("Titel", item.name)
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
	table.clear(self.stations)
	table.clear(self.decor)
	table.clear(self.pads)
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
	if item.kind == "hall" or id == "neon" or id == "gold" then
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
	if level + 1 == 5 or level + 1 == 10 then
		-- neue Optik (Silber, Gold)
		station.model:Destroy()
		station.model, station.label, station.prompt = self:stationModel(id, station.item.station :: string, station.cf)
	end
	self:refreshStation(station)
	self:refreshPrompt(station)
	self:publish()
	self.hooks.notify("kauf", `{station.info.name} ist jetzt Stufe {level + 1}!`)
	return true
end

function Tycoon.rebirth(self: Tycoon): boolean
	local data = self.data
	if self.destroyed or not Economy.canRebirth(data.owned, data.cash, data.rebirths) then
		return false
	end
	self:clearGuests()
	data.cash = Config.StartCash
	data.owned = {}
	data.levels = {}
	data.rebirths += 1
	self:rebuild()
	self.hooks.notify("neueroeffnung", `Neueröffnung! Dauerhaft +{Config.RebirthBonus * 100 * data.rebirths} % Einnahmen`)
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
	return total
end

----------------------------------------------------------------------
-- Gäste

local function seatPosition(station: Station, seat: number): Vector3
	local offset = station.info.seats[seat]
	return station.cf * Vector3.new(offset.X, 0, -offset.Y)
end

local function freeSeat(self: Tycoon): (Station?, number)
	local best: Station? = nil
	local bestSeat = 0
	for _, item in Config.Items do -- feste Reihenfolge statt Zufall
		local station = self.stations[item.id]
		if station and (not best or station.lastUsed < best.lastUsed) then
			local cap = Economy.tillCap(station.id, self:level(station.id), self:factor())
			local seat = table.find(station.seats, false)
			if seat and station.till < cap then
				best, bestSeat = station, seat
			end
		end
	end
	return best, bestSeat
end

local function walk(guest: Guest, points: { Vector3 }, face: Vector3, now: number)
	table.insert(points, 1, guest.pos)
	guest.untilTime = now + GuestPath.duration(points, Config.GuestSpeed)
	guest.pos = points[#points]
	guest.node:SetAttribute("Weg", GuestPath.encode(now, Config.GuestSpeed, face, points))
end

local function aisle(self: Tycoon, position: Vector3): Vector3
	local localPos = self.cf:PointToObjectSpace(position)
	return self.cf * Vector3.new(0, localPos.Y, localPos.Z)
end

local function sendTo(self: Tycoon, guest: Guest, station: Station, seat: number, now: number, fromOutside: boolean)
	station.seats[seat] = true
	station.lastUsed = now
	guest.station, guest.seat, guest.phase = station, seat, "walk"
	local target = seatPosition(station, seat)
	local points = {}
	if fromOutside then
		table.insert(points, self.cf * Vector3.new(0, 0.2, Config.SidewalkZ))
	else
		table.insert(points, aisle(self, guest.pos))
	end
	table.insert(points, aisle(self, target))
	table.insert(points, target)
	walk(guest, points, target + station.cf.LookVector * -5, now)
end

local function sendHome(self: Tycoon, guest: Guest, now: number)
	guest.phase = "leave"
	local side = if self.guestCount % 2 == 0 then 1 else -1
	local exit = self.cf * Vector3.new(side * 34, 0.2, Config.SidewalkZ)
	walk(guest, { aisle(self, guest.pos), self.cf * Vector3.new(0, 0.2, Config.SidewalkZ), exit }, exit, now)
end

function Tycoon.spawnGuest(self: Tycoon, now: number): boolean
	local station, seat = freeSeat(self)
	if not station then
		return false
	end
	self.guestCount += 1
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
	-- Runde vorbei: fester Betrag in die Gerätekasse
	local level, factor = self:level(station.id), self:factor()
	local fee = Economy.fee(station.id, level, factor) * (if guest.vip then Config.VipFactor else 1)
	station.till = math.min(station.till + fee, Economy.tillCap(station.id, level, factor))
	station.busy -= 1
	station.seats[guest.seat] = false
	self:refreshStation(station)
	guest.stops -= 1
	guest.station = nil
	local nextStation, seat = nil, 0
	if guest.stops > 0 then
		nextStation, seat = freeSeat(self)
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
			local offset = (station.cf.Position - ownerPosition) * Vector3.new(1, 0, 1)
			if offset.Magnitude <= Config.CollectRadius then
				local amount = self:collect(station)
				if amount > 0 then
					self.hooks.collected(station.cf.Position + Vector3.new(0, 8, 0), amount)
				end
			end
		end
	end
	if self.data.owned.cashier and now >= self.nextCashier then
		self.nextCashier = now + Config.CashierInterval
		local amount = self:collectAll()
		local desk = self.decor.cashier
		if amount > 0 and desk then
			self.hooks.collected(place(self, 15, -2.8).Position + Vector3.new(0, 8, 0), amount)
		end
	end
end

-- Stand zum Speichern: Geld in den Gerätekassen zählt mit
function Tycoon.snapshot(self: Tycoon): Data
	local till = 0
	for _, station in self.stations do
		till += station.till
	end
	return {
		cash = self.data.cash + till,
		owned = table.clone(self.data.owned),
		levels = table.clone(self.data.levels),
		rebirths = self.data.rebirths,
		lastSeen = self.hooks.now(),
	}
end

function Tycoon.destroy(self: Tycoon)
	self.destroyed = true
	self:clearGuests()
	self.folder:Destroy()
end

return Tycoon
