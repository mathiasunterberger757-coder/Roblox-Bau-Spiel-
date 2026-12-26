--!strict
-- Baukasten: kleine Helfer, aus denen Gebäude, Geräte und Deko bestehen.
local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)

local Kit = {}

export type Extra = { [string]: any }

local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)
Kit.Metal = { Material = Enum.Material.Metal, Reflectance = 0.12 }
Kit.Marble = { Material = Enum.Material.Marble, Reflectance = 0.06 }
Kit.Neon = { Material = Enum.Material.Neon, CanCollide = false, CastShadow = false }
Kit.Wood = { Material = Enum.Material.Wood }
Kit.Fabric = { Material = Enum.Material.Fabric }

local function finish(p: BasePart, parent: Instance?, cf: CFrame, size: Vector3, color: Color3, extra: Extra?)
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	if math.max(size.X, size.Y, size.Z) < 3 then
		p.CastShadow = false
	end
	if extra then
		for key, value in extra do
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
end

function Kit.model(name: string, parent: Instance?): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Kit.with(base: Extra, more: Extra): Extra
	local out = table.clone(base)
	for key, value in more do
		out[key] = value
	end
	return out
end

function Kit.box(parent: Instance?, cf: CFrame, size: Vector3, color: Color3, extra: Extra?): Part
	local p = Instance.new("Part")
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	finish(p, parent, cf, size, color, extra)
	return p
end

function Kit.wedge(parent: Instance?, cf: CFrame, size: Vector3, color: Color3, extra: Extra?): WedgePart
	local p = Instance.new("WedgePart")
	finish(p, parent, cf, size, color, extra)
	return p
end

function Kit.ball(parent: Instance?, cf: CFrame, diameter: number, color: Color3, extra: Extra?): Part
	local p = Kit.box(nil, cf, Vector3.one * diameter, color, extra)
	p.Shape = Enum.PartType.Ball
	p.Parent = parent
	return p
end

-- stehender Zylinder
function Kit.cylinder(parent: Instance?, cf: CFrame, height: number, diameter: number, color: Color3, extra: Extra?): Part
	local p = Kit.box(nil, cf * UPRIGHT, Vector3.new(height, diameter, diameter), color, extra)
	p.Shape = Enum.PartType.Cylinder
	p.Parent = parent
	return p
end

-- liegende Scheibe, deren Achse nach vorne (z) zeigt
function Kit.disc(parent: Instance?, cf: CFrame, thickness: number, diameter: number, color: Color3, extra: Extra?): Part
	local p = Kit.box(nil, cf * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(thickness, diameter, diameter), color, extra)
	p.Shape = Enum.PartType.Cylinder
	p.Parent = parent
	return p
end

-- Quader mit runden senkrechten Kanten
function Kit.rounded(parent: Instance?, cf: CFrame, size: Vector3, radius: number, color: Color3, extra: Extra?)
	Kit.box(parent, cf, Vector3.new(size.X - 2 * radius, size.Y, size.Z), color, extra)
	Kit.box(parent, cf, Vector3.new(size.X, size.Y, size.Z - 2 * radius), color, extra)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			Kit.cylinder(parent, cf * CFrame.new(x * (size.X / 2 - radius), 0, z * (size.Z / 2 - radius)), size.Y, radius * 2, color, extra)
		end
	end
end

-- Oval: Quader mit zwei Halbkreisen
function Kit.oval(parent: Instance?, cf: CFrame, size: Vector3, color: Color3, extra: Extra?)
	local straight = size.X - size.Z
	Kit.box(parent, cf, Vector3.new(straight, size.Y, size.Z), color, extra)
	for _, x in { -1, 1 } do
		Kit.cylinder(parent, cf * CFrame.new(x * straight / 2, 0, 0), size.Y, size.Z, color, extra)
	end
end

