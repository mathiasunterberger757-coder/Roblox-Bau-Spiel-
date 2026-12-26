-- Spielt automatisch durch und zeigt, wann welcher Kauf möglich ist.
-- Der Bot kauft immer das Günstigste (Kaufplatte oder Verbesserung) und sammelt alle 10 s ein.
local env = require("./env")
local roblox = env.roblox
local Config = env.shared("Config")
local Economy = env.shared("Economy")
local Format = env.shared("Format")
local Tycoon = env.server("Tycoon")

for run = 0, 1 do
	local player = { UserId = 1, DisplayName = "Bot", SetAttribute = function() end }
	local data = Tycoon.newData()
	data.rebirths = run
	local casino = Tycoon.new(player, roblox.CFrame.new(), data, { notify = function() end, collected = function() end, now = os.time })
	print(`\nDurchlauf {run + 1}`)
	local t = 0
	while t < 4 * 3600 do
		t += 0.5
		casino:step(t, nil)
		if t % 10 == 0 then casino:collectAll() end
		if t % 240 == 0 and data.owned.car then -- alle vier Minuten eine Gästefahrt
			data.rides += 1
			casino:addCash(Economy.rideReward(data.owned, casino:perMinute()))
		end
		if t % 2 == 0 then
			local pad = nil
			for _, item in Economy.available(data.owned) do
				if not pad or item.price < pad.price then pad = item end
			end
			local target = if pad then pad.price else Economy.rebirthCost(run)
			for id in casino.stations do
				local cost = Economy.upgradeCost(id, casino:level(id))
				if cost and cost < target * 0.35 and cost <= data.cash then casino:upgrade(id) end
			end
			if pad and casino:buy(pad.id) then
				print(string.format("%6.1f min  %-12s %s", t / 60, pad.id, Format.money(pad.price)))
			elseif not pad and data.cash >= target then
				print(string.format("%6.1f min  NEUERÖFFNUNG", t / 60))
				break
			end
		end
	end
	casino:destroy()
end
