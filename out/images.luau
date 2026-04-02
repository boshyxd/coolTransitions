-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local AssetService = TS.import(script, TS.getModule(script, "@rbxts", "services")).AssetService
local SQRT3_OVER_2 = math.sqrt(3) / 2
local function createImage(size, test)
	local halfSize = size / 2
	local radius = halfSize + 1
	local editableImage = AssetService:CreateEditableImage({
		Size = Vector2.new(size, size),
	})
	local buf = buffer.create(size * size * 4)
	do
		local y = 0
		local _shouldIncrement = false
		while true do
			if _shouldIncrement then
				y += 1
			else
				_shouldIncrement = true
			end
			if not (y < size) then
				break
			end
			do
				local x = 0
				local _shouldIncrement_1 = false
				while true do
					if _shouldIncrement_1 then
						x += 1
					else
						_shouldIncrement_1 = true
					end
					if not (x < size) then
						break
					end
					if test(x - halfSize, y - halfSize, radius) then
						local offset = (y * size + x) * 4
						buffer.writeu8(buf, offset, 255)
						buffer.writeu8(buf, offset + 1, 255)
						buffer.writeu8(buf, offset + 2, 255)
						buffer.writeu8(buf, offset + 3, 255)
					end
				end
			end
		end
	end
	editableImage:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), buf)
	return Content.fromObject(editableImage)
end
local function createHexagonContent(size)
	return createImage(size, function(px, py, r)
		local ax = math.abs(px)
		local ay = math.abs(py)
		return ay <= SQRT3_OVER_2 * r and SQRT3_OVER_2 * ax + 0.5 * ay <= SQRT3_OVER_2 * r
	end)
end
local function createCircleContent(size)
	return createImage(size, function(px, py, r)
		return px * px + py * py <= r * r
	end)
end
local function createTriangleContent(size)
	return createImage(size, function(px, py, r)
		return py <= r / 2 and math.sqrt(3) * (py + r) >= 3 * math.abs(px)
	end)
end
local function createDiamondContent(size)
	return createImage(size, function(px, py, r)
		return math.abs(px) + math.abs(py) <= r
	end)
end
return {
	createHexagonContent = createHexagonContent,
	createCircleContent = createCircleContent,
	createTriangleContent = createTriangleContent,
	createDiamondContent = createDiamondContent,
}
