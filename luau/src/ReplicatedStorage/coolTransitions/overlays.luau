local images = require(script.Parent.images)

-- FadeEffect

local FadeEffect = {}
FadeEffect.__index = FadeEffect

function FadeEffect.new()
	return setmetatable({ _frame = nil :: Frame? }, FadeEffect)
end

function FadeEffect:Build(gui: ScreenGui, _sw: number, _sh: number, color: Color3)
	local frame = Instance.new("Frame")
	frame.Name = "Fade"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = gui
	self._frame = frame
end

function FadeEffect:Prepare(_origin: string) end

function FadeEffect:Update(progress: number, direction: string)
	local alpha = if direction == "In" then progress else 1 - progress
	self._frame.BackgroundTransparency = 1 - alpha
	self._frame.Visible = alpha > 0.01
end

function FadeEffect:Show()
	self._frame.BackgroundTransparency = 0
	self._frame.Visible = true
end

function FadeEffect:Hide()
	self._frame.BackgroundTransparency = 1
	self._frame.Visible = false
end

function FadeEffect:Destroy()
	self._frame:Destroy()
end

-- ShapeEffect (iris, diamond, box)

local ShapeEffect = {}
ShapeEffect.__index = ShapeEffect

function ShapeEffect.new(mode: string)
	return setmetatable({
		_mode = mode,
		_element = nil :: GuiObject?,
		_maxSize = 0,
		_originX = 0,
		_originY = 0,
		_screenWidth = 0,
		_screenHeight = 0,
	}, ShapeEffect)
end

function ShapeEffect:Build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3)
	self._screenWidth = screenWidth
	self._screenHeight = screenHeight
	local diagonal = math.sqrt(screenWidth * screenWidth + screenHeight * screenHeight)

	if self._mode == "box" then
		self._maxSize = math.max(screenWidth, screenHeight)
		local frame = Instance.new("Frame")
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Visible = false
		frame.Parent = gui
		self._element = frame
	elseif self._mode == "diamond" then
		self._maxSize = diagonal
		local frame = Instance.new("Frame")
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Rotation = 45
		frame.Visible = false
		frame.Parent = gui
		self._element = frame
	else
		self._maxSize = diagonal
		local image = Instance.new("ImageLabel")
		image.Image = images.Circle
		image.ImageColor3 = color
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Stretch
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Visible = false
		image.Parent = gui
		self._element = image
	end
end

function ShapeEffect:Prepare(origin: string)
	if origin == "Center" then
		self._originX = self._screenWidth / 2
		self._originY = self._screenHeight / 2
	elseif origin == "TopLeft" then
		self._originX = 0
		self._originY = 0
	else
		self._originX = self._screenWidth
		self._originY = self._screenHeight
	end
	self._element.Position = UDim2.fromOffset(self._originX, self._originY)
end

function ShapeEffect:Update(progress: number, direction: string)
	local t = if direction == "In" then progress else 1 - progress

	if self._mode == "box" then
		self._element.Size = UDim2.fromOffset(
			math.floor(self._screenWidth * t),
			math.floor(self._screenHeight * t)
		)
	else
		local size = math.floor(self._maxSize * t)
		self._element.Size = UDim2.fromOffset(size, size)
	end
	self._element.Visible = t > 0.01
end

function ShapeEffect:Show()
	if self._mode == "box" then
		self._element.Size = UDim2.fromOffset(self._screenWidth, self._screenHeight)
	else
		self._element.Size = UDim2.fromOffset(self._maxSize, self._maxSize)
	end
	self._element.Visible = true
end

function ShapeEffect:Hide()
	self._element.Visible = false
end

function ShapeEffect:Destroy()
	self._element:Destroy()
end

-- LinearWipeEffect

local LinearWipeEffect = {}
LinearWipeEffect.__index = LinearWipeEffect

function LinearWipeEffect.new()
	return setmetatable({
		_frame = nil :: Frame?,
		_screenWidth = 0,
		_wipeFromLeft = true,
	}, LinearWipeEffect)
end

function LinearWipeEffect:Build(gui: ScreenGui, screenWidth: number, _sh: number, color: Color3)
	self._screenWidth = screenWidth
	local frame = Instance.new("Frame")
	frame.Name = "LinearWipe"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0, 0)
	frame.Visible = false
	frame.Parent = gui
	self._frame = frame
end

function LinearWipeEffect:Prepare(origin: string)
	self._wipeFromLeft = origin ~= "BottomRight"
end

function LinearWipeEffect:Update(progress: number, direction: string)
	local t = if direction == "In" then progress else 1 - progress
	local offset = if self._wipeFromLeft
		then math.floor(-self._screenWidth * (1 - t))
		else math.floor(self._screenWidth * (1 - t))
	self._frame.Position = UDim2.fromOffset(offset, 0)
	self._frame.Visible = t > 0.01
end

