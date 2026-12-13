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
	moon.Brightness = 1.9
	moon.Color = Color3.fromRGB(150, 176, 216)
	moon.Shadows = true
	moon.Parent = anchor
end

function LightingSetup.apply()
	clearOldEffects()

	-- ------------------------------------------------------------- time of day
	Lighting.ClockTime = 22.5 -- overcast night, moon behind cloud
	Lighting.GeographicLatitude = 65 -- North Atlantic
	-- Third play test: outside still read 46.5 of 255 with the torch off and
	-- 54.6 with it on, against a target of 35. About 10 more units come out of
	-- the outdoor light here, and the indoor lamps are not touched: every lamp
	-- in the world keeps the brightness it had. The night stays night, the
	-- grade lift stays, and the fog stays where it was.
	Lighting.Brightness = 1.85
	Lighting.ExposureCompensation = 0.1
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.55
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.4
	-- Cold blue-grey, not black. This is the floor of the scene's brightness,
	-- and it is the only light that reaches an interior without a lamp.
	Lighting.Ambient = Color3.fromRGB(62, 70, 84)
	Lighting.OutdoorAmbient = Color3.fromRGB(82, 92, 108)

	-- ------------------------------------------------------------------- fog
	-- The fog is the map edge, but the dock must still see the station.
	-- The dock to the station is about 120 studs.
	Lighting.FogColor = Color3.fromRGB(62, 74, 88)
	Lighting.FogStart = 40
	Lighting.FogEnd = 330

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Name = "SeaFog"
	atmosphere.Density = 0.24
	atmosphere.Offset = 0.05
	atmosphere.Color = Color3.fromRGB(150, 166, 180)
	atmosphere.Decay = Color3.fromRGB(58, 70, 84)
	atmosphere.Glare = 0.1
	atmosphere.Haze = 0.72
	atmosphere.Parent = Lighting

	-- Cold grade. Pulls the warm lights back so they feel like islands.
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "ColdGrade"
	-- A small lift of the shadows. It is the cheapest way to make an unlit
	-- interior readable without making the outside look like day.
	grade.Brightness = 0.03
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
