--!strict
local Text = require(script.Parent.Text)
local Format = {}

local UNITS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp" }

-- rundet ab, damit nie mehr angezeigt wird, als man hat
function Format.number(value: number): string
	value = math.floor(value)
	local unit, shown = 1, value
	while shown >= 1000 and unit < #UNITS do
		shown /= 1000
		unit += 1
	end
	if unit == 1 then
		return tostring(value)
	end
	local digits = if shown >= 100 then 0 elseif shown >= 10 then 1 else 2
	local scale = 10 ^ digits
	local text = string.format(`%.{digits}f`, math.floor(shown * scale + 1e-6) / scale)
	if digits > 0 then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	if Text.german then
		text = text:gsub("%.", ",")
	end
	return text .. UNITS[unit]
end

-- Einkommen pro Sekunde: kleine Werte mit einer Nachkommastelle, sonst wirkt 1,8 wie 1
function Format.rate(value: number): string
	if value >= 10 then
		return Format.number(value)
	end
	local text = string.format("%.1f", math.floor(value * 10 + 1e-6) / 10):gsub("%.0$", "")
	if Text.german then
		text = text:gsub("%.", ",")
	end
	return text
end

function Format.time(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

function Format.percent(share: number): string
	local p = share * 100
	local text = if p >= 10 then string.format("%.1f", p) elseif p >= 1 then string.format("%.2f", p) else string.format("%.3f", p)
	if Text.german then
		text = text:gsub("%.", ",")
	end
	return text .. " %"
end

return Format
