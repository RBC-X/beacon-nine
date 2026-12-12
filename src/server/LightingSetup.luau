--[[
	LightingSetup.luau

	Night, fog and a cold palette. This runs on the server at start, so every
	player sees the same weather.

	Lighting.Technology cannot be set from a script. The build sets it to
	"Future" from default.project.json, so no Studio step is needed.
]]

local Lighting = game:GetService("Lighting")

local LightingSetup = {}

local function clearOldEffects()
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") or child:IsA("ColorCorrectionEffect") or child:IsA("BloomEffect") then
			child:Destroy()
		end
	end
end

function LightingSetup.apply()
	clearOldEffects()

	-- ------------------------------------------------------------- time of day
	Lighting.ClockTime = 1.2 -- deep night, moon behind cloud
	Lighting.GeographicLatitude = 65 -- North Atlantic
	Lighting.Brightness = 0.65
	Lighting.ExposureCompensation = -0.25
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.6
	Lighting.EnvironmentDiffuseScale = 0.12
	Lighting.EnvironmentSpecularScale = 0.1
	Lighting.Ambient = Color3.fromRGB(24, 30, 36)
	Lighting.OutdoorAmbient = Color3.fromRGB(32, 40, 48)

	-- ------------------------------------------------------------------- fog
	-- The fog is the map edge. The player never sees where the island ends.
	Lighting.FogColor = Color3.fromRGB(38, 47, 54)
	Lighting.FogStart = 10
	Lighting.FogEnd = 135

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Name = "SeaFog"
	atmosphere.Density = 0.42
	atmosphere.Offset = 0.18
	atmosphere.Color = Color3.fromRGB(120, 136, 146)
	atmosphere.Decay = Color3.fromRGB(40, 50, 58)
	atmosphere.Glare = 0
	atmosphere.Haze = 1.8
	atmosphere.Parent = Lighting

	-- Cold grade. Pulls the warm lights back so they feel like islands.
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "ColdGrade"
	grade.Brightness = -0.03
	grade.Contrast = 0.12
	grade.Saturation = -0.28
	grade.TintColor = Color3.fromRGB(198, 216, 232)
	grade.Parent = Lighting

	-- A very small bloom: enough for the lantern and the Keeper's eyes.
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "SmallBloom"
	bloom.Intensity = 0.22
	bloom.Size = 18
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
end

return LightingSetup
