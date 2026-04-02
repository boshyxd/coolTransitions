-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _images = TS.import(script, script.Parent, "images")
local createHexagonContent = _images.createHexagonContent
local createCircleContent = _images.createCircleContent
local createTriangleContent = _images.createTriangleContent
local TRANSITION_COLOR = Color3.fromRGB(20, 20, 20)
local IMAGE_SIZE = 128
local function easeOutQuad(t)
	return 1 - (1 - t) * (1 - t)
end
local function easeInQuad(t)
	return t * t
end
local BG_FADE_START = 0.95
local BG_FADE_RANGE = 1 - BG_FADE_START
local GridEffect
do
	GridEffect = setmetatable({}, {
		__tostring = function()
			return "GridEffect"
		end,
	})
	GridEffect.__index = GridEffect
	function GridEffect.new(...)
		local self = setmetatable({}, GridEffect)
		return self:constructor(...) or self
	end
	function GridEffect:constructor(config)
		self.config = config
		self.cells = {}
		self.screenWidth = 0
		self.screenHeight = 0
	end
	function GridEffect:build(gui, screenWidth, screenHeight)
		self.screenWidth = screenWidth
		self.screenHeight = screenHeight
		self.background = Instance.new("Frame")
		self.background.Name = "GridBackground"
		self.background.Size = UDim2.fromScale(1, 1)
		self.background.BackgroundColor3 = TRANSITION_COLOR
		self.background.BackgroundTransparency = 1
		self.background.BorderSizePixel = 0
		self.background.ZIndex = 0
		self.background.Visible = false
		self.background.Parent = gui
		local specs = self.config:cells(screenWidth, screenHeight)
		for _, spec in specs do
			local element = if self.config.content ~= nil then self:createImageCell(spec) else self:createFrameCell(spec)
			element.ZIndex = 1
			element.Parent = gui
			local _cells = self.cells
			local _arg0 = {
				element = element,
				x = spec.x,
				y = spec.y,
				fullWidth = spec.width,
				fullHeight = spec.height,
				threshold = 0,
			}
			table.insert(_cells, _arg0)
		end
	end
	function GridEffect:prepare(origin)
		if self.config.randomThreshold then
			for _, cell in self.cells do
				cell.threshold = math.random()
			end
			return nil
		end
		local _binding = self:getOriginPoint(origin)
		local originX = _binding[1]
		local originY = _binding[2]
		local maxDist = 0
		for _, cell in self.cells do
			local dist = self:distanceTo(cell, originX, originY)
			if dist > maxDist then
				maxDist = dist
			end
		end
		if maxDist == 0 then
			return nil
		end
		for _, cell in self.cells do
			cell.threshold = self:distanceTo(cell, originX, originY) / maxDist
		end
	end
	function GridEffect:update(progress, direction)
		local isIn = direction == "In"
		local adjusted = if isIn then progress else 1 - progress
		local spread = self.config.spread
		local bgAlpha = math.clamp((adjusted - BG_FADE_START) / BG_FADE_RANGE, 0, 1)
		self.background.BackgroundTransparency = 1 - bgAlpha
		self.background.Visible = bgAlpha > 0
		for _, cell in self.cells do
			local linearT = math.clamp((adjusted - cell.threshold * spread) / (1 - spread), 0, 1)
			local easedT = if isIn then easeOutQuad(linearT) else 1 - easeInQuad(1 - linearT)
			if self.config.scaleUniform then
				local size = math.floor(cell.fullWidth * easedT)
				cell.element.Size = UDim2.fromOffset(size, size)
			else
				cell.element.Size = UDim2.fromOffset(cell.fullWidth, math.floor(cell.fullHeight * easedT))
			end
			cell.element.Visible = easedT > 0.01
		end
	end
	function GridEffect:show()
		self.background.BackgroundTransparency = 0
		self.background.Visible = true
		for _, cell in self.cells do
			cell.element.Size = UDim2.fromOffset(cell.fullWidth, cell.fullHeight)
			cell.element.Visible = true
		end
	end
	function GridEffect:hide()
		self.background.BackgroundTransparency = 1
		self.background.Visible = false
		for _, cell in self.cells do
			cell.element.Visible = false
		end
	end
	function GridEffect:destroy()
		self.background:Destroy()
		for _, cell in self.cells do
			cell.element:Destroy()
		end
		self.cells = {}
	end
	function GridEffect:createImageCell(spec)
		local image = Instance.new("ImageLabel")
		image.ImageContent = self.config.content
		image.ImageColor3 = TRANSITION_COLOR
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Stretch
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Position = UDim2.fromOffset(spec.x, spec.y)
		image.Size = UDim2.fromOffset(spec.width, spec.height)
		image.Visible = false
		if spec.rotation ~= nil then
			image.Rotation = spec.rotation
		end
		return image
	end
	function GridEffect:createFrameCell(spec)
		local frame = Instance.new("Frame")
		frame.BackgroundColor3 = TRANSITION_COLOR
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(spec.x, spec.y)
		frame.Size = UDim2.fromOffset(spec.width, spec.height)
		frame.Visible = false
		return frame
	end
	function GridEffect:getOriginPoint(origin)
		if origin == "Center" then
			return { self.screenWidth / 2, self.screenHeight / 2 }
		end
		if origin == "TopLeft" then
			return { 0, 0 }
		end
		return { self.screenWidth, self.screenHeight }
	end
	function GridEffect:distanceTo(cell, ox, oy)
		local dx = cell.x - ox
		local dy = cell.y - oy
		return math.sqrt(dx * dx + dy * dy)
	end
