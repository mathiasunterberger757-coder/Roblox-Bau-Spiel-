--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Format = require(Shared.Format)
local Text = require(Shared.Text)
local DataService = require(script.Parent.DataService)
local Farm = require(script.Parent.Farm)
local Trade = require(script.Parent.Trade)
local World = require(script.Parent.World)

local AUTOSAVE = 60
local BOARD_EVERY = 120
local TICK = 0.2
Text.german = false -- Ranglisten sehen alle, dort gilt die englische Schreibweise

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(name: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local actionRemote = remote("Action") -- vom Spieler
local stateRemote = remote("State") -- eigener Stand
local toastRemote = remote("Toast")
local hatchedRemote = remote("Hatched")
local announceRemote = remote("Announce")
local boughtRemote = remote("Bought")
local tradeRemote = remote("Trade")
remotes.Parent = ReplicatedStorage

World.build().Parent = Workspace
local farms = Instance.new("Folder")
farms.Name = "Hoefe"
farms.Parent = Workspace
local belt = Instance.new("Folder")
belt.Name = "Band"
belt.Parent = Workspace

type Slot = World.Plot & { owner: Player? }
type Session = { plot: Slot, farm: Farm.Farm?, token: string?, dirty: boolean, bought: { [string]: boolean }, friends: number, tokens: number }
local plots: { Slot } = {}
for i = 1, Config.PlotsPerSide * 2 do
	local model, plot = World.plot(i)
	model.Parent = Workspace
	plot.folder.Parent = farms
	plots[i] = plot :: any
end
local boardModel, boardRows = World.board()
boardModel:PivotTo(CFrame.new(Config.BeltLength / 2 - 6, 0, 26) * CFrame.Angles(0, math.pi / 4, 0))
boardModel.Parent = Workspace

local sessions: { [Player]: Session } = {}
local saving = 0
local random = Random.new()
local event: string? = nil

local function today(): number
	return os.time() // 86400
end

local function farmOf(player: Player): Farm.Farm?
	local session = sessions[player]
	return session and session.farm
end

local function save(player: Player, token: string, data: Farm.Data, release: boolean)
	saving += 1
	DataService.save(player.UserId, token, data, release)
	saving -= 1
end

local function saveNow(player: Player)
	local session = sessions[player]
	if session and session.farm and session.token then
		task.spawn(save, player, session.token, session.farm:snapshot(os.time()), false)
	end
end

local trade = Trade.new({
	farm = farmOf,
	send = function(player, message)
		tradeRemote:FireClient(player, message)
	end,
	done = function(a, b)
		-- sofort sichern, damit nach einem Absturz nichts doppelt da ist
		saveNow(a)
		saveNow(b)
	end,
})

---------------------------------------------------------------- Kommen und Gehen

local function countFriends()
	for player, session in sessions do
		local n = 0
		for other in sessions do
			if other ~= player then
				local ok, friends = pcall(function()
					return player:IsFriendsWithAsync(other.UserId)
				end)
				if ok and friends then
					n += 1
				end
			end
		end
		if n ~= session.friends then
			session.friends = n
			if session.farm then
				session.farm:refresh()
			end
		end
	end
end

local function applySpeed(player: Player)
	local farm = farmOf(player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if farm and humanoid then
		humanoid.WalkSpeed = Config.WalkSpeed + (farm.data.up.speed or 0) * Config.SpeedPerLevel
	end
end

local function onPlayer(player: Player)
	if sessions[player] then
		return
	end
	local plot: Slot? = nil
	for _, candidate in plots do
		if not candidate.owner then
			plot = candidate
			break
		end
	end
	if not plot then
		player:Kick("Server voll / Server full")
		return
	end
	plot.owner = player
	local session: Session = { plot = plot, farm = nil, token = nil, dirty = false, bought = {}, friends = 0, tokens = 20 }
	sessions[player] = session
	player.RespawnLocation = plot.spawn
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid")
		applySpeed(player)
	end)
	if player.Character then
		player.Character:PivotTo(plot.spawn.CFrame + Vector3.new(0, 4, 0))
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("StringValue")
	coins.Name = "🪙"
	coins.Parent = stats
	local eggs = Instance.new("IntValue")
	eggs.Name = "🥚"
	eggs.Parent = stats
	stats.Parent = player

	local loaded = DataService.load(player.UserId, function()
		return player.Parent ~= nil
	end)
	if player.Parent == nil then
		-- während des Ladens gegangen: nur die Sperre lösen
		if loaded.status == "ok" then
			DataService.save(player.UserId, loaded.token, nil, true)
		end
		return
	end
	if loaded.status == "locked" then
		player:Kick("Dein Spielstand wird noch gespeichert, bitte gleich noch einmal beitreten. / Still saving, please rejoin in a moment.")
		return
	end
	session.token = if loaded.status == "ok" then loaded.token else nil
	local farm = Farm.new(player, plot.folder, plot.cf, loaded.data, {
		toast = function(kind, args)
			toastRemote:FireClient(player, kind, args or {})
		end,
		hatched = function(info)
			hatchedRemote:FireClient(player, info)
		end,
		announce = function(info)
			info.name = player.DisplayName
			announceRemote:FireAllClients(info)
		end,
		dirty = function()
			session.dirty = true
		end,
		friends = function()
			return session.friends
		end,
		random = function()
			return random:NextNumber()
		end,
	})
	session.farm = farm
	local offline = farm:offline(os.time(), Workspace:GetServerTimeNow())
	applySpeed(player)
	player:SetAttribute("Bereit", true)
	if not session.token then
		toastRemote:FireClient(player, "nosave", {})
	elseif offline > 0 then
		toastRemote:FireClient(player, "offline", { n = offline })
	end
	task.spawn(countFriends)
end

local function onLeave(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	trade:cancel(player)
	sessions[player] = nil
	local farm = session.farm
	local snapshot = farm and farm:snapshot(os.time())
	if farm then
		farm:destroy()
	end
	session.plot.owner = nil
	if snapshot and session.token then
		save(player, session.token, snapshot, true)
	end
	if snapshot then
		DataService.rank(player.UserId, snapshot.stats.hatched or 0)
	end
end

Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end

---------------------------------------------------------------- Fließband

local beltCount = 0
local function layEgg(now: number)
	local sum = 0
	local weights = {}
	for e, egg in Config.Eggs do
		weights[e] = egg.weight * (if event == "parade" and e >= 4 then 4 else 1)
		sum += weights[e]
	end
	local roll = random:NextNumber() * sum
	local pick = 1
	for e, weight in weights do
		roll -= weight
		if roll < 0 then
			pick = e
			break
		end
	end
	beltCount += 1
	local egg = Instance.new("Configuration")
	egg.Name = tostring(beltCount)
	egg:SetAttribute("Egg", pick)
	egg:SetAttribute("T", now)
	egg.Parent = belt
end

local function beltX(t: number, now: number): number
	return -Config.BeltLength / 2 + (now - t) * Config.BeltSpeed
end

-- jeder darf jedes Ei einmal kaufen, niemand schnappt dem anderen etwas weg
local function buyFromBelt(player: Player, session: Session, id: any)
	local farm = session.farm
	local egg = type(id) == "string" and belt:FindFirstChild(id)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not farm or not egg or session.bought[id] or not root or not root:IsA("BasePart") then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local at = Vector3.new(beltX(egg:GetAttribute("T") :: number, now), 0, 0)
	local distance = (Vector3.new(root.CFrame.Position.X, 0, root.CFrame.Position.Z) - at).Magnitude
	if distance <= Config.BuyRadius and farm:buyEgg(egg:GetAttribute("Egg") :: number, now) then
		session.bought[id] = true
		boughtRemote:FireClient(player, id)
	end
end

---------------------------------------------------------------- Befehle vom Spieler

local function near(player: Player, at: Vector3, radius: number): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.CFrame.Position - at).Magnitude <= radius
end

local ACTIONS: { [string]: (Player, Session, Farm.Farm, any, any) -> () } = {
	buy = function(player, session, _, id)
		buyFromBelt(player, session, id)
	end,
	crack = function(player, _, farm, i)
		if type(i) == "number" and farm.nestFolders[i] and near(player, farm:world(Config.nestAt(i)), 20) then
			farm:crack(i, Workspace:GetServerTimeNow(), event)
		end
	end,
	-- auf ein beliebiges Ei setzen, auch bei anderen
	sit = function(player, _, _, plotNr, i)
		local plot = type(plotNr) == "number" and plots[plotNr]
		local seat = plot and type(i) == "number" and plot.folder:FindFirstChild("Sitz" .. i)
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if seat and seat:IsA("Seat") and humanoid and not seat.Disabled and not seat.Occupant and near(player, seat.CFrame.Position, 18) then
			seat:Sit(humanoid)
		end
	end,
	best = function(_, _, farm)
		farm:equipBest()
	end,
	place = function(_, _, farm, u)
		farm:place(u)
	end,
	lock = function(_, _, farm, u)
		farm:lock(u)
	end,
	sell = function(_, _, farm, u)
		farm:sell(u)
	end,
	sellRest = function(_, _, farm)
		farm:sellRest()
	end,
	fuse = function(_, _, farm, u)
		farm:fuse(u)
	end,
	upgrade = function(player, _, farm, id)
		farm:upgrade(id)
		applySpeed(player)
	end,
	rebirth = function(player, _, farm)
		farm:rebirth(Workspace:GetServerTimeNow())
		applySpeed(player)
	end,
	daily = function(_, _, farm)
		farm:daily(today(), Workspace:GetServerTimeNow())
	end,
	gift = function(_, _, farm, i)
		farm:gift(i, Workspace:GetServerTimeNow())
	end,
	tradeAsk = function(player, _, _, id)
		local other = type(id) == "number" and Players:GetPlayerByUserId(id)
		if other then
			trade:request(player, other, os.clock())
		end
	end,
	tradeYes = function(player, _, _, id)
		local other = type(id) == "number" and Players:GetPlayerByUserId(id)
		if other then
			trade:accept(player, other, os.clock())
		end
	end,
	tradeOffer = function(player, _, _, u)
		trade:offer(player, u)
	end,
	tradeReady = function(player)
		trade:ready(player)
	end,
	tradeCancel = function(player)
		trade:cancel(player)
	end,
}
-- während eines Tauschs darf sich das Angebot nicht heimlich ändern
local LOCKED_IN_TRADE = { sell = true, sellRest = true, fuse = true, lock = true }

actionRemote.OnServerEvent:Connect(function(player, name, a, b)
	local session = sessions[player]
	local action = type(name) == "string" and ACTIONS[name]
	if not session or not session.farm or not action or session.tokens < 1 then
		return
	end
	session.tokens -= 1
	if LOCKED_IN_TRADE[name] and trade.deals[player] then
		return
	end
	action(player, session, session.farm, a, b)
end)

---------------------------------------------------------------- Dauerläufe

game:BindToClose(function()
	for player in table.clone(sessions) do
		task.spawn(onLeave, player)
	end
	local deadline = os.clock() + 25
	while saving > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE)
		for player in table.clone(sessions) do
			saveNow(player)
		end
	end
end)

