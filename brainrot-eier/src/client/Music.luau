--!strict
-- Leise Hintergrundmusik und Geräusche. Die Musik stammt von APM Music im Creator Store,
-- die Kasse von Pro Sound Effects. Alles andere liegt jedem Roblox-Client bei.
local SoundService = game:GetService("SoundService")
local Music = {}

local TRACKS = { "rbxassetid://9043887091", "rbxassetid://9043887320" }
local VOLUME = 0.12
local PING = "rbxasset://sounds/electronicpingshort.wav"

local song: Sound
local track, on = 0, true

local function nextTrack()
	track = track % #TRACKS + 1
	song.SoundId = TRACKS[track]
	song:Play()
end

function Music.start()
	song = Instance.new("Sound")
	song.Name = "Musik"
	song.Volume = VOLUME
	song.Parent = SoundService
	song.Ended:Connect(nextTrack)
	nextTrack()
end

function Music.toggle(): boolean
	on = not on
	song.Volume = if on then VOLUME else 0
	return on
end

local function play(id: string, volume: number, pitch: number)
	if not on then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = pitch
	s.Parent = SoundService
	s.Ended:Connect(function()
		s:Destroy()
	end)
	s:Play()
end

function Music.coins()
	play("rbxassetid://9113728049", 0.35, 1.1)
end

function Music.click()
	play(PING, 0.12, 1.4)
end

function Music.buy()
	play(PING, 0.25, 1.2)
	task.delay(0.08, play, PING, 0.25, 1.6)
end

-- je seltener, desto längere Tonleiter
function Music.hatch(rarity: number)
	for i = 0, math.min(rarity + 1, 8) do
		task.delay(i * 0.09, play, PING, 0.28, 0.9 * 2 ^ (({ 0, 4, 7, 12, 16, 19, 24, 28, 31 })[i + 1] / 12))
	end
end

return Music
