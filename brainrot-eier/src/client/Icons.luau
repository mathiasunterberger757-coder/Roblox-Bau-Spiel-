--!strict
-- Kleine 3D-Bilder von Kreaturen und Eiern für die Oberfläche.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Creatures = require(Shared:WaitForChild("Creatures"))
local Eggs = require(Shared:WaitForChild("Eggs"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Icons = {}
local cache: { [string]: Model } = {}

local function template(kind: string, id: string, look: string?): Model
	local key = kind .. id .. (look or "")
	if not cache[key] then
		local model = if kind == "egg" then Eggs.make(id) else Creatures.make(id, 1, look)
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
				local weld = part:FindFirstChildOfClass("Weld")
				if weld then
					weld:Destroy()
				end
			end
		end
		cache[key] = model
	end
	return cache[key]
end

local function show(parent: Instance, kind: string, id: string, look: string?): ViewportFrame
	local view = Ui.new("ViewportFrame", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(190, 186, 205),
		LightColor = Color3.fromRGB(255, 250, 240), LightDirection = Vector3.new(0.5, -1, 0.9),
	}, parent)
	local camera = Ui.new("Camera", { FieldOfView = 28 }, view)
	local height = if kind == "egg" then 2.2 else 2.35
	camera.CFrame = CFrame.lookAt(Vector3.new(5, 4.6, -10.6), Vector3.new(0, height, 0))
	view.CurrentCamera = camera
	local model = template(kind, id, look):Clone()
	model.Parent = view
	return view
end

function Icons.creature(parent: Instance, id: string, mutation: string?): ViewportFrame
	return show(parent, "creature", id, mutation)
end

function Icons.egg(parent: Instance, id: string): ViewportFrame
	return show(parent, "egg", id)
end

return Icons