local names: { [number]: string } = {}
task.spawn(function()
	while true do
		for i, entry in DataService.rank() do
			if not names[entry.id] then
				local ok, name = pcall(function()
					return Players:GetNameFromUserIdAsync(entry.id)
				end)
				names[entry.id] = if ok then name else "?"
			end
			boardRows[i + 1].Text = `{i}. {names[entry.id]}   {Format.number(entry.n)}`
		end
		task.wait(BOARD_EVERY)
		for player, session in table.clone(sessions) do
			if session.farm then
				DataService.rank(player.UserId, session.farm.data.stats.hatched or 0)
			end
		end
		countFriends()
	end
end)

local lastEgg, lastTime = 0, Workspace:GetServerTimeNow()
local started = lastTime
local eventNr = 0
-- das Band ist beim Start schon voll
for i = math.floor(Config.BeltLength / Config.BeltSpeed / Config.BeltEvery), 1, -1 do
	layEgg(lastTime - i * Config.BeltEvery)
end

local function runEvents(now: number)
	local t = (now - started) % Config.EventEvery
	local running = t >= Config.EventEvery - Config.EventLength
	if running and not event then
		eventNr += 1
		event = Config.Events[(eventNr - 1) % #Config.Events + 1].id
	elseif not running and event then
		event = nil
	end
	local ends = now - t + (if running then Config.EventEvery else Config.EventEvery - Config.EventLength)
	if belt:GetAttribute("Event") ~= event or not belt:GetAttribute("Next") then
		belt:SetAttribute("Event", event)
		belt:SetAttribute("Next", ends)
		belt:SetAttribute("Coming", Config.Events[eventNr % #Config.Events + 1].id)
	end
end

while true do
	task.wait(TICK)
	local now = Workspace:GetServerTimeNow()
	local dt = math.min(now - lastTime, 1)
	lastTime = now
	runEvents(now)
	if now - lastEgg >= Config.BeltEvery then
		lastEgg = now
		layEgg(now)
		for _, egg in belt:GetChildren() do
			if beltX(egg:GetAttribute("T") :: number, now) > Config.BeltLength / 2 then
				for _, session in sessions do
					session.bought[egg.Name] = nil
				end
				egg:Destroy()
			end
		end
	end

	local people: { Farm.Person } = {}
	for player in sessions do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			table.insert(people, { player = player, pos = root.CFrame.Position, seat = humanoid.SeatPart })
		end
	end
	local function helped(player: any, seconds: number)
		local farm = farmOf(player)
		if farm then
			farm.bank += math.max(1, farm.income * Config.HelperShare) * seconds
			farm:count("helped", seconds)
		end
	end
	for player, session in sessions do
		session.tokens = math.min(20, session.tokens + dt * 12)
		local farm = session.farm
		if farm then
			farm:step(dt, now, people, event, helped)
			if session.dirty then
				session.dirty = false
				stateRemote:FireClient(player, farm:state(today()))
			end
			local stats = player:FindFirstChild("leaderstats")
			if stats then
				(stats:FindFirstChild("🪙") :: StringValue).Value = Format.number(farm.data.coins);
				(stats:FindFirstChild("🥚") :: IntValue).Value = farm.data.stats.hatched or 0
			end
		end
	end
	trade:step(dt)
end
