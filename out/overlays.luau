-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local createCircleContent = TS.import(script, script.Parent, "images").createCircleContent
local TRANSITION_COLOR = Color3.fromRGB(20, 20, 20)
local IMAGE_SIZE = 128
-- ---- Fade ----
local FadeEffect
do
	FadeEffect = setmetatable({}, {
		__tostring = function()
			return "FadeEffect"
		end,
	})
	FadeEffect.__index = FadeEffect
	function FadeEffect.new(...)
		local self = setmetatable({}, FadeEffect)
		return self:constructor(...) or self
	end
	function FadeEffect:constructor()
	end
	function FadeEffect:build(gui)
		self.frame = Instance.new("Frame")
		self.frame.Name = "Fade"
		self.frame.Size = UDim2.fromScale(1, 1)
		self.frame.BackgroundColor3 = TRANSITION_COLOR
		self.frame.BackgroundTransparency = 1
		self.frame.BorderSizePixel = 0
		self.frame.Visible = false
		self.frame.Parent = gui
	end
	function FadeEffect:prepare()
	end
	function FadeEffect:update(progress, direction)
		local alpha = if direction == "In" then progress else 1 - progress
		self.frame.BackgroundTransparency = 1 - alpha
		self.frame.Visible = alpha > 0.01
	end
	function FadeEffect:show()
		self.frame.BackgroundTransparency = 0
		self.frame.Visible = true
	end
	function FadeEffect:hide()
		self.frame.BackgroundTransparency = 1
		self.frame.Visible = false
	end
	function FadeEffect:destroy()
		self.frame:Destroy()
	end
end
-- ---- Shape (Iris, Diamond, Box) ----
local ShapeEffect
do
	ShapeEffect = setmetatable({}, {
		__tostring = function()
			return "ShapeEffect"
		end,
	})
	ShapeEffect.__index = ShapeEffect
	function ShapeEffect.new(...)
		local self = setmetatable({}, ShapeEffect)
		return self:constructor(...) or self
	end
	function ShapeEffect:constructor(mode)
		self.mode = mode
		self.maxSize = 0
		self.originX = 0
		self.originY = 0
		self.screenWidth = 0
		self.screenHeight = 0
	end
	function ShapeEffect:build(gui, screenWidth, screenHeight)
		self.screenWidth = screenWidth
		self.screenHeight = screenHeight
		local diagonal = math.sqrt(screenWidth * screenWidth + screenHeight * screenHeight)
		if self.mode == "box" then
			self.maxSize = math.max(screenWidth, screenHeight)
			local frame = Instance.new("Frame")
			frame.BackgroundColor3 = TRANSITION_COLOR
			frame.BorderSizePixel = 0
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Visible = false
			frame.Parent = gui
			self.element = frame
		elseif self.mode == "diamond" then
			self.maxSize = diagonal
			local frame = Instance.new("Frame")
			frame.BackgroundColor3 = TRANSITION_COLOR
			frame.BorderSizePixel = 0
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Rotation = 45
			frame.Visible = false
			frame.Parent = gui
			self.element = frame
		else
			self.maxSize = diagonal
			local image = Instance.new("ImageLabel")
			image.ImageContent = createCircleContent(IMAGE_SIZE)
			image.ImageColor3 = TRANSITION_COLOR
			image.BackgroundTransparency = 1
			image.ScaleType = Enum.ScaleType.Stretch
			image.AnchorPoint = Vector2.new(0.5, 0.5)
			image.Visible = false
			image.Parent = gui
			self.element = image
		end
	end
	function ShapeEffect:prepare(origin)
		if origin == "Center" then
			self.originX = self.screenWidth / 2
			self.originY = self.screenHeight / 2
		elseif origin == "TopLeft" then
			self.originX = 0
			self.originY = 0
		else
			self.originX = self.screenWidth
			self.originY = self.screenHeight
		end
		self.element.Position = UDim2.fromOffset(self.originX, self.originY)
	end
	function ShapeEffect:update(progress, direction)
		local t = if direction == "In" then progress else 1 - progress
		local size = math.floor(self.maxSize * t)
		if self.mode == "box" then
			self.element.Size = UDim2.fromOffset(math.floor(self.screenWidth * t), math.floor(self.screenHeight * t))
		else
			self.element.Size = UDim2.fromOffset(size, size)
		end
		self.element.Visible = t > 0.01
	end
	function ShapeEffect:show()
		self.element.Size = if self.mode == "box" then UDim2.fromOffset(self.screenWidth, self.screenHeight) else UDim2.fromOffset(self.maxSize, self.maxSize)
		self.element.Visible = true
	end
	function ShapeEffect:hide()
		self.element.Visible = false
	end
	function ShapeEffect:destroy()
		self.element:Destroy()
	end