function LinearWipeEffect:Show()
	self._frame.Position = UDim2.fromOffset(0, 0)
	self._frame.Visible = true
end

function LinearWipeEffect:Hide()
	self._frame.Visible = false
end

function LinearWipeEffect:Destroy()
	self._frame:Destroy()
end

-- SplitEffect

local SplitEffect = {}
SplitEffect.__index = SplitEffect

function SplitEffect.new()
	return setmetatable({
		_left = nil :: Frame?,
		_right = nil :: Frame?,
		_screenWidth = 0,
		_screenHeight = 0,
	}, SplitEffect)
end

function SplitEffect:Build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3)
	self._screenWidth = screenWidth
	self._screenHeight = screenHeight

	local left = Instance.new("Frame")
	left.BackgroundColor3 = color
	left.BorderSizePixel = 0
	left.AnchorPoint = Vector2.new(1, 0)
	left.Size = UDim2.fromOffset(0, screenHeight)
	left.Visible = false
	left.Parent = gui
	self._left = left

	local right = Instance.new("Frame")
	right.BackgroundColor3 = color
	right.BorderSizePixel = 0
	right.AnchorPoint = Vector2.new(0, 0)
	right.Size = UDim2.fromOffset(0, screenHeight)
	right.Visible = false
	right.Parent = gui
	self._right = right
end

function SplitEffect:Prepare(_origin: string)
	local mid = math.floor(self._screenWidth / 2)
	self._left.Position = UDim2.fromOffset(mid, 0)
	self._right.Position = UDim2.fromOffset(mid, 0)
end

function SplitEffect:Update(progress: number, direction: string)
	local t = if direction == "In" then progress else 1 - progress
	local halfWidth = math.ceil(self._screenWidth / 2) + 2
	local w = math.floor(halfWidth * t)

	self._left.Size = UDim2.fromOffset(w, self._screenHeight)
	self._right.Size = UDim2.fromOffset(w, self._screenHeight)

	local visible = t > 0.01
	self._left.Visible = visible
	self._right.Visible = visible
end

function SplitEffect:Show()
	local halfWidth = math.ceil(self._screenWidth / 2) + 2
	self._left.Size = UDim2.fromOffset(halfWidth, self._screenHeight)
	self._right.Size = UDim2.fromOffset(halfWidth, self._screenHeight)
	self._left.Visible = true
	self._right.Visible = true
end

function SplitEffect:Hide()
	self._left.Visible = false
	self._right.Visible = false
end

function SplitEffect:Destroy()
	self._left:Destroy()
	self._right:Destroy()
end

-- CrossWipeEffect

local CrossWipeEffect = {}
CrossWipeEffect.__index = CrossWipeEffect

function CrossWipeEffect.new()
	return setmetatable({
		_horizontal = nil :: Frame?,
		_vertical = nil :: Frame?,
		_screenWidth = 0,
		_screenHeight = 0,
	}, CrossWipeEffect)
end

function CrossWipeEffect:Build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3)
	self._screenWidth = screenWidth
	self._screenHeight = screenHeight

	local h = Instance.new("Frame")
	h.BackgroundColor3 = color
	h.BorderSizePixel = 0
	h.AnchorPoint = Vector2.new(0.5, 0.5)
	h.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2)
	h.Visible = false
	h.Parent = gui
	self._horizontal = h

	local v = Instance.new("Frame")
	v.BackgroundColor3 = color
	v.BorderSizePixel = 0
	v.AnchorPoint = Vector2.new(0.5, 0.5)
	v.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2)
	v.Visible = false
	v.Parent = gui
	self._vertical = v
end

function CrossWipeEffect:Prepare(_origin: string) end

function CrossWipeEffect:Update(progress: number, direction: string)
	local t = if direction == "In" then progress else 1 - progress
	local w = math.floor(self._screenWidth * t)
	local h = math.floor(self._screenHeight * t)

	self._horizontal.Size = UDim2.fromOffset(self._screenWidth + 4, h)
	self._vertical.Size = UDim2.fromOffset(w, self._screenHeight + 4)

	local visible = t > 0.01
	self._horizontal.Visible = visible
	self._vertical.Visible = visible
end

function CrossWipeEffect:Show()
	self._horizontal.Size = UDim2.fromOffset(self._screenWidth + 4, self._screenHeight)
	self._vertical.Size = UDim2.fromOffset(self._screenWidth, self._screenHeight + 4)
	self._horizontal.Visible = true
	self._vertical.Visible = true
end

function CrossWipeEffect:Hide()
	self._horizontal.Visible = false
	self._vertical.Visible = false
end

function CrossWipeEffect:Destroy()
	self._horizontal:Destroy()
	self._vertical:Destroy()
end

return {
	FadeEffect = FadeEffect,
	ShapeEffect = ShapeEffect,
	LinearWipeEffect = LinearWipeEffect,
	SplitEffect = SplitEffect,
	CrossWipeEffect = CrossWipeEffect,
}
