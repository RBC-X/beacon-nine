--[[
	MachinesService.luau

	The three machines outside the station.

	  Pump     - six loud strokes to drain the boathouse bilge, which uncovers
	             the toolbox and the spare fuse. This is a solo task: it is
	             slow and every stroke is noise.
	  Winch    - the footbridge drum. It slips when released, so the span is
	             only up while somebody keeps turning it. Two players: one
	             turns, one crosses. One player: the span drops under you.
	  Pin      - once somebody is across, they can drop the pin and latch the
	             span up for the rest of the group.
	  Beam     - the fallen beam on the west ledge. The solo route's only
	             obstacle, and it is very loud to move.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)

local Machines = {}

local pumpStrokes = 0
local bridgeLift = 0
local beamMoved = false

-- A span that lets go from a raised position falls in this many seconds. The
-- brief asks for 2.5, with a shake as it starts and a clunk when it lands.
local DROP_SECONDS = 2.5
local slipStart = nil
local slipElapsed = 0

------------------------------------------------------------------ boathouse

function Machines.pump(player, prompt)
	if GameState.get("WaterDrained") then
		SoundServer.notify(player, "The bilge is dry.")
		return
	end

	pumpStrokes += 1
	local position = prompt and prompt.Parent and prompt.Parent.Position or Vector3.new(-16, 5, 42)
	SoundServer.playAll("PumpStroke", position)

	local level = Config.Pump.StartWaterLevel - pumpStrokes * Config.Pump.DrainPerStroke
	World.setBoathouseWater(level)

	if pumpStrokes >= Config.Pump.Strokes then
		GameState.set("WaterDrained", true)
		World.setBoathouseWater(Config.Pump.MinWaterLevel)
		World.setPromptEnabled(World.Refs.ToolboxPrompt, true)
		SoundServer.playAll("WaterDrain", position)
		SoundServer.notifyAll("The bilge is dry. The toolbox is above the water.")
		GameState.reachStage(GameState.Stage.Boathouse)
	else
		SoundServer.notify(player, ("Bilge: %d of %d strokes"):format(pumpStrokes, Config.Pump.Strokes))
	end
end

function Machines.takeFuse(player)
	if GameState.get("FuseFound") then
		return
	end
	if not GameState.get("WaterDrained") then
		SoundServer.playTo(player, "PromptDenied")
		SoundServer.notify(player, "It is under the water. Pump the bilge first.")
		return
	end

	GameState.set("FuseFound", true)
	World.setPromptEnabled(World.Refs.ToolboxPrompt, false)
	World.setPromptEnabled(World.Refs.FusePrompt, true)
	SoundServer.playTo(player, "PickupPaper")
	SoundServer.notifyAll("A spare main fuse. It fits the machine room panel.")
	GameState.reachStage(GameState.Stage.Boathouse)
end

---------------------------------------------------------------- footbridge

function Machines.winch(player, prompt)
	if GameState.get("BridgeLatched") then
		return
	end

	bridgeLift = math.min(1, bridgeLift + Config.Winch.LiftPerPump)
	-- A hand on the drum restarts the fall the moment it is let go.
	slipStart = nil
	World.setBridgeLift(bridgeLift)

	local position = prompt and prompt.Parent and prompt.Parent.Position
	SoundServer.playAll("WinchCrank", position)

	if bridgeLift >= Config.Winch.CrossableLift then
		SoundServer.notify(player, "The span is up. It will not stay up alone.")
	end
end

function Machines.latchBridge(player)
	if GameState.get("BridgeLatched") then
		return
	end

	GameState.set("BridgeLatched", true)
	bridgeLift = 1
	World.setBridgeLift(1)
	World.setPromptEnabled(World.Refs.WinchPrompt, false)
	SoundServer.playAll("BridgeLatch")
	SoundServer.notifyAll("The pin is in. The bridge will hold.")
end

function Machines.liftBeam(player, prompt)
	if beamMoved then
		return
	end
	beamMoved = true
	GameState.set("BeamMoved", true)

	-- The beams are dragged to the side of the ledge, not off it. They rest on
	-- the rock along the wall, so they do not hang in the air over the gully.
	local refs = World.Refs
	if refs.FallenBeamA then
		refs.FallenBeamA.CFrame = CFrame.new(-33.2, 4.6, 21.5) * CFrame.Angles(0, math.rad(90), 0)
		refs.FallenBeamA.CanCollide = false
	end
	if refs.FallenBeamB then
		refs.FallenBeamB.CFrame = CFrame.new(-32.2, 5.7, 20) * CFrame.Angles(0, math.rad(90), 0)
		refs.FallenBeamB.CanCollide = false
	end
	local beamPrompt = prompt and prompt.Parent and prompt.Parent:FindFirstChildOfClass("ProximityPrompt")
	if beamPrompt then
		beamPrompt.Enabled = false
	end

	SoundServer.playAll("BeamDrag", Vector3.new(-33, 5, 17))
	SoundServer.notifyAll("The beam scrapes across the rock. Everything on the island heard that.")
end

--------------------------------------------------------------------- loop

--- The drum slips when nobody holds it. Call once, at start.
function Machines.init()
	RunService.Heartbeat:Connect(function(dt)
		if GameState.get("BridgeLatched") then
			return
		end
		if bridgeLift <= 0 then
			slipStart = nil
			return
		end

		if not slipStart then
			-- The drum has let go. A raised span is the one that takes its time.
			slipStart = bridgeLift
			slipElapsed = 0
			SoundServer.playAll("WinchSlip", World.Refs.BridgePivotRest.Position + Vector3.new(10, 0, 17))
			if bridgeLift >= Config.Winch.CrossableLift then
				World.shakeBridge()
			end
		end

		slipElapsed += dt
		if slipStart >= Config.Winch.CrossableLift then
			-- 2.5 seconds from up to rest, ease out as the rope runs out.
			local t = math.clamp(slipElapsed / DROP_SECONDS, 0, 1)
			bridgeLift = slipStart * (1 - t * t)
		else
			-- One turn let go. The drum runs back at its own rate.
			bridgeLift = math.max(0, bridgeLift - Config.Winch.DecayPerSecond * dt)
		end
		World.setBridgeLift(bridgeLift)

		if bridgeLift <= 0 and World.Refs.Bridge then
			-- The span lands. One clunk, and it is over.
			SoundServer.playAll("BridgeLatch", World.Refs.BridgePivotRest.Position + Vector3.new(10, 0, 17))
			slipStart = nil
		end
	end)
end

return Machines