end
-- ---- Linear Wipe ----
local LinearWipeEffect
do
	LinearWipeEffect = setmetatable({}, {
		__tostring = function()
			return "LinearWipeEffect"
		end,
	})
	LinearWipeEffect.__index = LinearWipeEffect
	function LinearWipeEffect.new(...)
		local self = setmetatable({}, LinearWipeEffect)
		return self:constructor(...) or self
	end
	function LinearWipeEffect:constructor()
		self.screenWidth = 0
		self.wipeFromLeft = true
	end
	function LinearWipeEffect:build(gui, screenWidth)
		self.screenWidth = screenWidth
		self.frame = Instance.new("Frame")
		self.frame.Name = "LinearWipe"
		self.frame.Size = UDim2.fromScale(1, 1)
		self.frame.BackgroundColor3 = TRANSITION_COLOR
		self.frame.BorderSizePixel = 0
		self.frame.AnchorPoint = Vector2.new(0, 0)
		self.frame.Visible = false
		self.frame.Parent = gui
	end
	function LinearWipeEffect:prepare(origin)
		self.wipeFromLeft = origin ~= "BottomRight"
	end
	function LinearWipeEffect:update(progress, direction)
		local t = if direction == "In" then progress else 1 - progress
		local offset = if self.wipeFromLeft then math.floor(-self.screenWidth * (1 - t)) else math.floor(self.screenWidth * (1 - t))
		self.frame.Position = UDim2.fromOffset(offset, 0)
		self.frame.Visible = t > 0.01
	end
	function LinearWipeEffect:show()
		self.frame.Position = UDim2.fromOffset(0, 0)
		self.frame.Visible = true
	end
	function LinearWipeEffect:hide()
		self.frame.Visible = false
	end
	function LinearWipeEffect:destroy()
		self.frame:Destroy()
	end
end
-- ---- Split ----
local SplitEffect
do
	SplitEffect = setmetatable({}, {
		__tostring = function()
			return "SplitEffect"
		end,
	})
	SplitEffect.__index = SplitEffect
	function SplitEffect.new(...)
		local self = setmetatable({}, SplitEffect)
		return self:constructor(...) or self
	end
	function SplitEffect:constructor()
		self.screenWidth = 0
		self.screenHeight = 0
	end
	function SplitEffect:build(gui, screenWidth, screenHeight)
		self.screenWidth = screenWidth
		self.screenHeight = screenHeight
		self.left = Instance.new("Frame")
		self.left.BackgroundColor3 = TRANSITION_COLOR
		self.left.BorderSizePixel = 0
		self.left.AnchorPoint = Vector2.new(1, 0)
		self.left.Size = UDim2.fromOffset(0, screenHeight)
		self.left.Visible = false
		self.left.Parent = gui
		self.right = Instance.new("Frame")
		self.right.BackgroundColor3 = TRANSITION_COLOR
		self.right.BorderSizePixel = 0
		self.right.AnchorPoint = Vector2.new(0, 0)
		self.right.Size = UDim2.fromOffset(0, screenHeight)
		self.right.Visible = false
		self.right.Parent = gui
	end
	function SplitEffect:prepare()
		local mid = math.floor(self.screenWidth / 2)
		self.left.Position = UDim2.fromOffset(mid, 0)
		self.right.Position = UDim2.fromOffset(mid, 0)
	end
	function SplitEffect:update(progress, direction)
		local t = if direction == "In" then progress else 1 - progress
		local halfWidth = math.ceil(self.screenWidth / 2) + 2
		local w = math.floor(halfWidth * t)
		self.left.Size = UDim2.fromOffset(w, self.screenHeight)
		self.right.Size = UDim2.fromOffset(w, self.screenHeight)
		local visible = t > 0.01
		self.left.Visible = visible
		self.right.Visible = visible
	end
	function SplitEffect:show()
		local halfWidth = math.ceil(self.screenWidth / 2) + 2
		self.left.Size = UDim2.fromOffset(halfWidth, self.screenHeight)
		self.right.Size = UDim2.fromOffset(halfWidth, self.screenHeight)
		self.left.Visible = true
		self.right.Visible = true
	end
	function SplitEffect:hide()
		self.left.Visible = false
		self.right.Visible = false
	end
	function SplitEffect:destroy()
		self.left:Destroy()
		self.right:Destroy()
	end
