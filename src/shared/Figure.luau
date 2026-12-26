--!strict
-- Eine Figur aus abgerundeten Teilen, für Gäste (bewegt) und Personal (steht).
local Theme = require(script.Parent.Theme)

local Figure = {}

export type Style = {
	skin: Color3,
	top: Color3,
	bottom: Color3,
	hair: Color3,
	hairStyle: number, -- 1 kurz, 2 lang, 3 Dutt, 4 Zylinderhut, 5 Kappe
	suit: boolean, -- Hemdbrust und Fliege
	glow: boolean?, -- goldene Schuhe und Hut für VIPs
}

type Bit = {
	size: Vector3,
	at: Vector3,
	joint: number, -- 0 Körper, 1/2 Bein links/rechts, 3/4 Arm links/rechts
	color: string,
	shape: Enum.PartType?,
	mesh: Enum.MeshType?,
	turn: CFrame?,
}

local UP = CFrame.Angles(0, 0, math.pi / 2)
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball

local HIP, SHOULDER = 2.1, 3.85
local JOINT: { [number]: Vector3 } = {
	[0] = Vector3.zero,
	[1] = Vector3.new(-0.42, HIP, 0),
	[2] = Vector3.new(0.42, HIP, 0),
	[3] = Vector3.new(-1.1, SHOULDER, 0),
	[4] = Vector3.new(1.1, SHOULDER, 0),
}

local BASE: { Bit } = {
	{ size = Vector3.new(1.65, 1.3, 0.95), at = Vector3.new(0, 3.4, 0), joint = 0, color = "top" },
	{ size = Vector3.new(0.95, 1.65, 0.95), at = Vector3.new(0, 3.95, 0), joint = 0, color = "top", shape = CYL }, -- runde Schultern
	{ size = Vector3.new(1.5, 0.75, 0.9), at = Vector3.new(0, 2.4, 0), joint = 0, color = "bottom" },
	{ size = Vector3.new(0.4, 0.5, 0.5), at = Vector3.new(0, 4.5, 0), joint = 0, color = "skin", shape = CYL, turn = UP },
	{ size = Vector3.new(1.25, 1.25, 1.25), at = Vector3.new(0, 5.2, 0), joint = 0, color = "skin", mesh = Enum.MeshType.Head },
	{ size = Vector3.new(1.9, 0.72, 0.72), at = Vector3.new(-0.42, 1.2, 0), joint = 1, color = "bottom", shape = CYL, turn = UP },
	{ size = Vector3.new(1.9, 0.72, 0.72), at = Vector3.new(0.42, 1.2, 0), joint = 2, color = "bottom", shape = CYL, turn = UP },
	{ size = Vector3.new(0.7, 0.36, 1.15), at = Vector3.new(-0.42, 0.18, -0.16), joint = 1, color = "shoe" },
	{ size = Vector3.new(0.7, 0.36, 1.15), at = Vector3.new(0.42, 0.18, -0.16), joint = 2, color = "shoe" },
	{ size = Vector3.new(1.5, 0.56, 0.56), at = Vector3.new(-1.12, 3.2, 0), joint = 3, color = "top", shape = CYL, turn = UP },
	{ size = Vector3.new(1.5, 0.56, 0.56), at = Vector3.new(1.12, 3.2, 0), joint = 4, color = "top", shape = CYL, turn = UP },
	{ size = Vector3.new(0.55, 0.55, 0.55), at = Vector3.new(-1.12, 2.35, 0), joint = 3, color = "skin", shape = BALL },
	{ size = Vector3.new(0.55, 0.55, 0.55), at = Vector3.new(1.12, 2.35, 0), joint = 4, color = "skin", shape = BALL },
}

