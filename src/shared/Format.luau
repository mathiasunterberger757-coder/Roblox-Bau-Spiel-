--!strict
local Format = {}

local UNITS = { "", "K", "M", "B", "T", "Qa", "Qi" }

function Format.money(value: number): string
	value = math.floor(value)
	local unit = 1
	local shown = value
	while shown >= 1000 and unit < #UNITS do
		shown /= 1000
		unit += 1
	end
	if unit == 1 then
		return `{value} $`
	end
	-- abrunden, damit nie mehr angezeigt wird, als man hat
	local digits = if shown >= 100 then 0 elseif shown >= 10 then 1 else 2
	local scale = 10 ^ digits
	local text = string.format(`%.{digits}f`, math.floor(shown * scale + 1e-6) / scale)
	if digits > 0 then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return `{(text:gsub("%.", ","))}{UNITS[unit]} $`
end

return Format
