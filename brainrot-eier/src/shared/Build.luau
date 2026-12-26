--!strict
-- Baukasten für Figuren und Deko. Ursprung ist unten in der Mitte, vorne ist -Z.
-- Alle Teile hängen an einer verankerten Wurzel, bewegt wird nur die Wurzel.
local Build = {}
Build.__index = Build

export type Paint = (color: Color3, index: number) -> (Color3, Enum.Material?, number?)
export type Extra = { [string]: any }
export type Build = typeof(setmetatable({} :: { model: Model, root: Part, scale: number, count: number, paint: Paint?, solid: boolean }, Build))

local rgb = Color3.fromRGB
local WHITE, BLACK, PINK = rgb(255, 255, 255), rgb(28, 24, 34), rgb(255, 138, 160)
Build.Neon = { Material = Enum.Material.Neon }
Build.Metal = { Material = Enum.Material.Metal, Reflectance = 0.15 }
Build.Glass = { Material = Enum.Material.Glass, Transparency = 0.45 }
Build.Wood = { Material = Enum.Material.WoodPlanks }

-- solid = true: Teile sind fest verankert und halten Spieler auf
function Build.new(name: string, scale: number?, paint: Paint?, solid: boolean?): Build
	local model = Instance.new("Model")
	model.Name = name
	local root = Instance.new("Part")
	root.Name = "Wurzel"
	root.Size = Vector3.one * 0.2
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.CFrame = CFrame.new()
	root.Parent = model
	model.PrimaryPart = root
	return setmetatable({ model = model, root = root, scale = scale or 1, count = 0, paint = paint, solid = solid == true }, Build)
end

function Build.add(self: Build, part: BasePart, cf: CFrame, size: Vector3, color: Color3, extra: Extra?): BasePart
	self.count += 1
	local s = self.scale
	part.Size = size * s
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.CanTouch = false
	part.CanQuery = false
	if extra then
		for key, value in extra do
			(part :: any)[key] = value
		end
	end
	if self.paint then
		local c, material, shine = self.paint(color, self.count)
		part.Color = c
		if material and part.Transparency < 0.3 then
			part.Material = material
		end
		if shine then
			part.Reflectance = shine
		end
	end
	local offset = CFrame.new(cf.Position * s) * cf.Rotation
	part.CFrame = offset
	if self.solid then
		part.Anchored = true
	else
		part.Anchored = false
		part.CanCollide = false
		part.Massless = true
		local weld = Instance.new("Weld")
		weld.Part0 = self.root
		weld.Part1 = part
		weld.C0 = offset
		weld.Parent = part
	end
	part.CastShadow = math.max(size.X, size.Y, size.Z) * s > 1.6
	part.Parent = self.model
	return part
end

local function frame(x: number, y: number, z: number, rot: CFrame?): CFrame
	return if rot then CFrame.new(x, y, z) * rot else CFrame.new(x, y, z)
end

function Build.box(self: Build, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, rot: CFrame?, extra: Extra?): BasePart
	return self:add(Instance.new("Part"), frame(x, y, z, rot), Vector3.new(sx, sy, sz), color, extra)
end

-- Ellipsoid
function Build.ball(self: Build, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, rot: CFrame?, extra: Extra?): BasePart
	local part = self:add(Instance.new("Part"), frame(x, y, z, rot), Vector3.new(sx, sy, sz), color, extra)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

-- stehender Zylinder, mit rot in jede Richtung drehbar
function Build.cyl(self: Build, x: number, y: number, z: number, height: number, diameter: number, color: Color3, rot: CFrame?, extra: Extra?): BasePart
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	return self:add(part, frame(x, y, z, rot) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(height, diameter, diameter), color, extra)
end

-- Scheibe, die nach vorne zeigt
function Build.disc(self: Build, x: number, y: number, z: number, thick: number, diameter: number, color: Color3, extra: Extra?): BasePart
	return self:cyl(x, y, z, thick, diameter, color, CFrame.Angles(math.pi / 2, 0, 0), extra)
end

function Build.wedge(self: Build, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, rot: CFrame?, extra: Extra?): BasePart
	return self:add(Instance.new("WedgePart"), frame(x, y, z, rot), Vector3.new(sx, sy, sz), color, extra)
end