local HAIR: { { Bit } } = {
	{ { size = Vector3.new(1.45, 1.1, 1.45), at = Vector3.new(0, 5.62, 0.14), joint = 0, color = "hair", mesh = Enum.MeshType.Sphere } },
	{
		{ size = Vector3.new(1.5, 1.15, 1.5), at = Vector3.new(0, 5.6, 0.16), joint = 0, color = "hair", mesh = Enum.MeshType.Sphere },
		{ size = Vector3.new(1.4, 1.9, 0.6), at = Vector3.new(0, 4.8, 0.55), joint = 0, color = "hair", mesh = Enum.MeshType.Sphere },
	},
	{
		{ size = Vector3.new(1.45, 1.1, 1.45), at = Vector3.new(0, 5.62, 0.14), joint = 0, color = "hair", mesh = Enum.MeshType.Sphere },
		{ size = Vector3.new(0.75, 0.75, 0.75), at = Vector3.new(0, 6.2, 0.5), joint = 0, color = "hair", shape = BALL },
	},
	{
		{ size = Vector3.new(0.12, 1.9, 1.9), at = Vector3.new(0, 5.82, 0), joint = 0, color = "hat", shape = CYL, turn = UP },
		{ size = Vector3.new(0.95, 1.2, 1.2), at = Vector3.new(0, 6.32, 0), joint = 0, color = "hat", shape = CYL, turn = UP },
		{ size = Vector3.new(0.2, 1.24, 1.24), at = Vector3.new(0, 5.98, 0), joint = 0, color = "band", shape = CYL, turn = UP },
	},
	{
		{ size = Vector3.new(1.42, 1, 1.42), at = Vector3.new(0, 5.62, 0.1), joint = 0, color = "band", mesh = Enum.MeshType.Sphere },
		{ size = Vector3.new(0.9, 0.12, 0.75), at = Vector3.new(0, 5.72, -0.8), joint = 0, color = "band" },
	},
}

local SUIT: { Bit } = {
	{ size = Vector3.new(0.6, 1.3, 0.1), at = Vector3.new(0, 3.65, -0.47), joint = 0, color = "shirt" },
	{ size = Vector3.new(0.5, 0.22, 0.14), at = Vector3.new(0, 4.22, -0.52), joint = 0, color = "bow" },
}

export type Rig = { parts: { BasePart }, joints: { number }, offsets: { CFrame } }

function Figure.build(model: Instance, style: Style): Rig
	local colors: { [string]: Color3 } = {
		skin = style.skin,
		top = style.top,
		bottom = style.bottom,
		hair = style.hair,
		shoe = if style.glow then Theme.gold else Theme.black,
		hat = Theme.black,
		band = if style.glow then Theme.gold else Theme.red,
		shirt = Theme.white,
		bow = if style.glow then Theme.gold else Theme.red,
	}
	local rig: Rig = { parts = {}, joints = {}, offsets = {} }
	local function add(bit: Bit)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = bit.joint == 0
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Material = Enum.Material.SmoothPlastic
		part.Size = bit.size
		part.Color = colors[bit.color]
		if bit.shape then
			part.Shape = bit.shape
		end
		if bit.mesh then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = bit.mesh
			mesh.Parent = part
			if bit.mesh == Enum.MeshType.Head then
				local face = Instance.new("Decal")
				face.Texture = "rbxasset://textures/face.png" -- liegt jedem Client bei
				face.Face = Enum.NormalId.Front
				face.Parent = part
			end
		end
		part.Parent = model
		table.insert(rig.parts, part)
		table.insert(rig.joints, bit.joint)
		table.insert(rig.offsets, CFrame.new(bit.at - JOINT[bit.joint]) * (bit.turn or CFrame.identity))
	end
	for _, bit in BASE do
		add(bit)
	end
	for _, bit in HAIR[style.hairStyle] do
		add(bit)
	end
	if style.suit then
		for _, bit in SUIT do
			add(bit)
		end
	end
	return rig
end

-- `angles`: Beugung für Bein links/rechts, Arm links/rechts (positiv = nach vorne)
function Figure.pose(rig: Rig, root: CFrame, angles: { number }, frames: { CFrame })
	local joints = { [0] = root }
	for i = 1, 4 do
		joints[i] = root * CFrame.new(JOINT[i]) * CFrame.Angles(angles[i], 0, 0)
	end
	for i, joint in rig.joints do
		table.insert(frames, joints[joint] * rig.offsets[i])
	end
end

function Figure.static(parent: Instance, root: CFrame, style: Style, angles: { number }?)
	local model = Instance.new("Model")
	model.Name = "Personal"
	local rig = Figure.build(model, style)
	local frames: { CFrame } = {}
	Figure.pose(rig, root, angles or { 0, 0, 0.7, 0.7 }, frames)
	for i, part in rig.parts do
		part.CFrame = frames[i]
	end
	model.Parent = parent
end

return Figure
