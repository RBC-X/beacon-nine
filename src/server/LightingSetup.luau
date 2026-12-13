--[[
	LightingSetup.luau

	Readable night, fog and a cold palette. This runs on the server at start,
	so every player sees the same weather.

	The chapter is horror, but the player must be able to read the ground.
	The night is a 22:30 overcast with a moon behind cloud: cold blue-grey
	ambient light, fog that starts far away, and a few warm lamps at the
	places where people work.

	Lighting.Technology cannot be set from a script. The build sets it to
	"Future" from default.project.json, so no Studio step is needed.
]]

local Lighting = game:GetService("Lighting")

local LightingSetup = {}

local MOON_NAME = "MoonAnchor"

local function clearOldEffects()
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") or child:IsA("ColorCorrectionEffect") or child:IsA("BloomEffect") then
			child:Destroy()
		end
	end
end

--- One wide spot high above the island. Cool, bright enough to draw shapes,
--- and CanQuery off so it never blocks a raycast.
local function buildMoon()
	local old = workspace:FindFirstChild(MOON_NAME)
	if old then
		old:Destroy()
	end

	local anchor = Instance.new("Part")
	anchor.Name = MOON_NAME
	anchor.Size = Vector3.new(2, 2, 2)
	anchor.Position = Vector3.new(40, 150, 30)
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Parent = workspace

	local moon = Instance.new("SpotLight")
	moon.Name = "Moonlight"
	moon.Face = Enum.NormalId.Bottom
	moon.Angle = 125
	moon.Range = 320
	moon.Brightness = 2.8
	moon.Color = Color3.fromRGB(150, 176, 216)
	moon.Shadows = true
	moon.Parent = anchor
end

function LightingSetup.apply()
	clearOldEffects()

	-- ------------------------------------------------------------- time of day
	Lighting.ClockTime = 22.5 -- overcast night, moon behind cloud
	Lighting.GeographicLatitude = 65 -- North Atlantic
	-- Second play test: the dark fix overshot. The dock measured 66.7 of 255
	-- at spawn and 75.1 with the torch on, the boathouse door 75.6, and the
	-- pump inside 93.6. The targets are about 35 outside and 50 to 60 inside,
	-- so every light level is pulled back by about a third. The night stays
	-- night and the lit rooms stay readable.
	Lighting.Brightness = 2.3
	Lighting.ExposureCompensation = 0.3
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.55
	Lighting.EnvironmentDiffuseScale = 0.72
	Lighting.EnvironmentSpecularScale = 0.45
	-- Cold blue-grey, not black. This is the floor of the scene's brightness,
	-- and it is the only light that reaches an interior without a lamp.
	Lighting.Ambient = Color3.fromRGB(80, 88, 104)
	Lighting.OutdoorAmbient = Color3.fromRGB(104, 116, 134)

	-- ------------------------------------------------------------------- fog
	-- The fog is the map edge, but the dock must still see the station.
	-- The dock to the station is about 120 studs.
	Lighting.FogColor = Color3.fromRGB(62, 74, 88)
	Lighting.FogStart = 40
	Lighting.FogEnd = 330

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Name = "SeaFog"
	atmosphere.Density = 0.2
	atmosphere.Offset = 0.05
	atmosphere.Color = Color3.fromRGB(150, 166, 180)
	atmosphere.Decay = Color3.fromRGB(58, 70, 84)
	atmosphere.Glare = 0.1
	atmosphere.Haze = 0.8
	atmosphere.Parent = Lighting

	-- Cold grade. Pulls the warm lights back so they feel like islands.
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "ColdGrade"
	-- A small lift of the shadows. It is the cheapest way to make an unlit
	-- interior readable without making the outside look like day.
	grade.Brightness = 0.07
	grade.Contrast = 0.06
	grade.Saturation = -0.12
	grade.TintColor = Color3.fromRGB(206, 220, 236)
	grade.Parent = Lighting

	-- A small bloom: enough for the lantern and the Keeper's eyes.
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "SmallBloom"
	bloom.Intensity = 0.3
	bloom.Size = 20
	bloom.Threshold = 1.4
	bloom.Parent = Lighting

	buildMoon()
end

return LightingSetup