-- Kegel: klein als glatte Spitze, groß als feine Stufen
function Build.cone(self: Build, x: number, y: number, z: number, height: number, diameter: number, color: Color3, rot: CFrame?, extra: Extra?)
	local base = frame(x, y, z, rot)
	if diameter < 1.3 then
		local cf = base * CFrame.new(0, height * 0.32, 0)
		self:ball(cf.X, cf.Y, cf.Z, diameter, height * 1.36, diameter, color, cf.Rotation, extra)
		return
	end
	local steps = 9
	for i = 0, steps - 1 do
		local cf = base * CFrame.new(0, height * (i + 0.5) / steps, 0)
		self:cyl(cf.X, cf.Y, cf.Z, height / steps, diameter * (1 - i / steps * 0.94), color, cf.Rotation, extra)
	end
end

-- Glubschaugen mit Glanzpunkt; look verschiebt die Pupillen
function Build.eyes(self: Build, y: number, z: number, gap: number, size: number, look: number?, lid: Color3?)
	for _, side in { -1, 1 } do
		local x = side * gap
		self:ball(x, y, z, size, size * 1.12, size * 0.7, WHITE)
		self:ball(x + (look or 0) - side * size * 0.07, y - size * 0.03, z - size * 0.24, size * 0.56, size * 0.64, size * 0.32, BLACK)
		self:ball(x + (look or 0) - side * size * 0.07 + size * 0.12, y + size * 0.15, z - size * 0.37, size * 0.18, size * 0.18, size * 0.1, WHITE)
		if lid then
			self:ball(x, y + size * 0.3, z - size * 0.04, size * 1.08, size * 0.62, size * 0.8, lid, CFrame.Angles(0, 0, side * -0.18))
		end
	end
end

-- offener Mund mit Zunge
function Build.mouth(self: Build, y: number, z: number, width: number, height: number)
	self:ball(0, y, z, width, height, 0.22, rgb(96, 24, 44))
	self:ball(0, y - height * 0.2, z - 0.05, width * 0.62, height * 0.45, 0.2, rgb(240, 96, 116))
end

function Build.cheeks(self: Build, y: number, z: number, gap: number, size: number)
	for _, side in { -1, 1 } do
		self:ball(side * gap, y, z, size, size * 0.62, 0.16, PINK, CFrame.Angles(0, side * -0.35, 0))
	end
end

-- Beine mit Füßen; n = 2 oder 4
function Build.legs(self: Build, n: number, height: number, gapX: number, gapZ: number, thick: number, color: Color3, foot: Color3?)
	for _, x in { -1, 1 } do
		for _, z in if n == 4 then { -1, 1 } else { 0 } do
			self:cyl(x * gapX, height / 2, z * gapZ, height, thick, color)
			self:ball(x * gapX, thick * 0.28, z * gapZ - thick * 0.25, thick * 1.45, thick * 0.65, thick * 1.8, foot or color)
		end
	end
end

function Build.arms(self: Build, y: number, x: number, length: number, thick: number, color: Color3, angle: number, hand: Color3?)
	for _, side in { -1, 1 } do
		local rot = CFrame.Angles(0, 0, side * angle)
		local cf = CFrame.new(side * x, y, 0) * rot * CFrame.new(0, -length / 2, 0)
		self:cyl(cf.X, cf.Y, cf.Z, length, thick, color, rot)
		local tip = cf * CFrame.new(0, -length / 2, 0)
		self:ball(tip.X, tip.Y, tip.Z, thick * 1.5, thick * 1.5, thick * 1.5, hand or color)
	end
end

function Build.crown(self: Build, y: number, size: number, z: number?)
	local gold = rgb(255, 205, 64)
	self:cyl(0, y, z or 0, size * 0.35, size, gold, nil, Build.Metal)
	for i = 0, 4 do
		local a = i * math.pi * 2 / 5 - math.pi / 2
		local x, pz = math.cos(a) * size * 0.42, math.sin(a) * size * 0.42 + (z or 0)
		self:cone(x, y + size * 0.15, pz, size * 0.42, size * 0.26, gold, nil, Build.Metal)
		self:ball(x, y + size * 0.6, pz, size * 0.15, size * 0.15, size * 0.15, rgb(255, 70, 110))
	end
end

function Build.finish(self: Build): Model
	return self.model
end

return Build
