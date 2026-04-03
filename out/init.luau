-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local RunService = TS.import(script, TS.getModule(script, "@rbxts", "services")).RunService
local _grid = TS.import(script, script, "grid")
local GridEffect = _grid.GridEffect
local HEXAGON_CONFIG = _grid.HEXAGON_CONFIG
local TRIANGLE_CONFIG = _grid.TRIANGLE_CONFIG
local TILES_CONFIG = _grid.TILES_CONFIG
local POLKA_DOTS_CONFIG = _grid.POLKA_DOTS_CONFIG
local BLINDS_CONFIG = _grid.BLINDS_CONFIG
local CHECKERBOARD_CONFIG = _grid.CHECKERBOARD_CONFIG
local RANDOM_TILES_CONFIG = _grid.RANDOM_TILES_CONFIG
local _overlays = TS.import(script, script, "overlays")
local FadeEffect = _overlays.FadeEffect
local ShapeEffect = _overlays.ShapeEffect
local LinearWipeEffect = _overlays.LinearWipeEffect
local SplitEffect = _overlays.SplitEffect
local CrossWipeEffect = _overlays.CrossWipeEffect
local DEFAULT_COLOR = Color3.fromRGB(20, 20, 20)
local DEFAULT_SCREEN_WIDTH = 1920
local DEFAULT_SCREEN_HEIGHT = 1080
local function easeInOutSine(t)
	return -(math.cos(math.pi * t) - 1) / 2
end
local function createEffect(effectType)
	repeat
		if effectType == "Fade" then
			return FadeEffect.new()
		end
		if effectType == "Iris" then
			return ShapeEffect.new("iris")
		end
		if effectType == "Diamond" then
			return ShapeEffect.new("diamond")
		end
		if effectType == "Box" then
			return ShapeEffect.new("box")
		end
		if effectType == "LinearWipe" then
			return LinearWipeEffect.new()
		end
		if effectType == "Split" then
			return SplitEffect.new()
		end
		if effectType == "CrossWipe" then
			return CrossWipeEffect.new()
		end
		if effectType == "Hexagon" then
			return GridEffect.new(HEXAGON_CONFIG)
		end
		if effectType == "Triangle" then
			return GridEffect.new(TRIANGLE_CONFIG)
		end
		if effectType == "Tiles" then
			return GridEffect.new(TILES_CONFIG)
		end
		if effectType == "PolkaDots" then
			return GridEffect.new(POLKA_DOTS_CONFIG)
		end
		if effectType == "Blinds" then
			return GridEffect.new(BLINDS_CONFIG)
		end
		if effectType == "Checkerboard" then
			return GridEffect.new(CHECKERBOARD_CONFIG)
		end
		if effectType == "RandomTiles" then
			return GridEffect.new(RANDOM_TILES_CONFIG)
		end
	until true
