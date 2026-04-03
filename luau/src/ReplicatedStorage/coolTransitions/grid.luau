local images = require(script.Parent.images)

local BG_FADE_START = 0.95
local BG_FADE_RANGE = 1 - BG_FADE_START

local function easeOutQuad(t: number): number
	return 1 - (1 - t) * (1 - t)
end

local function easeInQuad(t: number): number
	return t * t
end

local GridEffect = {}
GridEffect.__index = GridEffect

function GridEffect.new(config)
	return setmetatable({
		_config = config,
		_cells = {},
		_background = nil :: Frame?,
		_screenWidth = 0,
		_screenHeight = 0,
	}, GridEffect)
end

function GridEffect:Build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3)
	self._screenWidth = screenWidth
	self._screenHeight = screenHeight

	local bg = Instance.new("Frame")
	bg.Name = "GridBackground"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = color
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.ZIndex = 0
	bg.Visible = false
	bg.Parent = gui
	self._background = bg

	local specs = self._config.cells(screenWidth, screenHeight)
	local hasContent = self._config.content ~= nil
	local cellCount = #specs
	local cells = table.create(cellCount)

	for i, spec in specs do
		local element: GuiObject
		if hasContent then
			local image = Instance.new("ImageLabel")
			image.Image = self._config.content
			image.ImageColor3 = color
			image.BackgroundTransparency = 1
			image.ScaleType = Enum.ScaleType.Stretch
			image.AnchorPoint = Vector2.new(0.5, 0.5)
			image.Position = UDim2.fromOffset(spec.x, spec.y)
			image.Size = UDim2.fromOffset(spec.width, spec.height)
			image.Visible = false
			if spec.rotation then
				image.Rotation = spec.rotation
			end
			element = image
		else
			local frame = Instance.new("Frame")
			frame.BackgroundColor3 = color
			frame.BorderSizePixel = 0
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.Position = UDim2.fromOffset(spec.x, spec.y)
			frame.Size = UDim2.fromOffset(spec.width, spec.height)
			frame.Visible = false
			element = frame
		end

		element.ZIndex = 1
		element.Parent = gui
		cells[i] = {
			element = element,
			x = spec.x,
			y = spec.y,
			fullWidth = spec.width,
			fullHeight = spec.height,
			threshold = 0,
			lastSize = -1,
		}
	end

	self._cells = cells
end

function GridEffect:Prepare(origin: string)
	if self._config.randomThreshold then
		for _, cell in self._cells do
			cell.threshold = math.random()
		end
		return
	end

	local ox, oy = self:_getOriginPoint(origin)
	local maxDist = 0
	for _, cell in self._cells do
		local dx = cell.x - ox
		local dy = cell.y - oy
		local dist = math.sqrt(dx * dx + dy * dy)
		if dist > maxDist then
			maxDist = dist
		end
	end
	if maxDist == 0 then return end
	local invMax = 1 / maxDist
	for _, cell in self._cells do
		local dx = cell.x - ox
		local dy = cell.y - oy
		cell.threshold = math.sqrt(dx * dx + dy * dy) * invMax
	end
end

function GridEffect:Update(progress: number, direction: string)
	local isIn = direction == "In"
	local adjusted = if isIn then progress else 1 - progress
	local spread = self._config.spread
	local invRange = 1 / (1 - spread)
	local scaleUniform = self._config.scaleUniform

	local bgAlpha = math.clamp((adjusted - BG_FADE_START) / BG_FADE_RANGE, 0, 1)
	self._background.BackgroundTransparency = 1 - bgAlpha
	self._background.Visible = bgAlpha > 0

	for _, cell in self._cells do
		local linearT = math.clamp(
			(adjusted - cell.threshold * spread) * invRange, 0, 1
		)
		local easedT = if isIn
			then easeOutQuad(linearT)
			else 1 - easeInQuad(1 - linearT)

		-- Only update Size when the visual pixel value changes
		local pixelSize = math.floor(if scaleUniform then cell.fullWidth * easedT else cell.fullHeight * easedT)
		if pixelSize ~= cell.lastSize then
			cell.lastSize = pixelSize
			if scaleUniform then
				cell.element.Size = UDim2.fromOffset(pixelSize, pixelSize)
			else
				cell.element.Size = UDim2.fromOffset(cell.fullWidth, pixelSize)
			end
		end
		cell.element.Visible = easedT > 0.01
	end
end

function GridEffect:Show()
	self._background.BackgroundTransparency = 0
	self._background.Visible = true
	for _, cell in self._cells do
		cell.element.Size = UDim2.fromOffset(cell.fullWidth, cell.fullHeight)
		cell.element.Visible = true
		cell.lastSize = cell.fullHeight
	end
end

function GridEffect:Hide()
	self._background.BackgroundTransparency = 1
	self._background.Visible = false
	for _, cell in self._cells do
		cell.element.Visible = false
		cell.lastSize = -1
	end
end

function GridEffect:Destroy()
	if self._background then
		self._background:Destroy()
		self._background = nil
	end
	for _, cell in self._cells do
		cell.element:Destroy()
	end
	self._cells = {}
end

