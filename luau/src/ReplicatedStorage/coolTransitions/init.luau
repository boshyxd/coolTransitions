--[=[
	coolTransitions by @boshy_z

	local coolTransitions = require(path.to.coolTransitions)
	local manager = coolTransitions.TransitionManager.new(playerGui)

	manager:Play("In", 1, "Center", "Hexagon")

	manager:PlayInOut(2, function()
		-- load your scene here
	end, "Center", "Hexagon", 0.5)

	manager:Destroy()
]=]

local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local gridModule = require(script.grid)
local overlays = require(script.overlays)
local images = require(script.images)

local GridEffect = gridModule.GridEffect
local configs = gridModule.configs

local RENDER_STEP_NAME = "coolTransitions_render"
local DEFAULT_COLOR = Color3.fromRGB(20, 20, 20)

-- Preload all shape assets once at module load
local preloadObjects = {}
for _, assetId in images do
	local obj = Instance.new("ImageLabel")
	obj.Image = assetId
	table.insert(preloadObjects, obj)
end
ContentProvider:PreloadAsync(preloadObjects)
for _, obj in preloadObjects do
	obj:Destroy()
end
local DEFAULT_SCREEN_WIDTH = 1920
local DEFAULT_SCREEN_HEIGHT = 1080

local TransitionType = table.freeze({
	Fade = "Fade",
	Iris = "Iris",
	Diamond = "Diamond",
	Box = "Box",
	LinearWipe = "LinearWipe",
	Split = "Split",
	CrossWipe = "CrossWipe",
	Hexagon = "Hexagon",
	Triangle = "Triangle",
	Tiles = "Tiles",
	PolkaDots = "PolkaDots",
	Blinds = "Blinds",
	Checkerboard = "Checkerboard",
	RandomTiles = "RandomTiles",
})

local TransitionDirection = table.freeze({
	In = "In",
	Out = "Out",
})

local TransitionWaveOrigin = table.freeze({
	Center = "Center",
	TopLeft = "TopLeft",
	BottomRight = "BottomRight",
})

local function easeInOutSine(t: number): number
	return -(math.cos(math.pi * t) - 1) / 2
end

local EFFECT_FACTORIES = {
	Fade       = function() return overlays.FadeEffect.new() end,
	Iris       = function() return overlays.ShapeEffect.new("iris") end,
	Diamond    = function() return overlays.ShapeEffect.new("diamond") end,
	Box        = function() return overlays.ShapeEffect.new("box") end,
	LinearWipe = function() return overlays.LinearWipeEffect.new() end,
	Split      = function() return overlays.SplitEffect.new() end,
	CrossWipe  = function() return overlays.CrossWipeEffect.new() end,
	Hexagon    = function() return GridEffect.new(configs.HEXAGON) end,
	Triangle   = function() return GridEffect.new(configs.TRIANGLE) end,
	Tiles      = function() return GridEffect.new(configs.TILES) end,
	PolkaDots  = function() return GridEffect.new(configs.POLKA_DOTS) end,
	Blinds     = function() return GridEffect.new(configs.BLINDS) end,
	Checkerboard = function() return GridEffect.new(configs.CHECKERBOARD) end,
	RandomTiles  = function() return GridEffect.new(configs.RANDOM_TILES) end,
}

local nextId = 0

local TransitionManager = {}
TransitionManager.__index = TransitionManager

--[=[
	create a new TransitionManager.

	@param playerGui : The player's PlayerGui instance.
	@param options : Optional configuration:
		- displayOrder (number): ScreenGui display order. Default 99.
		- color (Color3): Overlay color. Default dark gray (20, 20, 20).
]=]
function TransitionManager.new(playerGui: PlayerGui, options: { displayOrder: number?, color: Color3? }?)
	nextId += 1

	local self = setmetatable({
		_color = (options and options.color) or DEFAULT_COLOR,
		_gui = nil :: ScreenGui?,
		_effects = {} :: { [string]: any },
		_activeEffect = nil :: any,
		_playing = false,
		_destroyed = false,
		_elapsed = 0,
		_duration = 0,
		_direction = "In",
		_pendingThread = nil :: thread?,
		_renderStepName = RENDER_STEP_NAME .. "_" .. tostring(nextId),
	}, TransitionManager)

	local gui = Instance.new("ScreenGui")
	gui.Name = "TransitionOverlay"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = (options and options.displayOrder) or 99
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.Parent = playerGui
	self._gui = gui

	RunService:BindToRenderStep(self._renderStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		self:_onRender(dt)
	end)

	return self
