--!strict
-- Leise Hintergrundmusik und der einzige Geldsound (beim Abholen an der Kasse).
-- Alle Aufnahmen stammen von offiziellen Roblox-Partnern im Creator Store
-- (APM Music, Pro Sound Effects) und sind für Erlebnisse auf Roblox freigegeben.
local SoundService = game:GetService("SoundService")

local Music = {}

local TRACKS = {
	"rbxassetid://9043887091", -- Lo-fi Chill A (APMOfficial)
	"rbxassetid://9043887320", -- Lo-fi Chill C (APMOfficial)
}
local VOLUME = 0.12
local DRAWER = "rbxassetid://9113728049" -- Cash Register 2 (ProSoundEffects)
local BELL = "rbxasset://sounds/electronicpingshort.wav" -- liegt jedem Roblox-Client bei

local song: Sound
local track = 0
local on = true

local function nextTrack()
	track = track % #TRACKS + 1
	song.SoundId = TRACKS[track]
	song:Play()
end

function Music.start()
	song = Instance.new("Sound")
	song.Name = "Hintergrundmusik"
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

-- "Ka-tsching": Schublade und Glöckchen
function Music.cash()
	play(DRAWER, 0.5, 1)
	play(BELL, 0.3, 1.7)
	task.delay(0.09, play, BELL, 0.3, 2.2)
end

return Music