function Kit.light(parent: Instance, color: Color3, range: number, brightness: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Parent = parent
end

function Kit.surface(target: BasePart, face: Enum.NormalId, pixels: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixels
	gui.LightInfluence = 0
	gui.MaxDistance = 220
	gui.Parent = target
	return gui
end

function Kit.label(parent: Instance, text: string, color: Color3, position: UDim2?, size: UDim2?): TextLabel
	local label = Instance.new("TextLabel")
	label.Position = position or UDim2.fromScale(0, 0)
	label.Size = size or UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text
	label.Parent = parent
	return label
end

function Kit.frame(parent: Instance, color: Color3, position: UDim2, size: UDim2, radius: number?): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Size = size
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(radius, 0)
		corner.Parent = frame
	end
	frame.Parent = parent
	return frame
end

function Kit.gradient(target: Instance, from: Color3, to: Color3, rotation: number?)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(from, to)
	gradient.Rotation = rotation or 90
	gradient.Parent = target
end

function Kit.stroke(target: Instance, color: Color3, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = target
	return stroke
end

-- Schildschrift mit Farbverlauf und dunkler Kontur
function Kit.neonText(parent: Instance, text: string, position: UDim2?, size: UDim2?): TextLabel
	local label = Kit.label(parent, text, Color3.new(1, 1, 1), position, size)
	Kit.gradient(label, Color3.fromRGB(190, 246, 255), Color3.fromRGB(255, 140, 214))
	Kit.stroke(label, Theme.night, 2)
	return label
end

-- Leuchtröhre zwischen zwei Punkten
function Kit.tube(parent: Instance, a: Vector3, b: Vector3, thickness: number, color: Color3)
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	Kit.box(parent, CFrame.lookAt((a + b) / 2, b, up), Vector3.new(thickness, thickness, (b - a).Magnitude + thickness), color, Kit.Neon)
end

-- Säule mit Fuß und Kapitell, `cf` am Boden
function Kit.column(parent: Instance, cf: CFrame, height: number, width: number, shaft: Color3, trim: Color3)
	Kit.box(parent, cf * CFrame.new(0, 0.5, 0), Vector3.new(width * 1.5, 1, width * 1.5), trim, Kit.Metal)
	Kit.cylinder(parent, cf * CFrame.new(0, height / 2, 0), height, width, shaft, Kit.Marble)
	Kit.cylinder(parent, cf * CFrame.new(0, 1.25, 0), 0.5, width * 1.3, trim, Kit.Metal)
	Kit.cylinder(parent, cf * CFrame.new(0, height - 1.2, 0), 0.5, width * 1.3, trim, Kit.Metal)
	Kit.box(parent, cf * CFrame.new(0, height - 0.5, 0), Vector3.new(width * 1.5, 1, width * 1.5), trim, Kit.Metal)
end

function Kit.plant(parent: Instance, cf: CFrame)
	Kit.cylinder(parent, cf * CFrame.new(0, 0.9, 0), 1.8, 2, Theme.marbleDark, Kit.Marble)
	Kit.cylinder(parent, cf * CFrame.new(0, 1.8, 0), 0.25, 2.2, Theme.gold, Kit.Metal)
	for i = 0, 6 do
		local lean = if i == 0 then 0 else 0.5
		Kit.box(parent, cf * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.Angles(lean, 0, 0) * CFrame.new(0, 1.7, 0), Vector3.new(0.8, 3.4, 0.15), Theme.leaf, { Material = Enum.Material.Grass, CanCollide = false })
	end
end

function Kit.palm(parent: Instance, cf: CFrame, height: number)
	local top = cf
	local pieces = 6
	for i = 1, pieces do
		local nextTop = top * CFrame.Angles(0.04, 0, 0) * CFrame.new(0, height / pieces, 0)
		Kit.cylinder(parent, top * CFrame.Angles(0.04, 0, 0) * CFrame.new(0, height / pieces / 2, 0), height / pieces + 0.2, 1.7 - i * 0.12, Color3.fromRGB(126, 92, 62), Kit.with(Kit.Wood, { CanCollide = false }))
		top = nextTop
	end
	for i = 0, 8 do
		local turn = top * CFrame.Angles(0, i * math.pi * 2 / 9, 0)
		Kit.box(parent, turn * CFrame.Angles(0.25, 0, 0) * CFrame.new(0, 0.2, -2.2), Vector3.new(1.5, 0.2, 4.6), Theme.leaf, { Material = Enum.Material.Grass, CanCollide = false })
		Kit.box(parent, turn * CFrame.new(0, 0.3, -4.2) * CFrame.Angles(-0.55, 0, 0) * CFrame.new(0, 0.1, -1.9), Vector3.new(1.1, 0.2, 4.2), Color3.fromRGB(66, 146, 78), { Material = Enum.Material.Grass, CanCollide = false })
	end
end

return Kit
