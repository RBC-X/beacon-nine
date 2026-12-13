--[[
	Config.luau

	Every tunable number for BEACON NINE Chapter 1 lives in this one file.
	If you want the game slower, darker, or the Keeper less patient,
	change a number here. No other file holds design numbers.
]]

local Config = {}

Config.Chapter = 1
Config.ChapterTitle = "The Landing"

-- ---------------------------------------------------------------- movement
-- Slow and heavy on purpose. Sprint is a short push, not a run.
Config.Movement = {
	WalkSpeed = 7,
	SprintSpeed = 12,
	CrouchSpeed = 3.2,
	JumpHeight = 3, -- just enough to step over a lip of wood

	StaminaMax = 100,
	SprintCostPerSecond = 18, -- stamina used while sprinting
	StaminaRegenPerSecond = 12, -- stamina gained while not sprinting
	StaminaRegenDelay = 1.0, -- seconds after sprinting before it comes back
	MinStaminaToSprint = 12,

	-- The camera drops this much when you crouch.
	CrouchCameraOffset = Vector3.new(0, -1.6, 0),

	-- How far the interaction prompts reach.
	ReachDistance = 9,
}

-- --------------------------------------------------------------- flashlight
Config.Flashlight = {
	-- 15 minutes of light. The first play test ran the torch dry in the middle
	-- of the chapter, so the cell is bigger, and it charges while it is off.
	BatterySeconds = 900,
	-- One unit of charge comes back every this many seconds with the torch
	-- off. There is no charge while it is on, so the battery is still a cost.
	RechargeSeconds = 6,
	-- Below this share of the charge the torch blinks once, as a warning.
	LowWarning = 0.15,
	-- A room is about 30 studs across, so the beam must reach the far wall
	-- and still be bright there. Raised in the first dark fix: the old
	-- 60 / 45 / 2.4 lit nothing at all.
	Range = 90,
	Angle = 70,
	Brightness = 5,
	Color = Color3.fromRGB(255, 236, 200),
	-- A dead flashlight still gives a weak glow, so the player is never blind.
	DeadBrightness = 0.35,
}

-- -------------------------------------------------------------------- noise
-- Noise is one number per player. It goes up when they move and when they
-- use loud machines. The Keeper listens to it.
Config.Noise = {
	Idle = 0,
	Crouch = 2,
	Walk = 6,
	Sprint = 16,
	Max = 40,
	DecayPerSecond = 7, -- noise bleeds away when you stand still
	HearThreshold = 10, -- the Keeper hears a player above this level
}

-- ------------------------------------------------------------------- keeper
Config.Keeper = {
	Height = 9, -- studs, taller than a door

	SightRange = 55, -- how far it sees a lit player
	HearRange = 42, -- how far it hears a loud player
	NearSense = 7, -- it feels you this close even with the light off

	WalkSpeed = 5.5, -- drift speed when it is not sure
	HuntSpeed = 8.5, -- faster than a walking player, slower than a sprint

	CatchDistance = 4.5,
	LoseInterestSeconds = 11, -- quiet and unlit for this long and it forgets you
	SafeSeconds = 6, -- hidden this long and it gives up
	ListenSeconds = 5, -- it stops and copies a voice
	MaxEncounterSeconds = 95, -- hard safety stop for the encounter
}

-- ------------------------------------------------------------ boathouse pump
Config.Pump = {
	Strokes = 6, -- how many times you must work the handle
	StrokeHold = 1.0, -- seconds of holding E per stroke
	DrainPerStroke = 0.45, -- water level drop per stroke
	StartWaterLevel = 1.15, -- visual water height inside the boathouse
	MinWaterLevel = 0.15,
}

-- ----------------------------------------------------------------- footbridge
-- Two players: one works the winch, one crosses.
-- One player: the bridge always drops before you reach it. Use the ledge.
Config.Winch = {
	PumpHold = 0.4, -- a single turn of the drum
	LiftPerPump = 0.3, -- bridge height gained per turn
	DecayPerSecond = 0.45, -- the drum slips when nobody holds it
	CrossableLift = 0.85, -- above this the planks carry weight
	LatchHold = 1.2, -- seconds to drop the pin on the far bank
}

Config.Beam = {
	Hold = 2.5, -- seconds to drag the fallen beam on the ledge
}

-- ------------------------------------------------------------------ generator
Config.Generator = {
	ValveHold = 1.2, -- hold E to open the fuel valve
	CrankHold = 4, -- hold E to crank the generator over
	StartDelay = 1.5, -- seconds between cranking and the engine catching
}

-- ---------------------------------------------------------------------- radio
Config.Radio = {
	StartFrequency = 87.0,
	TargetFrequency = 91.5,
	Step = 0.5,
	TuneHold = 0.6,
}

-- ------------------------------------------------------------------ encounter
Config.Encounter = {
	Delay = 5, -- seconds after the generator starts before the lights die
}

-- ------------------------------------------------------------------- safety
-- The fall net. A player who drops below the kill height goes back to the
-- last ground they stood on, behind a short fade. Nothing is lost.
Config.Safety = {
	KillHeight = -8, -- below this, put the player back on safe ground
	HardKillHeight = -500, -- below this, the saved ground is stale: use the checkpoint
	SafeGroundInterval = 1, -- seconds between ground samples
	FadeSeconds = 0.7, -- length of the black fade out and back in
}

-- ---------------------------------------------------------------- checkpoints
-- The chapter uses fixed checkpoints. A co-op group shares them.
Config.Checkpoints = {
	Dock = "Dock",
	StationHall = "StationHall",
}

return Config
