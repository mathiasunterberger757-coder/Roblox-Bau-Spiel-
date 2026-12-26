--!strict
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Format = require(Shared.Format)
local DataService = require(script.Parent.DataService)
local Tycoon = require(script.Parent.Tycoon)
local World = require(script.Parent.World)

local AUTOSAVE = 60
local TICK = 0.25

-- Unsichtbare Sperren vor den Türen halten nur Autos auf, Spieler laufen hindurch
PhysicsService:RegisterCollisionGroup("Autos")
PhysicsService:RegisterCollisionGroup("Autosperre")
PhysicsService:CollisionGroupSetCollidable("Autosperre", "Default", false)
PhysicsService:CollisionGroupSetCollidable("Autosperre", "Autos", true)

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(name: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = remotes
	return r
end
local notifyRemote = remote("Meldung")
local collectedRemote = remote("Eingesammelt")
local rebirthRemote = remote("Neueroeffnung")
local dailyRemote = remote("Tagesbonus")
local carRemote = remote("AutoHolen")
remotes.Parent = ReplicatedStorage

type Plot = { cf: CFrame, spawn: SpawnLocation, owner: Player? }
type Session = { plot: Plot, arcade: Tycoon.Tycoon?, token: string? }

local plotXs = {}
for i = 1, Config.PlotsPerSide do
	plotXs[i] = (i - (Config.PlotsPerSide + 1) / 2) * Config.PlotSpacing
end
World.build(plotXs).Parent = Workspace
local plots: { Plot } = {}
for _, side in { -1, 1 } do
	for _, x in plotXs do
		local cf = CFrame.new(x, 0, side * Config.StreetOffset) * CFrame.Angles(0, if side == 1 then math.pi else 0, 0)
		local base, spawnLocation = World.plot(cf, #plots + 1)
		base.Parent = Workspace
		table.insert(plots, { cf = cf, spawn = spawnLocation })
	end
end

local sessions: { [Player]: Session } = {}
local saving = 0

local function updateBoard(player: Player)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats:FindFirstChild("Geld") :: StringValue).Value = Format.money(player:GetAttribute("Geld") :: number? or 0);
		(stats:FindFirstChild("Neueröffnungen") :: IntValue).Value = player:GetAttribute("Neueroeffnungen") :: number? or 0
	end
end

local function onPlayer(player: Player)
	if sessions[player] then
		return
	end
	local plot: Plot? = nil
	for _, candidate in plots do
		if not candidate.owner then
			plot = candidate
			break
		end
	end
	if not plot then
		player:Kick("Dieser Server ist voll. Bitte tritt noch einmal bei.")
		return
	end
	plot.owner = player
	local session: Session = { plot = plot, arcade = nil, token = nil }
	sessions[player] = session
	player.RespawnLocation = plot.spawn
	if player.Character then
		player.Character:PivotTo(plot.spawn.CFrame + Vector3.new(0, 4, 0))
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local cash = Instance.new("StringValue")
	cash.Name = "Geld"
	cash.Parent = stats
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Neueröffnungen"
	rebirths.Parent = stats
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
		player:Kick("Dein Spielstand wird noch gespeichert. Bitte tritt in ein paar Minuten noch einmal bei.")
		return
	end

	local data = loaded.data
	local canSave = loaded.status == "ok"
	local offline = DataService.offline(data, os.time())
	data.cash += offline
	session.token = if canSave then loaded.token else nil
	session.arcade = Tycoon.new(player, plot.cf, data, {
		notify = function(kind, text)
			notifyRemote:FireClient(player, kind, text)
		end,
		collected = function(position, amount, register)
			collectedRemote:FireClient(player, position, amount, register)
		end,
		now = os.time,
	})
	updateBoard(player)
	player:SetAttribute("Bereit", true)

	if not canSave then
		notifyRemote:FireClient(player, "fehler", "Spielstand nicht erreichbar. Diese Runde wird nicht gespeichert.")
	elseif offline > 0 then
		notifyRemote:FireClient(player, "kauf", `Während du weg warst, hat deine Arcade {Format.money(offline)} verdient!`)
	end
end

local function save(player: Player, token: string, data: Tycoon.Data, release: boolean)
	saving += 1
	DataService.save(player.UserId, token, data, release)
	saving -= 1
end

local function onLeave(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	local arcade = session.arcade
	-- erst Stand nehmen und Grundstück freigeben, dann in Ruhe speichern
	local snapshot = arcade and arcade:snapshot()
	if arcade then
		arcade:destroy()
	end
	session.plot.owner = nil
	if snapshot and session.token then
		save(player, session.token, snapshot, true)
	end
end

Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end

rebirthRemote.OnServerEvent:Connect(function(player)
	local session = sessions[player]
	if session and session.arcade then
		session.arcade:rebirth()
	end
end)

dailyRemote.OnServerEvent:Connect(function(player)
	local session = sessions[player]
	if session and session.arcade then
		session.arcade:claimDaily()
	end
end)

local lastCarCall: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
carRemote.OnServerEvent:Connect(function(player)
	local session = sessions[player]
	local now = os.clock()
	if session and session.arcade and now - (lastCarCall[player] or -10) > 3 then
		lastCarCall[player] = now
		session.arcade:parkCar()
	end
end)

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
		for player, session in table.clone(sessions) do
			if session.arcade and session.token then
				task.spawn(save, player, session.token, session.arcade:snapshot(), false)
			end
		end
	end
end)

while true do
	task.wait(TICK)
	local now = Workspace:GetServerTimeNow()
	for player, session in sessions do
		local arcade = session.arcade
		if arcade then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			arcade:step(now, if root and root:IsA("BasePart") then root.Position else nil)
			updateBoard(player)
		end
	end
end