end

--[=[
	Returns true if a transition is currently animating.
]=]
function TransitionManager:IsPlaying(): boolean
	return self._playing
end

--[=[
	Play a single transition direction. Yields until complete.

	@param direction : "In" (covers screen) or "Out" (reveals screen).
	@param duration : Duration in seconds.
	@param origin : Wave origin: "Center", "TopLeft", or "BottomRight". Default "Center".
	@param effectType : Effect name from TransitionType. Default "Hexagon".
]=]
function TransitionManager:Play(
	direction: string,
	duration: number,
	origin: string?,
	effectType: string?
)
	if self._destroyed then
		error("TransitionManager has been destroyed")
	end

	if self._playing then
		self._playing = false
		if self._activeEffect then
			self._activeEffect:Hide()
		end
		if self._pendingThread then
			local thread = self._pendingThread
			self._pendingThread = nil
			task.spawn(thread)
		end
	end

	local effect = self:_getOrCreateEffect(effectType or "Hexagon")
	self._activeEffect = effect
	self._gui.Enabled = true

	effect:Prepare(origin or "Center")
	self._elapsed = 0
	self._duration = duration
	self._direction = direction
	self._playing = true

	self._pendingThread = coroutine.running()
	coroutine.yield()
end

--[=[
	play a full in-then-out transition with a midpoint callback
	yields until the full sequence completes

	@param duration : Total transition time in seconds (split between in and out).
	@param onMidpoint : Runs at full coverage before the out-transition. May yield.
	@param origin : Wave origin. Default "Center".
	@param effectType : Effect name. Default "Hexagon".
	@param holdTime : Seconds to hold at full coverage after onMidpoint. Default 0.
]=]
function TransitionManager:PlayInOut(
	duration: number,
	onMidpoint: (() -> ())?,
	origin: string?,
	effectType: string?,
	holdTime: number?
)
	local o = origin or "Center"
	local e = effectType or "Hexagon"
	self:Play("In", duration / 2, o, e)
	if onMidpoint then
		onMidpoint()
	end
	if holdTime and holdTime > 0 then
		task.wait(holdTime)
	end
	self:Play("Out", duration / 2, o, e)
end

function TransitionManager:Destroy()
	if self._destroyed then return end
	self._destroyed = true

	RunService:UnbindFromRenderStep(self._renderStepName)
	for _, effect in self._effects do
		effect:Destroy()
	end
	self._effects = {}
	self._gui:Destroy()
end

function TransitionManager:_onRender(dt: number)
	if not self._playing or not self._activeEffect then return end

	self._elapsed += dt
	local rawProgress = math.clamp(self._elapsed / self._duration, 0, 1)
	local progress = easeInOutSine(rawProgress)

	self._activeEffect:Update(progress, self._direction)

	if rawProgress < 1 then return end

	self._playing = false

	if self._direction == "Out" then
		self._activeEffect:Hide()
		self._gui.Enabled = false
	end

	if self._pendingThread then
		local thread = self._pendingThread
		self._pendingThread = nil
		task.spawn(thread)
	end
end

function TransitionManager:_getScreenSize(): (number, number)
	local wasEnabled = self._gui.Enabled
	if not wasEnabled then
		self._gui.Enabled = true
		RunService.RenderStepped:Wait()
	end
	local sw = self._gui.AbsoluteSize.X
	local sh = self._gui.AbsoluteSize.Y
	if not wasEnabled then
		self._gui.Enabled = false
	end
	if sw <= 0 or sh <= 0 then
		return DEFAULT_SCREEN_WIDTH, DEFAULT_SCREEN_HEIGHT
	end
	return sw, sh
end

function TransitionManager:_getOrCreateEffect(effectType: string)
	local effect = self._effects[effectType]
	if effect then return effect end

	local factory = EFFECT_FACTORIES[effectType]
	if not factory then
		error(`Unknown transition type: {effectType}`)
	end

	effect = factory()
	local sw, sh = self:_getScreenSize()
	effect:Build(self._gui, sw, sh, self._color)
	self._effects[effectType] = effect
	return effect
end

return table.freeze({
	TransitionManager = TransitionManager,
	TransitionType = TransitionType,
	TransitionDirection = TransitionDirection,
	TransitionWaveOrigin = TransitionWaveOrigin,
})