end
-- ---- Grid Configs ----
local function rectGrid(screenWidth, screenHeight, cellSize, overflow, offsetRows, checkerboard, displaySize)
	if offsetRows == nil then
		offsetRows = false
	end
	if checkerboard == nil then
		checkerboard = false
	end
	local specs = {}
	local _condition = displaySize
	if _condition == nil then
		_condition = cellSize
	end
	local size = _condition
	local totalW = screenWidth + overflow * 2
	local totalH = screenHeight + overflow * 2
	local cols = math.ceil(totalW / cellSize) + 1
	local rows = math.ceil(totalH / cellSize) + 1
	do
		local col = 0
		local _shouldIncrement = false
		while true do
			if _shouldIncrement then
				col += 1
			else
				_shouldIncrement = true
			end
			if not (col < cols) then
				break
			end
			do
				local row = 0
				local _shouldIncrement_1 = false
				while true do
					if _shouldIncrement_1 then
						row += 1
					else
						_shouldIncrement_1 = true
					end
					if not (row < rows) then
						break
					end
					if checkerboard and (col + row) % 2 ~= 0 then
						continue
					end
					local x = col * cellSize - overflow + (if offsetRows and row % 2 == 1 then cellSize / 2 else 0)
					local y = row * cellSize - overflow
					local _arg0 = {
						x = x,
						y = y,
						width = size,
						height = size,
					}
					table.insert(specs, _arg0)
				end
			end
		end
	end
	return specs
