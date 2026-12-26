--!strict
-- Alle Texte gibt es auf Deutsch und Englisch, Deutsch für Spieler mit deutschem Roblox.
export type Pair = { de: string, en: string }
local Text = { german = true }

function Text.setLocale(locale: string)
	Text.german = locale:lower():sub(1, 2) == "de"
end

function Text.t(de: string, en: string): string
	return if Text.german then de else en
end

function Text.pick(pair: Pair): string
	return if Text.german then pair.de else pair.en
end

return Text
