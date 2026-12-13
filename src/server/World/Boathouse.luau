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
local Doors = require(script.Parent.Doors)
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
	-- Two ways in, because the third play test walked at this building from
	-- the deck twice and stopped on a wall both times.
	--
	-- The house used to have one door, in the east wall. From the deck the walk
	-- north runs alongside that wall, not into it, so a player holding W ends
	-- up beside the opening and never in it. There is now a 13.5 stud doorway
	-- in the south wall, straight on the walk line from the deck, and the east
	-- doorway is 14 studs wide (z 36.5 .. 50.5) instead of 11.
	--
	-- Both openings are 7.4 studs high over the floor at y = 4, so a player
	-- 5 studs tall walks through with 2.4 studs over their head. Neither has a
	-- sill, a lip or a jamb inside the opening.
	Make.box(house, "WallSouthWest", Vector3.new(13.5, 12, 1), Vector3.new(-23.75, 10, 52.5), wallColor, wallMat)
	Make.box(house, "WallSouthEast", Vector3.new(2, 12, 1), Vector3.new(-2.5, 10, 52.5), wallColor, wallMat)
	Make.box(house, "SouthDoorHeader", Vector3.new(13.5, 4.6, 1), Vector3.new(-10.25, 13.7, 52.5), wallColor, wallMat)
	Make.box(house, "WallEastA", Vector3.new(1, 12, 5), Vector3.new(-2, 10, 34), wallColor, wallMat)
	Make.box(house, "WallEastB", Vector3.new(1, 12, 2.5), Vector3.new(-2, 10, 51.75), wallColor, wallMat)
	Make.box(house, "EastDoorHeader", Vector3.new(1, 4.6, 14), Vector3.new(-2, 13.7, 43.5), wallColor, wallMat)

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
	Make.light(pumpLamp, "PumpLampLight", pumpLamp.Position, Color3.fromRGB(255, 196, 132), 28, 1.9)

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
	Make.light(lamp, "BenchLampLight", lamp.Position, Color3.fromRGB(255, 198, 138), 34, 2.4)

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
	Make.light(porchLamp, "PorchLampLight", porchLamp.Position, Color3.fromRGB(255, 184, 116), 32, 2.4)

	-- ====================================================== the detail pass
	-- Everything below is decoration. It is all non-collidable, so no route,
	-- doorway or prompt can be blocked by it. Boards are laid flush with the
	-- existing walk surfaces, so no height changes either.

	--- A decoration part that can never catch a player.
	local function deco(parent, name, size, position, color, material)
		local part = Make.box(parent, name, size, position, color or Make.tone(Make.TIMBER, 1), material or Enum.Material.WoodPlanks)
		part.CanCollide = false
		return part
	end

	--- A decoration part that spans two points. Never collidable.
	local function decoSpan(parent, name, a, b, width, height, color, material)
		local part = Make.span(parent, name, a, b, width, height, color, material)
		if part then
			part.CanCollide = false
		end
		return part
	end

	local boards = Instance.new("Folder")
	boards.Name = "FloorBoards"
	boards.Parent = house

	-- Real boards, top face flush with the slab at y = 4.0. The slab below is
	-- still the collision surface, and the gaps show its dark top.
	Make.planks(boards, "FloorBoard", Vector3.new(-16, 3.5, 42), Vector3.new(28, 1, 22), 25, "X", Make.TIMBER, { thickness = 0.2, gap = 0.13 })

	-- Two rotten boards, stained dark and lipped up at one end.
	for i, spot in ipairs({ { -21.4, 39.1 }, { -9.8, 47.6 } }) do
		deco(boards, "RottenBoard" .. i, Vector3.new(5.6, 0.06, 0.62), Vector3.new(spot[1], 3.97, spot[2]), Color3.fromRGB(46, 38, 31), Enum.Material.Wood)
		deco(boards, "RottenLip" .. i, Vector3.new(5.6, 0.16, 0.1), Vector3.new(spot[1], 4.06, spot[2] - 0.34), Color3.fromRGB(38, 32, 26), Enum.Material.Wood)
	end

	-- Threshold board at each doorway. The top face is y = 4.0, the same as
	-- the floor, so neither one is a step and neither one can catch a boot.
	deco(boards, "DoorThreshold", Vector3.new(0.95, 0.08, 14.2), Vector3.new(-2, 3.96, 43.5), Make.WET_OAK, Enum.Material.Wood)
	deco(boards, "ThresholdWear", Vector3.new(0.6, 0.04, 11.4), Vector3.new(-2, 3.99, 43.5), Color3.fromRGB(74, 62, 48), Enum.Material.Wood)
	deco(boards, "SouthDoorThreshold", Vector3.new(13.7, 0.08, 0.95), Vector3.new(-10.25, 3.96, 52.5), Make.WET_OAK, Enum.Material.Wood)
	deco(boards, "SouthDoorWear", Vector3.new(10.9, 0.04, 0.6), Vector3.new(-10.25, 3.99, 52.5), Color3.fromRGB(74, 62, 48), Enum.Material.Wood)

	-- ------------------------------------------------------------- cladding
	local clad = Instance.new("Folder")
	clad.Name = "Cladding"
	clad.Parent = house

	local courseCount, courseH, boardT = 19, 0.62, 0.14
	for i = 1, courseCount do
		local y = 4.3 + (i - 1) * courseH
		local proud = boardT / 2 + ((i % 2 == 0) and 0.03 or 0.0)
		local tone = Make.tone(Make.TIMBER, i)

		-- West wall, both faces.
		deco(clad, "CladWestOut" .. i, Vector3.new(boardT, courseH, 22), Vector3.new(-30.5 - proud, y, 42), tone, Enum.Material.WoodPlanks)
		deco(clad, "CladWestIn" .. i, Vector3.new(boardT, courseH, 22), Vector3.new(-29.5 + proud, y, 42), Make.tone(Make.TIMBER, i + 2), Enum.Material.WoodPlanks)

		-- North wall, split around the window opening (x -25 .. -19, y 9 .. 13).
		local split = y > 8.6 and y < 13.4
		if split then
			deco(clad, "CladNorthOutL" .. i, Vector3.new(5.5, courseH, boardT), Vector3.new(-27.75, y, 31 - proud), tone, Enum.Material.WoodPlanks)
			deco(clad, "CladNorthOutR" .. i, Vector3.new(17.5, courseH, boardT), Vector3.new(-10.25, y, 31 - proud), tone, Enum.Material.WoodPlanks)
			deco(clad, "CladNorthInL" .. i, Vector3.new(5.5, courseH, boardT), Vector3.new(-27.75, y, 32 + proud), Make.tone(Make.TIMBER, i + 1), Enum.Material.WoodPlanks)
			deco(clad, "CladNorthInR" .. i, Vector3.new(17.5, courseH, boardT), Vector3.new(-10.25, y, 32 + proud), Make.tone(Make.TIMBER, i + 1), Enum.Material.WoodPlanks)
		else
			deco(clad, "CladNorthOut" .. i, Vector3.new(29, courseH, boardT), Vector3.new(-16, y, 31 - proud), tone, Enum.Material.WoodPlanks)
			deco(clad, "CladNorthIn" .. i, Vector3.new(29, courseH, boardT), Vector3.new(-16, y, 32 + proud), Make.tone(Make.TIMBER, i + 1), Enum.Material.WoodPlanks)
		end

		-- South wall, split around the doorway, closed above the header.
		local southTone = Make.tone(Make.TIMBER, i + 3)
		deco(clad, "CladSouthOutW" .. i, Vector3.new(13.5, courseH, boardT), Vector3.new(-23.75, y, 53 + proud), southTone, Enum.Material.WoodPlanks)
		deco(clad, "CladSouthInW" .. i, Vector3.new(13.5, courseH, boardT), Vector3.new(-23.75, y, 52 - proud), Make.tone(Make.TIMBER, i + 4), Enum.Material.WoodPlanks)
		deco(clad, "CladSouthOutE" .. i, Vector3.new(2, courseH, boardT), Vector3.new(-2.5, y, 53 + proud), southTone, Enum.Material.WoodPlanks)
		deco(clad, "CladSouthInE" .. i, Vector3.new(2, courseH, boardT), Vector3.new(-2.5, y, 52 - proud), Make.tone(Make.TIMBER, i + 4), Enum.Material.WoodPlanks)
		if y >= 11.6 then
			deco(clad, "CladSouthOutH" .. i, Vector3.new(13.5, courseH, boardT), Vector3.new(-10.25, y, 53 + proud), southTone, Enum.Material.WoodPlanks)
			deco(clad, "CladSouthInH" .. i, Vector3.new(13.5, courseH, boardT), Vector3.new(-10.25, y, 52 - proud), Make.tone(Make.TIMBER, i + 4), Enum.Material.WoodPlanks)
		end

		-- East wall, split around the doorway below the header, closed above it.
		local eastTone = Make.tone(Make.TIMBER, i + 1)
		deco(clad, "CladEastOutA" .. i, Vector3.new(boardT, courseH, 5), Vector3.new(-1.5 + proud, y, 34), eastTone, Enum.Material.WoodPlanks)
		deco(clad, "CladEastInA" .. i, Vector3.new(boardT, courseH, 5), Vector3.new(-2.5 - proud, y, 34), eastTone, Enum.Material.WoodPlanks)
		deco(clad, "CladEastOutB" .. i, Vector3.new(boardT, courseH, 2.5), Vector3.new(-1.5 + proud, y, 51.75), eastTone, Enum.Material.WoodPlanks)
		deco(clad, "CladEastInB" .. i, Vector3.new(boardT, courseH, 2.5), Vector3.new(-2.5 - proud, y, 51.75), eastTone, Enum.Material.WoodPlanks)
		if y >= 11.6 then
			deco(clad, "CladEastOutH" .. i, Vector3.new(boardT, courseH, 14), Vector3.new(-1.5 + proud, y, 43.5), eastTone, Enum.Material.WoodPlanks)
			deco(clad, "CladEastInH" .. i, Vector3.new(boardT, courseH, 14), Vector3.new(-2.5 - proud, y, 43.5), eastTone, Enum.Material.WoodPlanks)
		end
	end

	-- Vertical battens over the board joints. None crosses the window or door.
	for i, z in ipairs({ 31.6, 36.1, 40.8, 45.5, 50.2, 52.5 }) do
		deco(clad, "BattenWest" .. i, Vector3.new(0.16, 11.6, 0.2), Vector3.new(-30.64 - 0.08, 9.9, z), Color3.fromRGB(58, 46, 36), Enum.Material.Wood)
	end
	for i, z in ipairs({ 31.6, 34.6, 51.0, 52.4 }) do
		deco(clad, "BattenEast" .. i, Vector3.new(0.16, 11.6, 0.2), Vector3.new(-1.36 + 0.08, 9.9, z), Color3.fromRGB(58, 46, 36), Enum.Material.Wood)
	end
	for i, x in ipairs({ -29.9, -25.6, -18.4, -13.0, -7.5, -2.7 }) do
		deco(clad, "BattenNorth" .. i, Vector3.new(0.2, 11.6, 0.16), Vector3.new(x, 9.9, 30.86 - 0.08), Color3.fromRGB(58, 46, 36), Enum.Material.Wood)
	end
	for i, x in ipairs({ -29.9, -25.2, -20.4, -17.6, -3.2, -2.2 }) do
		deco(clad, "BattenSouth" .. i, Vector3.new(0.2, 11.6, 0.16), Vector3.new(x, 9.9, 53.14 + 0.08), Color3.fromRGB(58, 46, 36), Enum.Material.Wood)
	end

	-- Corner posts standing on the piles, and the wall plate on top.
	for i, spot in ipairs({ { -30.85, 30.85 }, { -30.85, 53.15 }, { -1.15, 30.85 }, { -1.15, 53.15 } }) do
		deco(clad, "CornerPost" .. i, Vector3.new(0.55, 10.9, 0.55), Vector3.new(spot[1], 10.45, spot[2]), Color3.fromRGB(52, 42, 33), Enum.Material.Wood)
	end
	deco(clad, "WallPlateWest", Vector3.new(0.32, 0.36, 22.6), Vector3.new(-30.62, 15.85, 42), Make.WET_OAK, Enum.Material.Wood)
	deco(clad, "WallPlateEast", Vector3.new(0.32, 0.36, 22.6), Vector3.new(-1.38, 15.85, 42), Make.WET_OAK, Enum.Material.Wood)
	deco(clad, "WallPlateNorth", Vector3.new(29.6, 0.36, 0.32), Vector3.new(-16, 15.85, 30.88), Make.WET_OAK, Enum.Material.Wood)
	deco(clad, "WallPlateSouth", Vector3.new(29.6, 0.36, 0.32), Vector3.new(-16, 15.85, 53.12), Make.WET_OAK, Enum.Material.Wood)

	-- Salt bloom and wet boards low down, over the bilge line.
	local waterLine = water.Position.Y + water.Size.Y / 2
	for i, spot in ipairs({ { -30.66, 36.2, 30.95 }, { -30.66, 47.4, 30.95 }, { -19.2, 52.7, 30.95 }, { -9.4, 52.7, 30.95 }, { -1.32, 34.2, 30.95 }, { -26.4, 31.06, 30.95 } }) do
		deco(clad, "WetBoard" .. i, Vector3.new(3.2, 1.3, 0.06), Vector3.new(spot[1], waterLine + 0.35, spot[2]), Color3.fromRGB(44, 36, 29), Enum.Material.Wood)
	end
	for i, spot in ipairs({ { -30.66, 38.6 }, { -30.66, 49.8 }, { -13.6, 52.94 }, { -22.4, 30.98 }, { -1.34, 44.9 } }) do
		deco(clad, "SaltBloom" .. i, Vector3.new(1.5, 0.5, 0.05), Vector3.new(spot[1], waterLine - 0.2, spot[2]), Color3.fromRGB(146, 146, 136), Enum.Material.Slate)
	end

	-- ----------------------------------------------------------------- piles
	-- The house stands on rock, so the piles read as the footings it sits on:
	-- a rusted shoe on the rock, a short pile, and a bolt row facing out.
	local piles = Instance.new("Folder")
	piles.Name = "Piles"
	piles.Parent = house

	local pileSpots = { { -30.75, 30.75 }, { -30.75, 53.25 }, { -1.25, 30.75 }, { -1.25, 53.25 }, { -16, 30.75 }, { -16, 53.25 } }
	for i, spot in ipairs(pileSpots) do
		deco(piles, "PileShoe" .. i, Vector3.new(0.92, 0.12, 0.92), Vector3.new(spot[1], 4.02, spot[2]), Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
		deco(piles, "Pile" .. i, Vector3.new(0.72, 1.35, 0.72), Vector3.new(spot[1], 4.72, spot[2]), Color3.fromRGB(66, 54, 42), Enum.Material.Wood)
		deco(piles, "PileCap" .. i, Vector3.new(0.85, 0.16, 0.85), Vector3.new(spot[1], 5.45, spot[2]), Make.WET_OAK, Enum.Material.Wood)
	end
	-- Bolt rows and cross braces on the two long sides.
	Make.rivets(piles, "PileBoltSouth", Vector3.new(-30.75, 4.75, 53.62), Vector3.new(-16, 4.75, 53.62), 6, 0.1, Color3.fromRGB(96, 92, 86))
	Make.rivets(piles, "PileBoltNorth", Vector3.new(-30.75, 4.75, 30.38), Vector3.new(-16, 4.75, 30.38), 6, 0.1, Color3.fromRGB(96, 92, 86))
	decoSpan(piles, "PileBraceSouthA", Vector3.new(-30.6, 5.3, 53.62), Vector3.new(-16.2, 4.2, 53.62), 0.26, 0.26, Make.RUST, Enum.Material.CorrodedMetal)
	decoSpan(piles, "PileBraceSouthB", Vector3.new(-15.8, 5.3, 53.62), Vector3.new(-1.4, 4.2, 53.62), 0.26, 0.26, Make.RUST, Enum.Material.CorrodedMetal)
	decoSpan(piles, "PileBraceNorthA", Vector3.new(-30.6, 4.2, 30.38), Vector3.new(-16.2, 5.3, 30.38), 0.26, 0.26, Make.RUST, Enum.Material.CorrodedMetal)
	decoSpan(piles, "PileBraceNorthB", Vector3.new(-15.8, 4.2, 30.38), Vector3.new(-1.4, 5.3, 30.38), 0.26, 0.26, Make.RUST, Enum.Material.CorrodedMetal)
	for i, spot in ipairs({ { -30.75, 53.25 }, { -1.25, 53.25 }, { -30.75, 30.75 }, { -1.25, 30.75 } }) do
		deco(piles, "PileBoltFace" .. i, Vector3.new(0.12, 0.12, 0.12), Vector3.new(spot[1], 5.2, spot[2] < 42 and 30.38 or 53.62), Color3.fromRGB(96, 92, 86), Enum.Material.Metal)
	end

	-- ----------------------------------------------------------- the window
	local window = Instance.new("Folder")
	window.Name = "WindowDetail"
	window.Parent = house

	deco(window, "WindowSill", Vector3.new(6.8, 0.3, 1.1), Vector3.new(-22, 8.85, 30.6), Make.WET_OAK, Enum.Material.WoodPlanks)
	deco(window, "WindowSillDrip", Vector3.new(6.8, 0.12, 0.14), Vector3.new(-22, 8.64, 30.14), Color3.fromRGB(48, 40, 32), Enum.Material.Wood)
	for i, x in ipairs({ -24.5, -19.5 }) do
		deco(window, "SillBracket" .. i, Vector3.new(0.22, 0.5, 0.7), Vector3.new(x, 8.55, 30.7), Make.IRON, Enum.Material.Metal)
	end
	-- Outside frame, inside architrave, two mullions, one dull pane.
	for i, bar in ipairs({ { 0, 2.12, 6.5, 0.22 }, { 0, -2.12, 6.5, 0.22 }, { -3.14, 0, 0.22, 4.4 }, { 3.14, 0, 0.22, 4.4 } }) do
		deco(window, "WindowFrameOut" .. i, Vector3.new(bar[3], bar[4], 0.16), Vector3.new(-22 + bar[1], 11 + bar[2], 30.94), Make.WET_OAK, Enum.Material.Wood)
		deco(window, "WindowFrameIn" .. i, Vector3.new(bar[3], bar[4], 0.16), Vector3.new(-22 + bar[1], 11 + bar[2], 32.06), Color3.fromRGB(60, 49, 38), Enum.Material.Wood)
	end
	for i, x in ipairs({ -23.05, -20.95 }) do
		deco(window, "WindowMullion" .. i, Vector3.new(0.16, 3.9, 0.3), Vector3.new(x, 11, 31.5), Make.WET_OAK, Enum.Material.Wood)
	end
	local pane = deco(window, "WindowGlass", Vector3.new(5.7, 3.7, 0.1), Vector3.new(-22, 11, 31.5), Color3.fromRGB(96, 116, 118), Enum.Material.Glass)
	pane.Transparency = 0.45
	pane.Reflectance = 0.08
	-- Two shutter hinges at the top edge, where the shutter is hung.
	for i, x in ipairs({ -24.6, -19.4 }) do
		deco(window, "ShutterHingePlate" .. i, Vector3.new(0.3, 0.34, 0.3), Vector3.new(x, 14.4, 32.7), Make.RUST, Enum.Material.CorrodedMetal)
		deco(window, "ShutterHingePin" .. i, Vector3.new(0.14, 0.14, 0.5), Vector3.new(x, 14.4, 32.9), Make.IRON, Enum.Material.Metal)
	end
	deco(window, "WindowSalt", Vector3.new(1.2, 0.34, 0.06), Vector3.new(-23.4, 9.1, 30.86), Color3.fromRGB(148, 148, 138), Enum.Material.Slate)

	-- ------------------------------------------------------------ the doors
	-- Two frames, one moving leaf. The leaf is a Model whose pivot is the hinge
	-- line on the north pier of the east doorway: closed it fills the opening,
	-- and it starts swung 80 degrees into the house, so the way in is clear.
	-- Doors.luau owns the swing, the sound and the collision rules.
	local door = Instance.new("Folder")
	door.Name = "DoorDetail"
	door.Parent = house

	-- East doorway frame: two piers, a head and a lintel over 14 studs.
	deco(door, "DoorJambNorth", Vector3.new(0.55, 7.4, 0.55), Vector3.new(-2, 7.7, 36.75), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "DoorJambSouth", Vector3.new(0.55, 7.4, 0.55), Vector3.new(-2, 7.7, 50.25), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "DoorHead", Vector3.new(0.55, 0.5, 13.9), Vector3.new(-2, 11.15, 43.5), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "DoorLintel", Vector3.new(0.4, 0.6, 14.5), Vector3.new(-2.05, 11.5, 43.5), Color3.fromRGB(68, 56, 44), Enum.Material.Wood)
	deco(door, "DoorArchitraveN", Vector3.new(0.12, 7.6, 0.24), Vector3.new(-2.35, 7.7, 36.6), Color3.fromRGB(64, 52, 41), Enum.Material.Wood)
	deco(door, "DoorArchitraveS", Vector3.new(0.12, 7.6, 0.24), Vector3.new(-2.35, 7.7, 50.4), Color3.fromRGB(64, 52, 41), Enum.Material.Wood)

	-- South doorway frame: the boat door, on the walk line from the deck.
	deco(door, "SouthJambWest", Vector3.new(0.55, 7.4, 0.55), Vector3.new(-16.75, 7.7, 52.5), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "SouthJambEast", Vector3.new(0.55, 7.4, 0.55), Vector3.new(-3.75, 7.7, 52.5), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "SouthDoorHead", Vector3.new(13.5, 0.5, 0.55), Vector3.new(-10.25, 11.15, 52.5), Make.WET_OAK, Enum.Material.Wood)
	deco(door, "SouthDoorLintel", Vector3.new(14.2, 0.6, 0.4), Vector3.new(-10.25, 11.5, 52.5), Color3.fromRGB(68, 56, 44), Enum.Material.Wood)
	deco(door, "SouthArchitraveW", Vector3.new(0.24, 7.6, 0.12), Vector3.new(-16.9, 7.7, 52.85), Color3.fromRGB(64, 52, 41), Enum.Material.Wood)
	deco(door, "SouthArchitraveE", Vector3.new(0.24, 7.6, 0.12), Vector3.new(-3.6, 7.7, 52.85), Color3.fromRGB(64, 52, 41), Enum.Material.Wood)

	-- The east leaf: nine boards over 13.3 studs, hung on the north pier.
	local leafHinge = CFrame.new(-2.78, 4.15, 37.0)
	local leaf = Instance.new("Model")
	leaf.Name = "BoathouseDoorLeaf"
	leaf.Parent = door
	for i = 1, 9 do
		local localZ = 0.7 + (i - 1) * 1.48
		local board = Make.part(leaf, "DoorBoard" .. i, Vector3.new(0.22, 7.4, 1.4), leafHinge * CFrame.new(0, 3.75, localZ), Make.tone(Make.TIMBER, i + 1), Enum.Material.WoodPlanks)
		board.CanCollide = false
	end
	for i, localY in ipairs({ 1.1, 6.3 }) do
		local ledge = Make.part(leaf, "DoorLedge" .. i, Vector3.new(0.16, 0.55, 13.3), leafHinge * CFrame.new(-0.19, localY, 6.65), Color3.fromRGB(60, 49, 38), Enum.Material.WoodPlanks)
		ledge.CanCollide = false
	end
	local kick = Make.part(leaf, "DoorKickPlate", Vector3.new(0.06, 1.3, 13.1), leafHinge * CFrame.new(-0.15, 0.75, 6.65), Color3.fromRGB(88, 92, 92), Enum.Material.Metal)
	kick.CanCollide = false
	-- Three hinge barrels with pins, on the hanging edge.
	for i, localY in ipairs({ 0.7, 3.75, 6.8 }) do
		local a = leafHinge * Vector3.new(-0.06, localY - 0.34, 0.08)
		local b = leafHinge * Vector3.new(-0.06, localY + 0.34, 0.08)
		Make.pipe(leaf, "DoorHingeBarrel" .. i, a, b, 0.16, Make.RUST, Enum.Material.CorrodedMetal)
		Make.pipe(leaf, "DoorHingePin" .. i, a - Vector3.new(0, 0.08, 0), b + Vector3.new(0, 0.08, 0), 0.06, Make.IRON, Enum.Material.Metal)
		local plate = Make.part(leaf, "DoorHingePlate" .. i, Vector3.new(0.06, 0.9, 0.5), leafHinge * CFrame.new(-0.18, localY, 0.5), Make.RUST, Enum.Material.CorrodedMetal)
		plate.CanCollide = false
	end
	-- Ring handle on a back plate, and a sliding latch bar, at the free edge.
	local back = Make.part(leaf, "DoorHandlePlate", Vector3.new(0.07, 0.9, 0.6), leafHinge * CFrame.new(-0.16, 3.5, 11.7), Make.tone(Make.RUST_TONES, 2), Enum.Material.CorrodedMetal)
	back.CanCollide = false
	for i = 1, 8 do
		local a = math.rad(i * 45)
		local b = math.rad((i + 1) * 45)
		local centre = leafHinge * CFrame.new(-0.26, 3.5, 11.7)
		local p1 = centre * Vector3.new(0, math.sin(a) * 0.3, math.cos(a) * 0.3)
		local p2 = centre * Vector3.new(0, math.sin(b) * 0.3, math.cos(b) * 0.3)
		Make.pipe(leaf, "DoorRing" .. i, p1, p2, 0.055, Make.IRON, Enum.Material.Metal)
	end
	local latch = Make.part(leaf, "DoorLatchBar", Vector3.new(0.1, 0.16, 1.7), leafHinge * CFrame.new(-0.2, 4.7, 12.3), Make.IRON, Enum.Material.Metal)
	latch.CanCollide = false
	local latchKeeper = deco(door, "DoorLatchKeeper", Vector3.new(0.18, 0.4, 0.28), Vector3.new(-2.42, 8.85, 50.1), Make.IRON, Enum.Material.Metal)
	latchKeeper.CanCollide = false

	leaf.WorldPivot = leafHinge
	Doors.register("boathouse_door", leaf, leafHinge, leafHinge * CFrame.Angles(0, math.rad(-80), 0), {
		seconds = 0.8,
		sound = "DoorMetal",
		startsOpen = true,
		solid = true,
		blockCentre = Vector3.new(-2.4, 8, 43.5),
		blockRadius = 8,
	})

	-- The prompt hangs on the south pier, so it is reachable with the leaf in
	-- either state and it never moves with the leaf.
	Make.prompt(door.DoorJambSouth, {
		tag = "Hinge",
		action = "Open door",
		object = "Boathouse Door",
		distance = 8,
		action = "Close door",
		data = { DoorId = "boathouse_door", OpenText = "Open door", CloseText = "Close door" },
	})

	-- --------------------------------------------------------------- hatch
	-- A bilge hatch in the floor by the bench. It is a real lid on a real
	-- hinge, and it opens onto a black sump: there is no hole to fall into,
	-- because the sump is a flat dark plate on the floor, not a cut in it.
	local hatchFolder = Instance.new("Folder")
	hatchFolder.Name = "BilgeHatch"
	hatchFolder.Parent = house

	local hatchFrameA = deco(hatchFolder, "HatchFrameA", Vector3.new(3.9, 0.16, 0.35), Vector3.new(-11, 4.06, 44.3), Make.IRON, Enum.Material.CorrodedMetal)
	deco(hatchFolder, "HatchFrameB", Vector3.new(3.9, 0.16, 0.35), Vector3.new(-11, 4.06, 47.7), Make.IRON, Enum.Material.CorrodedMetal)
	deco(hatchFolder, "HatchFrameC", Vector3.new(0.35, 0.16, 3.9), Vector3.new(-12.8, 4.06, 46), Make.IRON, Enum.Material.CorrodedMetal)
	deco(hatchFolder, "HatchFrameD", Vector3.new(0.35, 0.16, 3.9), Vector3.new(-9.2, 4.06, 46), Make.IRON, Enum.Material.CorrodedMetal)
	deco(hatchFolder, "HatchSump", Vector3.new(3.3, 0.04, 3.3), Vector3.new(-11, 4.03, 46), Color3.fromRGB(10, 12, 12), Enum.Material.SmoothPlastic)

	local hatchHinge = CFrame.new(-12.7, 4.14, 46)
	local hatchLid = Instance.new("Model")
	hatchLid.Name = "BilgeHatchLid"
	hatchLid.Parent = hatchFolder
	local lid = Make.part(hatchLid, "HatchLid", Vector3.new(3.4, 0.12, 3.4), CFrame.new(-11, 4.14, 46), Color3.fromRGB(74, 70, 62), Enum.Material.DiamondPlate)
	lid.CanCollide = false
	Make.part(hatchLid, "HatchLidRib", Vector3.new(3.0, 0.06, 0.3), CFrame.new(-11, 4.215, 46), Make.IRON, Enum.Material.Metal).CanCollide = false
	for i, z in ipairs({ 44.6, 47.4 }) do
		Make.pipe(hatchLid, "HatchHinge" .. i, Vector3.new(-12.7, 4.14, z - 0.18), Vector3.new(-12.7, 4.14, z + 0.18), 0.09, Make.RUST, Enum.Material.CorrodedMetal)
	end
	hatchLid.WorldPivot = hatchHinge
	Doors.register("boathouse_hatch", hatchLid, hatchHinge, hatchHinge * CFrame.Angles(0, 0, math.rad(105)), {
		seconds = 0.6,
		sound = "MetalHatch",
		startsOpen = false,
		solid = false,
		blockCentre = Vector3.new(-11, 4.5, 46),
		blockRadius = 3.5,
	})

	Make.prompt(hatchFrameA, {
		tag = "Hinge",
		action = "Open hatch",
		object = "Bilge Hatch",
		distance = 8,
		data = { DoorId = "boathouse_hatch", OpenText = "Open hatch", CloseText = "Close hatch" },
	})

	-- ----------------------------------------------------------------- roof
	local roof = Instance.new("Folder")
	roof.Name = "RoofSheet"
	roof.Parent = house

	local ridgeCount = 26
	local roofWidth = 30
	for i = 1, ridgeCount do
		local x = -31 + (i - 0.5) * (roofWidth / ridgeCount)
		local ridge = deco(roof, "RoofRidge" .. i, Vector3.new(0.24, 0.2, 24), Vector3.new(x, 17.09, 42), Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
		ridge.Reflectance = 0.02
	end
	deco(roof, "RoofLap", Vector3.new(30.4, 0.24, 0.5), Vector3.new(-16, 17.06, 42), Color3.fromRGB(78, 80, 78), Enum.Material.Metal)
	deco(roof, "RoofFlashNorth", Vector3.new(30.6, 0.36, 0.42), Vector3.new(-16, 17.2, 30.2), Make.tone(Make.RUST_TONES, 1), Enum.Material.CorrodedMetal)
	deco(roof, "RoofFlashSouth", Vector3.new(30.6, 0.36, 0.42), Vector3.new(-16, 17.2, 53.8), Make.tone(Make.RUST_TONES, 2), Enum.Material.CorrodedMetal)
	-- Roof nails in three rows across the sheets.
	for i, z in ipairs({ 31.4, 42, 52.6 }) do
		Make.rivets(roof, "RoofNailRow" .. i, Vector3.new(-30.4, 17.06, z), Vector3.new(-1.6, 17.06, z), 13, 0.09, Color3.fromRGB(64, 58, 52))
	end
	-- Gutter along the west eave, with outlets, brackets and two downpipes.
	for i = 1, 3 do
		deco(roof, "Gutter" .. i, Vector3.new(0.55, 0.42, 7.9), Vector3.new(-31.2, 16.6, 34 + (i - 1) * 8), Color3.fromRGB(74, 76, 74), Enum.Material.CorrodedMetal)
	end
	for i, z in ipairs({ 34.2, 41.8, 49.8 }) do
		deco(roof, "GutterBracket" .. i, Vector3.new(0.2, 0.6, 0.3), Vector3.new(-30.9, 16.5, z), Make.RUST, Enum.Material.CorrodedMetal)
	end
	for i, z in ipairs({ 34.2, 49.8 }) do
		Make.pipe(roof, "DownpipeTop" .. i, Vector3.new(-31.2, 16.5, z), Vector3.new(-31.05, 12.0, z), 0.24, Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
		Make.pipe(roof, "DownpipeLow" .. i, Vector3.new(-31.05, 12.0, z), Vector3.new(-31.2, 4.7, z), 0.24, Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
		for j, y in ipairs({ 13.2, 8.6, 5.6 }) do
			deco(roof, "DownpipeBracket" .. i .. "_" .. j, Vector3.new(0.34, 0.16, 0.5), Vector3.new(-30.86, y, z), Make.IRON, Enum.Material.Metal)
		end
	end

	-- ------------------------------------------------------- bench and shelf
	local tools = Instance.new("Folder")
	tools.Name = "BenchDetail"
	tools.Parent = house

	deco(tools, "ToolBoard", Vector3.new(5.2, 3.0, 0.14), Vector3.new(-8, 9.4, 32.14), Make.tone(Make.TIMBER, 3), Enum.Material.WoodPlanks)
	deco(tools, "ToolBoardRail", Vector3.new(5.2, 0.14, 0.18), Vector3.new(-8, 10.85, 32.2), Color3.fromRGB(60, 49, 38), Enum.Material.Wood)
	for i = 1, 4 do
		local x = -10.2 + (i - 1) * 1.5
		deco(tools, "ToolHanger" .. i, Vector3.new(0.5, 0.34, 0.18), Vector3.new(x, 10.3, 32.26), Make.IRON, Enum.Material.Metal)
		deco(tools, "ToolHook" .. i, Vector3.new(0.1, 0.5, 0.1), Vector3.new(x, 9.95, 32.3), Make.IRON, Enum.Material.Metal)
	end
	deco(tools, "ViceBody", Vector3.new(1.2, 0.7, 0.85), Vector3.new(-11.0, 6.95, 34.5), Color3.fromRGB(70, 78, 80), Enum.Material.Metal)
	deco(tools, "ViceJaw", Vector3.new(0.75, 0.5, 0.7), Vector3.new(-11.0, 7.28, 35.05), Make.RUST, Enum.Material.CorrodedMetal)
	deco(tools, "ViceScrew", Vector3.new(0.16, 0.16, 1.1), Vector3.new(-11.0, 6.95, 35.6), Make.IRON, Enum.Material.Metal)
	deco(tools, "ViceHandle", Vector3.new(1.5, 0.14, 0.14), Vector3.new(-11.0, 6.95, 35.9), Make.IRON, Enum.Material.Metal)
	deco(tools, "BenchStop", Vector3.new(0.32, 0.4, 0.5), Vector3.new(-4.9, 6.8, 34.2), Color3.fromRGB(60, 49, 38), Enum.Material.Wood)
	for i, spot in ipairs({ { -9.2, 35.2 }, { -7.6, 34.6 }, { -10.4, 34.2 } }) do
		deco(tools, "BenchWear" .. i, Vector3.new(1.1, 0.05, 0.7), Vector3.new(spot[1], 6.6, spot[2]), Color3.fromRGB(84, 72, 56), Enum.Material.Wood)
	end
	-- Shelf brackets, so the shelf is carried and not floating.
	for i, x in ipairs({ -27.2, -20.8 }) do
		deco(tools, "ShelfBracket" .. i, Vector3.new(0.24, 1.1, 0.7), Vector3.new(x, 6.55, 35.05), Make.IRON, Enum.Material.Metal)
	end
	deco(tools, "ShelfEdge", Vector3.new(7.1, 0.12, 0.16), Vector3.new(-24, 7.16, 34.55), Make.tone(Make.TIMBER, 2), Enum.Material.Wood)

	-- Drain pipe collars and clips, and the wear on the east wall paint.
	local wear = Instance.new("Folder")
	wear.Name = "Weathering"
	wear.Parent = house

	for i, y in ipairs({ 4.6, 5.3 }) do
		deco(wear, "DrainCollar" .. i, Vector3.new(1.16, 0.14, 1.16), Vector3.new(-29, y, 50), Color3.fromRGB(84, 76, 68), Enum.Material.CorrodedMetal)
	end
	deco(wear, "DrainClip", Vector3.new(0.2, 0.3, 1.3), Vector3.new(-29.55, 5.0, 50), Make.IRON, Enum.Material.Metal)
	deco(wear, "PaintWornEast", Vector3.new(0.06, 1.9, 1.3), Vector3.new(-1.42, 9.1, 34.2), Color3.fromRGB(146, 140, 128), Enum.Material.SmoothPlastic)
	deco(wear, "PaintWornEastLow", Vector3.new(0.06, 0.9, 0.8), Vector3.new(-1.42, 5.1, 51.2), Color3.fromRGB(132, 128, 118), Enum.Material.SmoothPlastic)
	-- Rust streaks running down from the door hinges and the window brackets.
	for i, spot in ipairs({ { -2.44, 8.6, 30.9 }, { -2.44, 6.2, 35.5 }, { -24.5, 8.2, 30.92 }, { -19.5, 8.2, 30.92 } }) do
		deco(wear, "RustStreak" .. i, Vector3.new(0.34, 1.0, 0.06), Vector3.new(spot[1], spot[2] - 0.5, spot[3]), Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
	end
	for i, z in ipairs({ 34.2, 49.8 }) do
		deco(wear, "RustStreakGutter" .. i, Vector3.new(0.2, 5.5, 0.2), Vector3.new(-30.72, 13.4, z), Make.tone(Make.RUST_TONES, 1), Enum.Material.CorrodedMetal)
	end

	refs.BoathouseWater = water
	refs.PumpHousing = pumpBase
	refs.PumpHandle = pumpHandle
	refs.PumpPrompt = pumpPrompt
	refs.Toolbox = toolbox
	refs.ToolboxPrompt = toolboxPrompt
	refs.TapePrompt = tape:FindFirstChildOfClass("ProximityPrompt")
	refs.BoathouseDoorPosition = Vector3.new(-2.4, 4, 43.5)
	refs.BoathouseLamp = lamp
end

return Boathouse
