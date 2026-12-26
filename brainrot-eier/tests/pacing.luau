-- Ein Bot spielt durch und zeigt das Tempo. Kein Test, nur zum Einstellen der Preise.
local env = require("./env")
local process = require("@lune/process")
local Config, Economy = env.shared("Config"), env.shared("Economy")
local Farm, World = env.server("Farm"), env.server("World")
local Vector3 = env.roblox.Vector3
local seed = tonumber(process.args[1]) or 1
local rng = env.roblox.Random and env.roblox.Random.new(seed)
math.randomseed(seed)
local _, plot = World.plot(1)
local log = {}
local player = { DisplayName = "Bot", UserId = 1 }
local clock = 0
local function note(text) table.insert(log, string.format("%6.1f min  %s", clock / 60, text)) end
local farm
farm = Farm.new(player, plot.folder, plot.cf, Farm.newData(), {
	toast = function(kind, a)
		if kind == "pad" or kind == "quest" or kind == "rebirth" then
			if kind == "quest" then note("Aufgabe " .. farm.data.quest - 1) elseif kind == "rebirth" then note("UMZUG " .. a.n .. " (Einkommen " .. math.floor(farm.income) .. ")") elseif clock < 420 then note("Kauf " .. a.kind .. a.i) end
		end
	end,
	hatched = function() end, announce = function() end, dirty = function() end, friends = function() return 0 end, random = math.random,
})
local first = {}
local belt, nextLay = {}, 0
local dt = 0.5
local purchases = 0
local busy = 0
while clock < 60 * 60 * 6 and farm.data.rebirths < 4 do
	clock += dt
	if clock >= nextLay then
		nextLay = clock + Config.BeltEvery
		local r, pick = math.random() * 100, 1
		for e, egg in Config.Eggs do r -= egg.weight if r < 0 then pick = e break end end
		-- der Bot steht nur einen Teil der Zeit am Band
		if clock > 25 and math.random() < 0.55 then
			local best = pick
			local worth = farm.data.coins * (if farm:freeNest() then 1 else 0.7) >= Config.Eggs[pick].price
			local good = Config.Eggs[pick].income * 30 >= (function() local w = math.huge for _, i in farm.data.items do if i.p then w = math.min(w, Economy.itemIncome(i)) end end return if farm:freeStand() then 0 else w end)()
			if worth and good and not farm:canBuy(best) then
				farm:buyEgg(best, clock)
				if not first[best] then first[best] = true note("erstes " .. Config.Eggs[best].id .. " (Einkommen " .. math.floor(farm.income) .. ")") end
			end
		end
	end
	-- jede dritte Phase sitzt der Bot auf einem Ei
	local seatIndex
	for i = farm.data.nestCount, 1, -1 do local n = farm.data.nests[tostring(i)] if n and n.left > 0 then seatIndex = i end end
	local sit = seatIndex and clock % 30 < 15
	local seat = { Disabled = false }
	if sit then farm.seats[seatIndex] = seat end
	local pos = if sit then farm:world(Config.nestAt(seatIndex)) else Vector3.new(0, 0, 0)
	if clock % 20 < dt then pos = farm:world(Config.PiggyAt) end
	farm:step(dt, clock, { { player = player, pos = pos, seat = if sit then seat else nil } }, nil, function() end)
	for i = 1, farm.data.nestCount do farm:crack(i, clock, nil) end
	if clock > busy then
		busy = clock + 4
		for _, pad in Farm.pads(farm.data) do
			if pad.price <= farm.data.coins * 0.6 then farm:buyPad(pad) purchases += 1 busy = clock + 6 break end
		end
		for _, u in Config.Upgrades do
			local p = Economy.upgradePrice(u.id, farm.data.up[u.id] or 0)
			if p and p <= farm.data.coins * 0.3 then farm:upgrade(u.id) purchases += 1 break end
		end
		for _, item in farm.data.items do
			local n = farm.data.stats.fused farm:fuse(item.u) if farm.data.stats.fused ~= n then break end
		end
	end
	if farm.data.coins >= Economy.rebirthPrice(farm.data.rebirths) then farm:rebirth(clock) end
end
print(table.concat(log, "\n"))
print("Käufe", purchases, "Eier", farm.data.stats.hatched, "entdeckt", farm:have("found"), "Einkommen", farm.income, "Münzen", farm.data.coins)
process.exit(0)
