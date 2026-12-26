--!strict
-- Bausteine der Oberfläche: helle Karten, dicke dunkle Ränder, runde Schrift.
local TweenService = game:GetService("TweenService")
local Ui = {}

local rgb = Color3.fromRGB
Ui.ink = rgb(44, 32, 84)
Ui.cream = rgb(255, 247, 230)
Ui.sand = rgb(244, 226, 194)
Ui.white = rgb(255, 255, 255)
Ui.yellow = rgb(255, 212, 66)
Ui.orange = rgb(255, 150, 52)
Ui.pink = rgb(255, 104, 160)
Ui.red = rgb(255, 88, 96)
Ui.green = rgb(98, 214, 92)
Ui.blue = rgb(74, 172, 255)
Ui.violet = rgb(156, 104, 255)
Ui.gray = rgb(176, 170, 190)

export type Props = { [string]: any }

function Ui.new(class: string, props: Props, parent: Instance?): any
	local instance = Instance.new(class)
	for key, value in props do
		(instance :: any)[key] = value
	end
	instance.Parent = parent
	return instance
end

function Ui.round(target: Instance, radius: number)
	Ui.new("UICorner", { CornerRadius = UDim.new(0, radius) }, target)
end

function Ui.edge(target: Instance, thickness: number, color: Color3?): UIStroke
	return Ui.new("UIStroke", { Color = color or Ui.ink, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, target)
end

function Ui.shade(target: Instance, color: Color3)
	Ui.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color:Lerp(Ui.white, 0.28), color:Lerp(Ui.ink, 0.06)) }, target)
end

-- Karte mit Rand; Farbe über einen Verlauf
function Ui.card(parent: Instance?, x: number, y: number, w: number, h: number, color: Color3, radius: number?): Frame
	local f = Ui.new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
	Ui.round(f, radius or 14)
	Ui.edge(f, 3)
	return f
end

-- Schrift: hell mit dunklem Rand (outline) oder dunkel ohne
function Ui.label(parent: Instance?, x: number, y: number, w: number, h: number, text: string, size: number, color: Color3?, align: string?, outline: boolean?): TextLabel
	local l = Ui.new("TextLabel", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne,
		Text = text, TextSize = size, TextColor3 = color or Ui.ink, TextWrapped = true,
		TextXAlignment = (Enum.TextXAlignment :: any)[align or "Left"],
	}, parent)
	if outline then
		Ui.new("UIStroke", { Color = Ui.ink, Thickness = math.clamp(size / 11, 1.5, 3.5) }, l)
	end
	return l
end

-- Schrift, die sich in ihr Feld einpasst
function Ui.fit(label: TextLabel | TextButton, max: number)
	label.TextScaled = true
	Ui.new("UITextSizeConstraint", { MaxTextSize = max, MinTextSize = 8 }, label)
end

function Ui.button(parent: Instance?, x: number, y: number, w: number, h: number, text: string, size: number, color: Color3, onClick: (() -> ())?): TextButton
	local b = Ui.new("TextButton", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0,
		AutoButtonColor = true, Text = "",
	}, parent)
	Ui.round(b, 14)
	Ui.edge(b, 3)
	local shine = Ui.new("Frame", { Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0.4, 0), BackgroundColor3 = Ui.white, BackgroundTransparency = 0.72, BorderSizePixel = 0 }, b)
	Ui.round(shine, 10)
	local l = Ui.label(b, 0, 0, 0, 0, text, size, Ui.white, "Center", true)
	l.Name = "Text"
	l.Size = UDim2.new(1, -10, 1, -4)
	l.Position = UDim2.fromOffset(5, 1)
	Ui.fit(l, size)
	local scale = Ui.new("UIScale", {}, b)
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.1), { Scale = 1.05 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.1), { Scale = 1 }):Play()
	end)
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end

function Ui.setButton(b: TextButton, text: string, color: Color3?)
	(b:FindFirstChild("Text") :: TextLabel).Text = text
	if color then
		b.BackgroundColor3 = color
	end
end

function Ui.bar(parent: Instance?, x: number, y: number, w: number, h: number, color: Color3): (Frame, Frame)
	local back = Ui.card(parent, x, y, w, h, Ui.ink, h / 2)
	local fill = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = color, BorderSizePixel = 0 }, back)
	Ui.round(fill, h / 2)
	return back, fill
end

function Ui.scroll(parent: Instance?, x: number, y: number, w: number, h: number): ScrollingFrame
	return Ui.new("ScrollingFrame", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 8, ScrollBarImageColor3 = Ui.ink, CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
	}, parent)
end

function Ui.clear(target: Instance)
	for _, child in target:GetChildren() do
		child:Destroy()
	end
end

-- kurzes Aufploppen
function Ui.pop(target: Instance, from: number?)
	local scale = target:FindFirstChildOfClass("UIScale") or Ui.new("UIScale", {}, target)
	scale.Scale = from or 0.7
	TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

return Ui
