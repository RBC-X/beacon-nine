--[[
	SoundConfig.luau

	Every sound the game can play is listed here.

	The eleven sounds in `assets/audio/` are built by `tools/make_audio.py` and
	named in SoundConfig.Files below. All eleven are uploaded, and the slots
	that play them hold the id. Roblox plays a sound only from an uploaded id,
	so a slot with an empty SoundId has no recording yet and plays silence.

	To add another sound:
	 1. Upload the .ogg from `assets/audio/` to Roblox (Creator Dashboard ->
	    Development Items -> Audio, or Studio's Asset Manager).
	 2. Copy its asset id, e.g. "rbxassetid://1234567890".
	 3. Paste it into the SoundId of the slot below. Nothing else changes.

	Categories:
	  "Ambient"  - always-on beds, played on the client, no position
	  "Footstep" - played on the client under the player, per surface
	  "World"    - placed in the world, heard with distance falloff
	  "Voice"    - radio-filtered lines, played with subtitles
	  "Creature" - the Keeper
]]

local SoundConfig = {}

SoundConfig.Slots = {
	-- ------------------------------------------------------------- ambient
	{
		Key = "AmbientWind",
		Category = "Ambient",
		-- wind_open_rock
		SoundId = "rbxassetid://124548183054429",
		Volume = 0.55,
		Looped = true,
		Purpose = "Constant wind bed. Plays for the whole chapter, under everything.",
	},
	{
		Key = "AmbientSea",
		Category = "Ambient",
		-- ocean_against_rock
		SoundId = "rbxassetid://87546017346360",
		Volume = 0.35,
		Looped = true,
		Purpose = "Low sea wash on the rocks. Loudest at the dock and the boathouse.",
	},
	{
		Key = "Foghorn",
		Category = "Ambient",
		-- distant_foghorn
		SoundId = "rbxassetid://91378162613289",
		Volume = 0.8,
		Looped = false,
		Purpose = "The island foghorn, every 40 to 70 seconds. The cue that the Keeper has moved.",
	},
	{
		Key = "StationHum",
		Category = "Ambient",
		SoundId = "",
		Volume = 0.25,
		Looped = true,
		Purpose = "Mains hum inside the station once the generator runs.",
	},

	-- ------------------------------------------------------------ footsteps
	{
		Key = "FootstepWetWood1",
		Category = "Footstep",
		Surface = "WetWood",
		-- footsteps_timber_wet
		SoundId = "rbxassetid://132384291341634",
		Volume = 0.5,
		Purpose = "Boot on wet Dock and boathouse planks (variant 1).",
	},
	{
		Key = "FootstepWetWood2",
		Category = "Footstep",
		Surface = "WetWood",
		SoundId = "rbxassetid://132384291341634",
		Volume = 0.5,
		Purpose = "Boot on wet planks (variant 2).",
	},
	{
		Key = "FootstepWetWood3",
		Category = "Footstep",
		Surface = "WetWood",
		SoundId = "rbxassetid://132384291341634",
		Volume = 0.5,
		Purpose = "Boot on wet planks (variant 3, a hollow board).",
	},
	{
		Key = "FootstepGravel1",
		Category = "Footstep",
		Surface = "Gravel",
		-- footsteps_rock_wet
		SoundId = "rbxassetid://116656764253776",
		Volume = 0.5,
		Purpose = "Boot on the gravel path and the ledge rock (variant 1).",
	},
	{
		Key = "FootstepGravel2",
		Category = "Footstep",
		Surface = "Gravel",
		SoundId = "rbxassetid://116656764253776",
		Volume = 0.5,
		Purpose = "Boot on gravel (variant 2).",
	},
	{
		Key = "FootstepMetal1",
		Category = "Footstep",
		Surface = "Metal",
		SoundId = "",
		Volume = 0.55,
		Purpose = "Boot on the machine room and bridge metal grate (variant 1).",
	},
	{
		Key = "FootstepMetal2",
		Category = "Footstep",
		Surface = "Metal",
		SoundId = "",
		Volume = 0.55,
		Purpose = "Boot on metal grate (variant 2).",
	},
	{
		Key = "FootstepWater1",
		Category = "Footstep",
		Surface = "Water",
		SoundId = "",
		Volume = 0.6,
		Purpose = "Boot through standing water in the boathouse and the gully.",
	},

	-- --------------------------------------------------------------- world
	{
		Key = "PickupPaper",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "Picking up a document. Dry paper, small sound.",
	},
	{
		Key = "JournalOpen",
		Category = "World",
		SoundId = "",
		Volume = 0.4,
		Purpose = "Opening the journal.",
	},
	{
		Key = "PromptDenied",
		Category = "World",
		SoundId = "",
		Volume = 0.4,
		Purpose = "A machine refuses: missing part, no power, locked door.",
	},
	{
		Key = "PumpStroke",
		Category = "World",
		SoundId = "",
		Volume = 0.65,
		Purpose = "One stroke of the boathouse hand pump. Loud: the Keeper hears it.",
	},
	{
		Key = "WaterDrain",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "Water running out of the boathouse drain pipe.",
	},
	{
		Key = "WinchCrank",
		Category = "World",
		SoundId = "",
		Volume = 0.6,
		Purpose = "One turn of the footbridge winch drum.",
	},
	{
		Key = "WinchSlip",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "The winch drum slipping back when nobody holds it.",
	},
	{
		Key = "BridgeLatch",
		Category = "World",
		SoundId = "",
		Volume = 0.7,
		Purpose = "The footbridge pin dropping into its socket.",
	},
	{
		Key = "BeamDrag",
		Category = "World",
		SoundId = "",
		Volume = 0.8,
		Purpose = "Dragging the fallen beam off the ledge path. Very loud.",
	},
	{
		Key = "DoorMetal",
		Category = "World",
		-- door_creak_heavy
		SoundId = "rbxassetid://81876947757943",
		Volume = 0.7,
		Purpose = "Heavy station door, hinges dry from forty years of salt.",
	},
	{
		Key = "FuseInstall",
		Category = "World",
		SoundId = "",
		Volume = 0.6,
		Purpose = "Ceramic fuse seated in the breaker panel.",
	},
	{
		Key = "ValveTurn",
		Category = "World",
		SoundId = "",
		Volume = 0.55,
		Purpose = "Fuel valve opening, then fuel running into the line.",
	},
	{
		Key = "GeneratorCrank",
		Category = "World",
		SoundId = "",
		Volume = 0.75,
		Purpose = "Hand crank turning the generator over. Slow and heavy.",
	},
	{
		Key = "GeneratorCatch",
		Category = "World",
		SoundId = "",
		Volume = 0.9,
		Purpose = "The engine catching and settling into a run.",
	},
	{
		Key = "GeneratorHum",
		Category = "World",
		-- generator_hum_loop
		SoundId = "rbxassetid://95720030381087",
		Volume = 0.5,
		Looped = true,
		Purpose = "Looping diesel hum, parented to the generator once it runs.",
	},
	{
		Key = "RelayClick",
		Category = "World",
		SoundId = "",
		Volume = 0.4,
		Purpose = "Relay bank closing. Plays when station power comes up.",
	},
	{
		Key = "LightsFlicker",
		Category = "World",
		SoundId = "",
		Volume = 0.6,
		Purpose = "Filament buzz and the clunk of the hall lights dying.",
	},
	{
		Key = "HallLanternSwitch",
		Category = "World",
		-- lamp_switch_click
		SoundId = "rbxassetid://88301101373744",
		Volume = 0.5,
		Purpose = "The hall lantern's brass switch. Cutting the light is an escape tool.",
	},
	{
		Key = "LockerDoor",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "The hall locker door, opening or closing from the inside.",
	},
	{
		-- Not used by a script yet. The file is built, and the metal hatch of
		-- Chapter 2 is the first thing that will play it.
		Key = "MetalHatch",
		Category = "World",
		-- metal_hatch
		SoundId = "rbxassetid://130001832449074",
		Volume = 0.7,
		Purpose = "Heavy steel hatch: two clanks, a scrape and a boom.",
	},
	{
		Key = "RadioSwitch",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "Radio room set switched on. Valves warming.",
	},
	{
		Key = "RadioTune",
		Category = "World",
		SoundId = "",
		Volume = 0.4,
		Purpose = "Tuning dial moving one step.",
	},
	{
		Key = "RadioStatic",
		Category = "World",
		-- radio_static_loop
		SoundId = "rbxassetid://97510130302987",
		Volume = 0.35,
		Looped = true,
		Purpose = "Carrier hiss under every radio burst.",
	},
	{
		Key = "TapePlayer",
		Category = "World",
		SoundId = "",
		Volume = 0.5,
		Purpose = "Boathouse tape machine: motor, then the spool turning.",
	},
	{
		Key = "Heartbeat",
		Category = "World",
		SoundId = "",
		Volume = 0.4,
		Purpose = "Player's own heartbeat while the Keeper is hunting.",
	},

	-- --------------------------------------------------------------- voice
	{
		Key = "VoiceBurst1Mette",
		Category = "Voice",
		-- radio_voice_burst
		SoundId = "rbxassetid://124046682056702",
		Volume = 0.8,
		Purpose = "Radio burst 1, Mette Vollan's voice on the boathouse tape.",
	},
	{
		Key = "VoiceBurst1Copy",
		Category = "Voice",
		SoundId = "rbxassetid://124046682056702",
		Volume = 0.7,
		Purpose = "Radio burst 1, the same line repeated late, in Mette's voice, by the Keeper.",
	},
	{
		Key = "VoiceBurst2Ivar",
		Category = "Voice",
		SoundId = "rbxassetid://124046682056702",
		Volume = 0.8,
		Purpose = "Radio burst 2, Ivar Thrane giving the order to keep the light off.",
	},
	{
		Key = "VoiceBurst3Copy",
		Category = "Voice",
		SoundId = "rbxassetid://124046682056702",
		Volume = 0.75,
		Purpose = "Radio burst 3, the Keeper copying the crew on the tuned frequency.",
	},

	-- ------------------------------------------------------------ creature
	{
		Key = "KeeperBreath",
		Category = "Creature",
		SoundId = "",
		Volume = 0.7,
		Purpose = "The Keeper's breath, close and slow. Plays before it is visible.",
	},
	{
		Key = "KeeperStep",
		Category = "Creature",
		SoundId = "",
		Volume = 0.75,
		Purpose = "One step of the Keeper. Wet and much too heavy.",
	},
	{
		Key = "KeeperNotice",
		Category = "Creature",
		SoundId = "",
		Volume = 0.9,
		Purpose = "The moment it decides to come for you. One sharp intake.",
	},
	{
		Key = "KeeperCatch",
		Category = "Creature",
		SoundId = "",
		Volume = 1.0,
		Purpose = "Caught. The screen goes white. You wake at the checkpoint.",
	},
	{
		Key = "KeeperLeave",
		Category = "Creature",
		SoundId = "",
		Volume = 0.7,
		Purpose = "The Keeper walking back into the fog. Fades out with distance.",
	},
}

-- The built files in assets/audio/, by slot key. All of them are uploaded:
-- the SoundId above the file's slot plays it. One burst file stands in for
-- the four voice slots until separate takes exist.
SoundConfig.Files = {
	AmbientSea = "assets/audio/ocean_against_rock.ogg",
	AmbientWind = "assets/audio/wind_open_rock.ogg",
	Foghorn = "assets/audio/distant_foghorn.ogg",
	GeneratorHum = "assets/audio/generator_hum_loop.ogg",
	RadioStatic = "assets/audio/radio_static_loop.ogg",
	-- One stand-in burst for all four voice slots until real takes exist.
	VoiceBurst1Mette = "assets/audio/radio_voice_burst.ogg",
	VoiceBurst1Copy = "assets/audio/radio_voice_burst.ogg",
	VoiceBurst2Ivar = "assets/audio/radio_voice_burst.ogg",
	VoiceBurst3Copy = "assets/audio/radio_voice_burst.ogg",
	FootstepWetWood1 = "assets/audio/footsteps_timber_wet.ogg",
	FootstepWetWood2 = "assets/audio/footsteps_timber_wet.ogg",
	FootstepWetWood3 = "assets/audio/footsteps_timber_wet.ogg",
	FootstepGravel1 = "assets/audio/footsteps_rock_wet.ogg",
	FootstepGravel2 = "assets/audio/footsteps_rock_wet.ogg",
	DoorMetal = "assets/audio/door_creak_heavy.ogg",
	MetalHatch = "assets/audio/metal_hatch.ogg",
	HallLanternSwitch = "assets/audio/lamp_switch_click.ogg",
}

-- Quick lookup by key, built once.
SoundConfig.ByKey = {}
-- Footstep slots grouped by surface name, built once.
SoundConfig.FootstepsBySurface = {}

for _, slot in ipairs(SoundConfig.Slots) do
	SoundConfig.ByKey[slot.Key] = slot
	slot.File = SoundConfig.Files[slot.Key]
	slot.NeedsUpload = slot.File ~= nil and slot.SoundId == ""
	if slot.Category == "Footstep" then
		local surface = slot.Surface or "WetWood"
		SoundConfig.FootstepsBySurface[surface] = SoundConfig.FootstepsBySurface[surface] or {}
		table.insert(SoundConfig.FootstepsBySurface[surface], slot)
	end
end

return SoundConfig
