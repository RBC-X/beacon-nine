--[[
	Bootstrap.server.luau

	The only Script in the server folder. It starts everything in the right
	order and then gets out of the way.

	Order matters:
	  Net first        (clients wait for the remotes to exist)
	  State second     (systems read and write it)
	  Lighting third   (so the first frame is already night)
	  World fourth     (all geometry and all prompt parts)
	  Systems last     (they need World.Refs to exist)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundConfig = require(ReplicatedStorage.Shared.SoundConfig)
local Net = require(ReplicatedStorage.Shared.Net)

local LightingSetup = require(script.Parent.LightingSetup)
local GameState = require(script.Parent.GameState)
local World = require(script.Parent.World.Index)
local PlayerService = require(script.Parent.Services.PlayerService)
local MachinesService = require(script.Parent.Services.MachinesService)
local GeneratorService = require(script.Parent.Services.GeneratorService)
local RadioService = require(script.Parent.Services.RadioService)
local InteractionService = require(script.Parent.Services.InteractionService)
local KeeperService = require(script.Parent.Services.KeeperService)
local SafetyService = require(script.Parent.Services.SafetyService)
local StudioTools = require(script.Parent.Services.StudioTools)

-- 1. Remote events.
Net.initServer()

-- 2. Shared state.
GameState.init()

-- 3. Night, fog, cold palette.
LightingSetup.apply()

-- 4. The island.
World.build()
GameState.setCheckpoint(World.Refs.Spawn.CFrame + Vector3.new(0, 4, 0), Config.Checkpoints.Dock)

-- 5. Systems.
PlayerService.init()
MachinesService.init()
GeneratorService.refreshPrompts()
RadioService.refresh()
InteractionService.init()
KeeperService.init()
-- The fall net runs last: it needs every walk surface in the world.
SafetyService.init()

-- 6. A test hook for Studio. It does nothing at all in a live game: the
-- module returns at once when RunService:IsStudio() is false.
StudioTools.init()

-- A short, useful server log for testing.
local emptySlots = 0
for _, slot in ipairs(SoundConfig.Slots) do
	if slot.SoundId == "" then
		emptySlots += 1
	end
end

print("[BEACON NINE] Chapter 1 started.")
print(("[BEACON NINE] Sound slots: %d. Empty and waiting for audio: %d."):format(#SoundConfig.Slots, emptySlots))
print("[BEACON NINE] Stage:", GameState.get("Stage"))