end
local HEX_RADIUS = 55
local HEX_DISPLAY = 2 * HEX_RADIUS
local HEXAGON_CONFIG = {
	content = createHexagonContent(IMAGE_SIZE),
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(self, sw, sh)
		local specs = {}
		local colSpacing = 1.5 * HEX_RADIUS
		local rowSpacing = math.sqrt(3) * HEX_RADIUS
		local oddOffset = rowSpacing / 2
		local ov = HEX_DISPLAY
		local cols = math.ceil((sw + ov * 2) / colSpacing) + 1
		local rows = math.ceil((sh + ov * 2) / rowSpacing) + 1
		do
			local c = 0
			local _shouldIncrement = false
			while true do
				if _shouldIncrement then
					c += 1
				else
					_shouldIncrement = true
				end
				if not (c < cols) then
					break
				end
				do
					local r = 0
					local _shouldIncrement_1 = false
					while true do
						if _shouldIncrement_1 then
							r += 1
						else
							_shouldIncrement_1 = true
						end
						if not (r < rows) then
							break
						end
						local _arg0 = {
							x = c * colSpacing - ov,
							y = r * rowSpacing + (if c % 2 == 1 then oddOffset else 0) - ov,
							width = HEX_DISPLAY,
							height = HEX_DISPLAY,
						}
						table.insert(specs, _arg0)
					end
				end
			end
		end
		return specs
	end,
}
local TRI_RADIUS = 50
local TRI_DISPLAY = math.ceil(2 * TRI_RADIUS * 1.45)
local TRIANGLE_CONFIG = {
	content = createTriangleContent(IMAGE_SIZE),
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(self, sw, sh)
		local specs = {}
		local colSpacing = TRI_RADIUS * math.sqrt(3) / 2
		local rowSpacing = TRI_RADIUS * 1.5
		local ov = TRI_DISPLAY
		local cols = math.ceil((sw + ov * 2) / colSpacing) + 1
		local rows = math.ceil((sh + ov * 2) / rowSpacing) + 1
		do
			local c = 0
			local _shouldIncrement = false
			while true do
				if _shouldIncrement then
					c += 1
				else
					_shouldIncrement = true
				end
				if not (c < cols) then
					break
				end
				do
					local r = 0
					local _shouldIncrement_1 = false
					while true do
						if _shouldIncrement_1 then
							r += 1
						else
							_shouldIncrement_1 = true
						end
						if not (r < rows) then
							break
						end
						local pointsDown = (c + r) % 2 == 1
						local _arg0 = {
							x = c * colSpacing - ov,
							y = r * rowSpacing - ov,
							width = TRI_DISPLAY,
							height = TRI_DISPLAY,
							rotation = if pointsDown then 180 else 0,
						}
						table.insert(specs, _arg0)
					end
				end
			end
		end
		return specs
	end,
}
local TILE_SIZE = 80
local TILES_CONFIG = {
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(self, sw, sh)
		return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE)
	end,
}
local DOT_SPACING = 70
local DOT_DISPLAY = math.ceil(DOT_SPACING * 1.5)
local POLKA_DOTS_CONFIG = {
	content = createCircleContent(IMAGE_SIZE),
	scaleUniform = true,
	spread = 0.55,
	randomThreshold = false,
	cells = function(self, sw, sh)
		return rectGrid(sw, sh, DOT_SPACING, DOT_SPACING, true, false, DOT_DISPLAY)
	end,
}
local STRIPE_HEIGHT = 60
local BLINDS_CONFIG = {
	scaleUniform = false,
	spread = 0.4,
	randomThreshold = false,
	cells = function(self, sw, sh)
		local specs = {}
		local fullWidth = sw + 200
		local rows = math.ceil((sh + STRIPE_HEIGHT * 2) / STRIPE_HEIGHT) + 1
		do
			local r = 0
			local _shouldIncrement = false
			while true do
				if _shouldIncrement then
					r += 1
				else
					_shouldIncrement = true
				end
				if not (r < rows) then
					break
				end
				local _arg0 = {
					x = sw / 2,
					y = r * STRIPE_HEIGHT - STRIPE_HEIGHT,
					width = fullWidth,
					height = STRIPE_HEIGHT,
				}
				table.insert(specs, _arg0)
			end
		end
		return specs
	end,
}
local CHECKER_DISPLAY = math.ceil(TILE_SIZE * 1.45)
local CHECKERBOARD_CONFIG = {
	scaleUniform = true,
	spread = 0.6,
	randomThreshold = false,
	cells = function(self, sw, sh)
		return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE, false, true, CHECKER_DISPLAY)
	end,
}
local RANDOM_TILES_CONFIG = {
	scaleUniform = true,
	spread = 0.85,
	randomThreshold = true,
	cells = function(self, sw, sh)
		return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE)
	end,
}
return {
	GridEffect = GridEffect,
	HEXAGON_CONFIG = HEXAGON_CONFIG,
	TRIANGLE_CONFIG = TRIANGLE_CONFIG,
	TILES_CONFIG = TILES_CONFIG,
	POLKA_DOTS_CONFIG = POLKA_DOTS_CONFIG,
	BLINDS_CONFIG = BLINDS_CONFIG,
	CHECKERBOARD_CONFIG = CHECKERBOARD_CONFIG,
	RANDOM_TILES_CONFIG = RANDOM_TILES_CONFIG,
}