end
-- ---- Cross Wipe ----
local CrossWipeEffect
do
	CrossWipeEffect = setmetatable({}, {
		__tostring = function()
			return "CrossWipeEffect"
		end,
	})
	CrossWipeEffect.__index = CrossWipeEffect
	function CrossWipeEffect.new(...)
		local self = setmetatable({}, CrossWipeEffect)
		return self:constructor(...) or self
	end
	function CrossWipeEffect:constructor()
		self.screenWidth = 0
		self.screenHeight = 0
	end
	function CrossWipeEffect:build(gui, screenWidth, screenHeight)
		self.screenWidth = screenWidth
		self.screenHeight = screenHeight
		self.horizontal = Instance.new("Frame")
		self.horizontal.BackgroundColor3 = TRANSITION_COLOR
		self.horizontal.BorderSizePixel = 0
		self.horizontal.AnchorPoint = Vector2.new(0.5, 0.5)
		self.horizontal.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2)
		self.horizontal.Visible = false
		self.horizontal.Parent = gui
		self.vertical = Instance.new("Frame")
		self.vertical.BackgroundColor3 = TRANSITION_COLOR
		self.vertical.BorderSizePixel = 0
		self.vertical.AnchorPoint = Vector2.new(0.5, 0.5)
		self.vertical.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2)
		self.vertical.Visible = false
		self.vertical.Parent = gui
	end
	function CrossWipeEffect:prepare()
	end
	function CrossWipeEffect:update(progress, direction)
		local t = if direction == "In" then progress else 1 - progress
		local w = math.floor(self.screenWidth * t)
		local h = math.floor(self.screenHeight * t)
		self.horizontal.Size = UDim2.fromOffset(self.screenWidth + 4, h)
		self.vertical.Size = UDim2.fromOffset(w, self.screenHeight + 4)
		local visible = t > 0.01
		self.horizontal.Visible = visible
		self.vertical.Visible = visible
	end
	function CrossWipeEffect:show()
		self.horizontal.Size = UDim2.fromOffset(self.screenWidth + 4, self.screenHeight)
		self.vertical.Size = UDim2.fromOffset(self.screenWidth, self.screenHeight + 4)
		self.horizontal.Visible = true
		self.vertical.Visible = true
	end
	function CrossWipeEffect:hide()
		self.horizontal.Visible = false
		self.vertical.Visible = false
	end
	function CrossWipeEffect:destroy()
		self.horizontal:Destroy()
		self.vertical:Destroy()
	end
end
return {
	FadeEffect = FadeEffect,
	ShapeEffect = ShapeEffect,
	LinearWipeEffect = LinearWipeEffect,
	SplitEffect = SplitEffect,
	CrossWipeEffect = CrossWipeEffect,
}