function GridEffect:_getOriginPoint(origin: string): (number, number)
	if origin == "Center" then
		return self._screenWidth / 2, self._screenHeight / 2
	elseif origin == "TopLeft" then
		return 0, 0
	end
	return self._screenWidth, self._screenHeight
end

-- Grid helpers

local function rectGrid(
	screenWidth: number, screenHeight: number, cellSize: number, overflow: number,
	offsetRows: boolean?, checkerboard: boolean?, displaySize: number?
)
	local size = displaySize or cellSize
	local totalW = screenWidth + overflow * 2
	local totalH = screenHeight + overflow * 2
	local cols = math.ceil(totalW / cellSize) + 1
	local rows = math.ceil(totalH / cellSize) + 1

	local count = cols * rows
	if checkerboard then
		count = math.ceil(count / 2)
	end
	local specs = table.create(count)
	local idx = 0

	for col = 0, cols - 1 do
		for row = 0, rows - 1 do
			if checkerboard and (col + row) % 2 ~= 0 then continue end
			local x = col * cellSize - overflow + (if offsetRows and row % 2 == 1 then cellSize / 2 else 0)
			local y = row * cellSize - overflow
			idx += 1
			specs[idx] = { x = x, y = y, width = size, height = size }
		end
	end
	return specs
end

-- Grid configs

local HEX_RADIUS = 55
local HEX_DISPLAY = 2 * HEX_RADIUS
local TRI_RADIUS = 50
local TRI_DISPLAY = math.ceil(2 * TRI_RADIUS * 1.45)
local TILE_SIZE = 80
local DOT_SPACING = 70
local DOT_DISPLAY = math.ceil(DOT_SPACING * 1.5)
local STRIPE_HEIGHT = 60
local CHECKER_DISPLAY = TILE_SIZE * 2

local configs = {}

configs.HEXAGON = {
	content = images.Hexagon,
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(sw, sh)
		local colSpacing = 1.5 * HEX_RADIUS
		local rowSpacing = math.sqrt(3) * HEX_RADIUS
		local oddOffset = rowSpacing / 2
		local ov = HEX_DISPLAY
		local cols = math.ceil((sw + ov * 2) / colSpacing) + 1
		local rows = math.ceil((sh + ov * 2) / rowSpacing) + 1
		local specs = table.create(cols * rows)
		local idx = 0
		for c = 0, cols - 1 do
			for r = 0, rows - 1 do
				idx += 1
				specs[idx] = {
					x = c * colSpacing - ov,
					y = r * rowSpacing + (if c % 2 == 1 then oddOffset else 0) - ov,
					width = HEX_DISPLAY,
					height = HEX_DISPLAY,
				}
			end
		end
		return specs
	end,
}

configs.TRIANGLE = {
	content = images.Triangle,
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(sw, sh)
		local colSpacing = TRI_RADIUS * math.sqrt(3) / 2
		local rowSpacing = TRI_RADIUS * 1.5
		local ov = TRI_DISPLAY
		local cols = math.ceil((sw + ov * 2) / colSpacing) + 1
		local rows = math.ceil((sh + ov * 2) / rowSpacing) + 1
		local specs = table.create(cols * rows)
		local idx = 0
		for c = 0, cols - 1 do
			for r = 0, rows - 1 do
				local pointsDown = (c + r) % 2 == 1
				idx += 1
				specs[idx] = {
					x = c * colSpacing - ov,
					y = r * rowSpacing - ov,
					width = TRI_DISPLAY,
					height = TRI_DISPLAY,
					rotation = if pointsDown then 180 else 0,
				}
			end
		end
		return specs
	end,
}

configs.TILES = {
	scaleUniform = true,
	spread = 0.65,
	randomThreshold = false,
	cells = function(sw, sh) return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE) end,
}

configs.POLKA_DOTS = {
	content = images.Circle,
	scaleUniform = true,
	spread = 0.55,
	randomThreshold = false,
	cells = function(sw, sh) return rectGrid(sw, sh, DOT_SPACING, DOT_SPACING, true, false, DOT_DISPLAY) end,
}

configs.BLINDS = {
	scaleUniform = false,
	spread = 0.4,
	randomThreshold = false,
	cells = function(sw, sh)
		local fullWidth = sw + 200
		local rows = math.ceil((sh + STRIPE_HEIGHT * 2) / STRIPE_HEIGHT) + 1
		local specs = table.create(rows)
		for r = 0, rows - 1 do
			specs[r + 1] = {
				x = sw / 2,
				y = r * STRIPE_HEIGHT - STRIPE_HEIGHT,
				width = fullWidth,
				height = STRIPE_HEIGHT,
			}
		end
		return specs
	end,
}

configs.CHECKERBOARD = {
	scaleUniform = true,
	spread = 0.6,
	randomThreshold = false,
	cells = function(sw, sh) return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE, false, true, CHECKER_DISPLAY) end,
}

configs.RANDOM_TILES = {
	scaleUniform = true,
	spread = 0.85,
	randomThreshold = true,
	cells = function(sw, sh) return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE) end,
}

return {
	GridEffect = GridEffect,
	configs = configs,
}