end
local TransitionManager
do
	TransitionManager = setmetatable({}, {
		__tostring = function()
			return "TransitionManager"
		end,
	})
	TransitionManager.__index = TransitionManager
	function TransitionManager.new(...)
		local self = setmetatable({}, TransitionManager)
		return self:constructor(...) or self
	end
	function TransitionManager:constructor(playerGui, options)
		self.effects = {}
		self.playing = false
		self.destroyed = false
		self.elapsed = 0
		self.duration = 0
		self.direction = "In"
		local _result = options
		if _result ~= nil then
			_result = _result.color
		end
		local _condition = _result
		if _condition == nil then
			_condition = DEFAULT_COLOR
		end
		self.color = _condition
		self.gui = Instance.new("ScreenGui")
		self.gui.Name = "TransitionOverlay"
		self.gui.IgnoreGuiInset = true
		local _result_1 = options
		if _result_1 ~= nil then
			_result_1 = _result_1.displayOrder
		end
		local _condition_1 = _result_1
		if _condition_1 == nil then
			_condition_1 = 99
		end
		self.gui.DisplayOrder = _condition_1
		self.gui.Enabled = false
		self.gui.ResetOnSpawn = false
		self.gui.Parent = playerGui
		self.connection = RunService.RenderStepped:Connect(function(dt)
			return self:onRender(dt)
		end)
	end
	function TransitionManager:isPlaying()
		return self.playing
	end
	function TransitionManager:play(direction, duration, origin, effectType)
		if origin == nil then
			origin = "Center"
		end
		if effectType == nil then
			effectType = "Hexagon"
		end
		if self.destroyed then
			error("TransitionManager has been destroyed")
		end
		if self.playing then
			self.playing = false
			local _result = self.activeEffect
			if _result ~= nil then
				_result:hide()
			end
			local resolve = self.pendingResolve
			self.pendingResolve = nil
			local _result_1 = resolve
			if _result_1 ~= nil then
				_result_1()
			end
		end
		local effect = self:getOrCreateEffect(effectType)
		self.activeEffect = effect
		self.gui.Enabled = true
		effect:prepare(origin)
		self.elapsed = 0
		self.duration = duration
		self.direction = direction
		self.playing = true
		return TS.Promise.new(function(resolve)
			self.pendingResolve = resolve
		end)
	end
	TransitionManager.playInOut = TS.async(function(self, duration, onMidpoint, origin, effectType, holdTime)
		if origin == nil then
			origin = "Center"
		end
		if effectType == nil then
			effectType = "Hexagon"
		end
		if holdTime == nil then
			holdTime = 0
		end
		TS.await(self:play("In", duration / 2, origin, effectType))
		TS.await(TS.Promise.resolve(onMidpoint()))
		if holdTime > 0 then
			TS.await(TS.Promise.new(function(resolve)
				task.delay(holdTime, function()
					return resolve()
				end)
			end))
		end
		TS.await(self:play("Out", duration / 2, origin, effectType))
	end)
	function TransitionManager:destroy()
		if self.destroyed then
			return nil
		end
		self.destroyed = true
		local _result = self.connection
		if _result ~= nil then
			_result:Disconnect()
		end
		self.connection = nil
		for _, effect in self.effects do
			effect:destroy()
		end
		table.clear(self.effects)
		self.gui:Destroy()
	end
	function TransitionManager:onRender(dt)
		if not self.playing or not self.activeEffect then
			return nil
		end
		self.elapsed += dt
		local rawProgress = math.clamp(self.elapsed / self.duration, 0, 1)
		local progress = easeInOutSine(rawProgress)
		self.activeEffect:update(progress, self.direction)
		if rawProgress < 1 then
			return nil
		end
		self.playing = false
		if self.direction == "Out" then
			self.activeEffect:hide()
			self.gui.Enabled = false
		end
		local resolve = self.pendingResolve
		self.pendingResolve = nil
		local _result = resolve
		if _result ~= nil then
			_result()
		end
	end
	function TransitionManager:getScreenSize()
		local wasEnabled = self.gui.Enabled
		if not wasEnabled then
			self.gui.Enabled = true
			RunService.RenderStepped:Wait()
		end
		local sw = self.gui.AbsoluteSize.X
		local sh = self.gui.AbsoluteSize.Y
		if not wasEnabled then
			self.gui.Enabled = false
		end
		if sw <= 0 or sh <= 0 then
			return { DEFAULT_SCREEN_WIDTH, DEFAULT_SCREEN_HEIGHT }
		end
		return { sw, sh }
	end
	function TransitionManager:getOrCreateEffect(effectType)
		local _effects = self.effects
		local _effectType = effectType
		local effect = _effects[_effectType]
		if effect then
			return effect
		end
		effect = createEffect(effectType)
		local _binding = self:getScreenSize()
		local sw = _binding[1]
		local sh = _binding[2]
		effect:build(self.gui, sw, sh, self.color)
		local _effects_1 = self.effects
		local _effectType_1 = effectType
		local _effect = effect
		_effects_1[_effectType_1] = _effect
		return effect
	end
end
return {
	TransitionManager = TransitionManager,
}
