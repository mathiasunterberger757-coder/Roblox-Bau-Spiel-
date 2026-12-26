--!strict
-- Der Server beschreibt den Weg eines Gastes als Text-Attribut, die Clients
-- berechnen daraus flüssig die Position. So läuft kein Gast ruckelig übers Netz.
local GuestPath = {}

export type Move = { start: number, speed: number, face: Vector3, points: { Vector3 }, sit: boolean }

local function measure(points: { Vector3 }): number
	local length = 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
	end
	return length
end

function GuestPath.duration(points: { Vector3 }, speed: number): number
	return measure(points) / speed
end

function GuestPath.encode(start: number, speed: number, face: Vector3, sit: boolean, points: { Vector3 }): string
	local out = { string.format("%.3f|%.2f|%.2f,%.2f,%.2f|%s", start, speed, face.X, face.Y, face.Z, if sit then "1" else "0") }
	for _, p in points do
		table.insert(out, string.format("%.2f,%.2f,%.2f", p.X, p.Y, p.Z))
	end
	return table.concat(out, "|")
end

local function vector(text: string): Vector3
	local n = text:split(",")
	return Vector3.new(tonumber(n[1]) or 0, tonumber(n[2]) or 0, tonumber(n[3]) or 0)
end

function GuestPath.decode(text: string): Move
	local parts = text:split("|")
	local points = {}
	for i = 5, #parts do
		table.insert(points, vector(parts[i]))
	end
	return {
		start = tonumber(parts[1]) or 0,
		speed = tonumber(parts[2]) or 1,
		face = vector(parts[3]),
		points = points,
		sit = parts[4] == "1",
	}
end

-- Position, Blickpunkt und ob der Gast gerade läuft
function GuestPath.sample(move: Move, now: number): (Vector3, Vector3, boolean)
	local travelled = math.max(0, now - move.start) * move.speed
	local points = move.points
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local segment = (b - a).Magnitude
		if travelled < segment then
			return a:Lerp(b, travelled / segment), b, true
		end
		travelled -= segment
	end
	return points[#points], move.face, false
end

return GuestPath
