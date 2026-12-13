--[[
	Boathouse.luau

	Half full of water. Three things live here:
	  1. The hand pump. Six loud strokes, then the bilge drains.
	  2. The spare generator fuse, in the toolbox, under the water until you pump.
	  3. The tape machine with radio burst 1, and document 2 on the pump housing.

	Solo note: the pump is a solo task. It is loud on purpose, and noise is
	what the Keeper listens to later.
]]

local Make = require(script.Parent.Make)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local Boathouse = {}

function Boathouse.build(root, refs)
	local house = Instance.new("Folder")
	house.Name = "Boathouse"
	house.Parent = root

	-- ---------------------------------------------------------------- floor
	-- The rock has a hole under this footprint, so the floor slab needs a
	-- foundation from the sea up to the bottom of the boards.
	Make.box(house, "BoathouseBase", Vector3.new(28, 2.5, 22), Vector3.new(-16, 1.75, 42), Make.ROCK, Enum.Material.Slate)

	local floor = Make.box(house, "BoathouseFloor", Vector3.new(28, 1, 22), Vector3.new(-16, 3.5, 42), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(floor, "WetWood")

	-- ----------------------------------------------------------------- walls
	local wallColor = Make.PAINT
	local wallMat = Enum.Material.WoodPlanks

	Make.box(house, "WallWest", Vector3.new(1, 12, 22), Vector3.new(-30, 10, 42), wallColor, wallMat)
	Make.box(house, "WallNorth", Vector3.new(29, 12, 1), Vector3.new(-16, 10, 31.5), wallColor, wallMat)
	Make.box(house, "WallSouth", Vector3.new(29, 12, 1), Vector3.new(-16, 10, 52.5), wallColor, wallMat)

	-- East wall, split around an 8 stud doorway that faces the dock.
	Make.box(house, "WallEastA", Vector3.new(1, 12, 8), Vector3.new(-2, 10, 35.5), wallColor, wallMat)
	Make.box(house, "WallEastB", Vector3.new(1, 12, 4), Vector3.new(-2, 10, 50.5), wallColor, wallMat)
	Make.box(house, "DoorHeader", Vector3.new(1, 4, 9), Vector3.new(-2, 14, 44), wallColor, wallMat)

	-- Roof. Low, so the rafters are close above you.
	Make.box(house, "Roof", Vector3.new(30, 1, 24), Vector3.new(-16, 16.5, 42), Color3.fromRGB(52, 55, 54), Enum.Material.WoodPlanks)
	for i = 0, 4 do
		Make.box(house, "Rafter", Vector3.new(28, 0.5, 0.5), Vector3.new(-16, 15.9, 33 + i * 4.5), Make.WET_OAK, Enum.Material.WoodPlanks)
	end

	-- Small side window opening with a shutter hanging off one hinge.
	Make.box(house, "WindowGap", Vector3.new(6, 4, 0.4), Vector3.new(-22, 11, 31.3), Color3.fromRGB(8, 12, 14), Enum.Material.Glass)
	local shutter = Make.box(house, "Shutter", Vector3.new(6, 4, 0.3), Vector3.new(-22, 12.6, 32.8), Make.WET_OAK, Enum.Material.WoodPlanks)
	shutter.CFrame = CFrame.new(-22, 12.6, 32.8) * CFrame.Angles(math.rad(18), 0, 0)

	-- ----------------------------------------------------------------- water
	-- The water is a separate part so the pump can lower it.
	local water = Make.box(house, "Bilge", Vector3.new(26, Config.Pump.StartWaterLevel, 20), Vector3.new(-16, 4 + Config.Pump.StartWaterLevel / 2, 42), Color3.fromRGB(30, 52, 55), Enum.Material.Water)
	water.CanCollide = false
	water.Transparency = 0.35
	Make.surface(water, "Water")

	-- Drain pipe on the west wall. Water sound comes from here.
	Make.box(house, "DrainPipe", Vector3.new(1, 1, 1), Vector3.new(-29, 5, 50), Make.IRON, Enum.Material.Metal)

	-- ------------------------------------------------------------- hand pump
	local pumpBase = Make.box(house, "PumpHousing", Vector3.new(3, 4, 3), Vector3.new(-26, 6, 46), Make.IRON, Enum.Material.CorrodedMetal)
	pumpBase:SetAttribute("Surface", "Metal")

	local pumpHandle = Make.box(house, "PumpHandle", Vector3.new(0.4, 5, 0.4), Vector3.new(-26, 8.5, 44.4), Make.RUST, Enum.Material.Metal)
	pumpHandle.CFrame = CFrame.new(-26, 8.5, 44.4) * CFrame.Angles(math.rad(-25), 0, 0)

	-- Wall lamp beside the pump. The pump task is long, and the player has to
	-- see the handle and the water level without the torch.
	local pumpLamp = Make.box(house, "PumpLamp", Vector3.new(0.6, 1, 1), Vector3.new(-29.2, 8, 46), Make.BRASS, Enum.Material.Metal)
	Make.light(pumpLamp, "PumpLampLight", pumpLamp.Position, Color3.fromRGB(255, 196, 132), 20, 1.2)

	local pumpPrompt = Make.prompt(pumpBase, {
		tag = "Pump",
		action = "Work handle",
		object = "Hand Pump",
		hold = Config.Pump.StrokeHold,
		data = { Pump = true },
	})
	pumpPrompt.Enabled = true

	-- Document 2: the engineer's handover, screwed to the pump housing. The
	-- housing is the built WaterPump model, whose east face is at x = -23.1,
	-- so the note hangs 0.05 stud proud of that face.
	local handover = Make.box(house, "HandoverNote", Vector3.new(2, 2.6, 0.1), Vector3.new(-23.05, 6.6, 46), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	handover.CFrame = CFrame.new(-23.05, 6.6, 46) * CFrame.Angles(0, math.rad(90), 0)
	Make.prompt(handover, {
		tag = "ReadDoc",
		action = "Read",
		object = "Handover",
		data = { DocId = "doc_boathouse_handover" },
	})

	-- ---------------------------------------------------------- work bench
	local bench = Make.box(house, "Bench", Vector3.new(7, 0.4, 2.4), Vector3.new(-8, 6.4, 35), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(bench, "WetWood")
	-- Four legs. A bench with no legs is a bench in the air.
	for _, x in ipairs({ -11.2, -4.8 }) do
		for _, z in ipairs({ 34.2, 35.8 }) do
			Make.box(house, "BenchLeg", Vector3.new(0.4, 2.2, 0.4), Vector3.new(x, 5.1, z), Make.WET_OAK, Enum.Material.WoodPlanks)
		end
	end

	-- Battery lamp on the bench: the boathouse is readable before power exists.
	local lamp = Make.box(house, "BenchLamp", Vector3.new(0.8, 1.2, 0.8), Vector3.new(-6.4, 7.2, 35), Make.BRASS, Enum.Material.Metal)
	Make.light(lamp, "BenchLampLight", lamp.Position, Color3.fromRGB(255, 198, 138), 28, 1.5)

	-- Tape machine on the bench. Works on its own batteries.
	local tape = Make.box(house, "TapeMachine", Vector3.new(2.4, 1.2, 1.6), Vector3.new(-9.5, 7.2, 35), Color3.fromRGB(58, 58, 54), Enum.Material.Metal)
	Make.box(house, "TapeReel", Vector3.new(0.5, 0.5, 0.2), tape.Position + Vector3.new(-0.6, 0.2, 0.85), Make.IRON, Enum.Material.Metal)
	Make.prompt(tape, {
		tag = "PlayTape",
		action = "Play tape",
		object = "Tape Machine",
		data = { BurstId = "burst_tape_boathouse" },
	})

	-- ---------------------------------------------------------------- toolbox
	-- Sits just under the waterline. The pump prompt on the toolbox is off
	-- until the water is drained, so the fuse cannot be taken early.
	local toolboxPos = Vector3.new(-24, 4.7, 37)
	local toolbox = Make.box(house, "Toolbox", Vector3.new(3, 1.4, 1.8), toolboxPos, Color3.fromRGB(94, 84, 58), Enum.Material.Metal)
	local toolboxPrompt = Make.prompt(toolbox, {
		tag = "TakeFuse",
		action = "Open toolbox",
		object = "Toolbox",
		data = { Fuse = true },
	})
	toolboxPrompt.Enabled = false

	-- Shelf and paint tins, so the toolbox has a reason to be there.
	Make.box(house, "Shelf", Vector3.new(7, 0.3, 2), Vector3.new(-24, 7, 35.5), Make.WET_OAK, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -27.3, -20.7 }) do
		Make.box(house, "ShelfPost", Vector3.new(0.3, 3, 0.3), Vector3.new(x, 5.5, 35.5), Make.WET_OAK, Enum.Material.WoodPlanks)
	end
	for i = 1, 3 do
		Make.box(house, "PaintTin", Vector3.new(1.2, 1.4, 1.2), Vector3.new(-26 + i * 2, 7.85, 35.5), Color3.fromRGB(78, 82, 70), Enum.Material.Metal)
	end

	-- Oars leaning on the wall. One is snapped in half. The top rests on the
	-- east wall and the foot stands on the floor.
	local oar = Make.box(house, "Oar", Vector3.new(0.4, 9, 0.3), Vector3.new(-3.4, 8.5, 46), Make.WET_OAK, Enum.Material.WoodPlanks)
	oar.CFrame = CFrame.new(-3.4, 8.5, 46) * CFrame.Angles(math.rad(8), 0, math.rad(-12))

	-- Rope coil and a buoy, for silhouette.
	Make.box(house, "Buoy", Vector3.new(1.6, 2.2, 1.6), Vector3.new(-27, 5.1, 40), Color3.fromRGB(126, 74, 52), Enum.Material.SmoothPlastic)

	-- Porch lamp on the outside of the east wall, beside the door. It is the
	-- light that tells the player the boathouse is open.
	local porchLamp = Make.box(house, "PorchLamp", Vector3.new(0.6, 1, 1), Vector3.new(-1.2, 10, 38), Make.BRASS, Enum.Material.Metal)
	Make.light(porchLamp, "PorchLampLight", porchLamp.Position, Color3.fromRGB(255, 184, 116), 26, 1.6)

	refs.BoathouseWater = water
	refs.PumpHousing = pumpBase
	refs.PumpHandle = pumpHandle
	refs.PumpPrompt = pumpPrompt
	refs.Toolbox = toolbox
	refs.ToolboxPrompt = toolboxPrompt
	refs.TapePrompt = tape:FindFirstChildOfClass("ProximityPrompt")
	refs.BoathouseDoorPosition = Vector3.new(-3, 4, 43)
	refs.BoathouseLamp = lamp
end

return Boathouse
