--[[
	World/Index.luau

	Builds the whole island once, at server start, and keeps the few parts
	that game systems need to move:
	  - the boathouse water level
	  - the footbridge span height
	  - the station lights
	  - the hall lantern

	Nothing in the world is imported. Every part comes from Make.luau.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Make = require(script.Parent.Make)
local Dock = require(script.Parent.Dock)
local Boathouse = require(script.Parent.Boathouse)
local PathBuilder = require(script.Parent.Path)
local Station = require(script.Parent.Station)
local Models = require(script.Parent.Models)
local Boundary = require(script.Parent.Boundary)
local KeeperModel = require(script.Parent.KeeperModel)

local World = {}

-- Shared references. Other server modules read these, for example
-- World.Refs.Generator or World.Refs.HallLanternLight.
World.Refs = {}

--- Build the island. Call once, before any system starts.
function World.build()
	-- Remove an old build if the server script re-runs.
	local old = workspace:FindFirstChild("Island")
	if old then
		old:Destroy()
	end

	local root = Instance.new("Folder")
	root.Name = "Island"
	root.Parent = workspace

	Dock.build(root, World.Refs)
	Boathouse.build(root, World.Refs)
	PathBuilder.build(root, World.Refs)
	Station.build(root, World.Refs)

	-- The built models go in last: they hide the part shells they replace.
	Models.build(root, World.Refs)

	-- The edges of the island go in after everything else, so no blocker can
	-- cover a walk surface, a prompt or a prop.
	Boundary.build(root, World.Refs)

	-- The Keeper waits in ServerStorage until the encounter starts.
	local keeperHolder = ServerStorage:FindFirstChild("KeeperHolder")
	if not keeperHolder then
		keeperHolder = Instance.new("Folder")
		keeperHolder.Name = "KeeperHolder"
		keeperHolder.Parent = ServerStorage
	end
	World.Refs.KeeperModel = KeeperModel.build(keeperHolder)

	World.setBridgeLift(0)
	World.setBoathouseWater(Config.Pump.StartWaterLevel)
	World.setHallPower(false)
	World.setLanternOn(true)

	return World
end

--- 0 = span down in the gully, 1 = span locked up at deck height.
function World.setBridgeLift(lift)
	lift = math.clamp(lift, 0, 1)
	World.Refs.Lift = lift

	local bridge = World.Refs.Bridge
	if not bridge then
		return
	end

	local target = World.Refs.BridgePivotRest.Position:Lerp(World.Refs.BridgePivotUp.Position, lift)
	-- The shake is an offset on top of the position, so a span that is dropping
	-- can shiver while it drops and no caller has to know about it.
	bridge:PivotTo(CFrame.new(target) * (World.Refs.ShakeOffset or CFrame.identity))

	-- Only the planks carry weight, and only when the span is high enough.
	local solid = lift >= Config.Winch.CrossableLift
	for _, part in ipairs(bridge:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.Name:sub(1, 5) == "Plank" then
				part.CanCollide = solid
			else
				part.CanCollide = false
			end
		end
	end
end

--- A short shake when the span lets go. Pure decoration: the planks carry no
--- weight below Config.Winch.CrossableLift, so nothing that shakes can crush
--- a player.
function World.shakeBridge()
	if World.Refs.Shaking then
		return
	end
	World.Refs.Shaking = true
	task.spawn(function()
		for i = 1, 5 do
			local d = (i % 2 == 0) and 0.14 or -0.14
			World.Refs.ShakeOffset = CFrame.new(d, 0, 0) * CFrame.Angles(0, 0, math.rad(d * 2))
			World.setBridgeLift(World.Refs.Lift or 0)
			task.wait(0.06)
		end
		World.Refs.ShakeOffset = nil
		World.setBridgeLift(World.Refs.Lift or 0)
		World.Refs.Shaking = false
	end)
end

--- Raise or lower the bilge water in the boathouse.
function World.setBoathouseWater(level)
	local water = World.Refs.BoathouseWater
	if not water then
		return
	end
	level = math.max(level, Config.Pump.MinWaterLevel)
	water.Size = Vector3.new(26, level, 20)
	water.Position = Vector3.new(-16, 4 + level / 2, 42)
end

--- Turn the station lights on or off. The lantern is not on this circuit.
function World.setHallPower(on)
	if World.Refs.HallLights then
		for _, entry in ipairs(World.Refs.HallLights) do
			entry.light.Enabled = on
		end
	end
	if World.Refs.MachineLight then
		World.Refs.MachineLight.light.Enabled = on
	end
	if World.Refs.RadioLight then
		World.Refs.RadioLight.light.Enabled = on
	end
end

--- The hall lantern has its own brass switch, and its own rules.
function World.setLanternOn(on)
	local light = World.Refs.HallLanternLight
	if not light then
		return
	end
	light.Enabled = on
	World.Refs.LanternOn = on
	local prompt = World.Refs.HallLanternPrompt
	if prompt then
		prompt.ActionText = on and "Turn off" or "Turn on"
	end
end

function World.isLanternOn()
	return World.Refs.LanternOn == true
end

--- Enable or disable a ProximityPrompt, safely.
function World.setPromptEnabled(prompt, enabled)
	if prompt then
		prompt.Enabled = enabled
	end
end

--- Change the radio set readout.
function World.setRadioReadout(text)
	local label = World.Refs.RadioReadout
	if label then
		label.Text = text
	end
end

return World
