--!strict
-- Steuerung des Autos, in dem der eigene Spieler am Steuer sitzt.
-- VehicleSeat liefert Gas und Lenkung von Tastatur, Handy und Controller.
local Players = game:GetService("Players")

local Cars = {}

local player = Players.LocalPlayer
local current: VehicleSeat? = nil
local speed, yaw, turn = 0, 0, 0

local function driverSeat(): VehicleSeat?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	return if seat and seat:IsA("VehicleSeat") and seat.Name == "Fahrersitz" then seat else nil
end

function Cars.driving(): boolean
	return current ~= nil
end

function Cars.update(dt: number)
	local seat = driverSeat()
	local model = seat and seat.Parent
	local root = model and model:FindFirstChild("Fahrwerk") :: BasePart?
	if not seat or not model or not root then
		current = nil
		return
	end
	local drive = root:FindFirstChild("Antrieb") :: LinearVelocity
	local steer = root:FindFirstChild("Lenkung") :: AlignOrientation
	if seat ~= current then
		current = seat
		speed, turn = 0, 0
		local _, y = root.CFrame:ToOrientation()
		yaw = y
	end
	local top = model:GetAttribute("Tempo") :: number? or 60
	local throttle = seat.ThrottleFloat
	local target = if throttle >= 0 then throttle * top else throttle * top * 0.4
	-- gegen eine Wand gefahren: nicht weiter schieben
	local real = root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector)
	if math.abs(speed) > 12 and math.abs(real) < math.abs(speed) * 0.4 then
		speed = real
	end
	local braking = throttle * speed < 0
	local rate = if braking then top * 2.2 elseif throttle == 0 then top * 0.7 else top * 0.75
	speed += math.clamp(target - speed, -rate * dt, rate * dt)
	-- weich einlenken, bei hohem Tempo weniger
	turn += (seat.SteerFloat - turn) * math.min(1, dt * 7)
	local grip = 2.1 - math.abs(speed) / 100
	yaw -= turn * grip * math.clamp(speed / 22, -1, 1) * dt
	local direction = CFrame.Angles(0, yaw, 0)
	local velocity = direction.LookVector * speed
	steer.CFrame = direction
	drive.PlaneVelocity = Vector2.new(velocity.X, velocity.Z)
end

return Cars
