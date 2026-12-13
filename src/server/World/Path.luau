--[[
	Path.luau

	The gully between the landing and the station, and the two ways across it.

	Route A (two players): the footbridge. The drum winch has no ratchet, so
	the span drops the moment nobody turns the crank. One player turns, one
	player crosses. Once a player is on the far side they can drop the pin and
	latch the span up for the group.

	Route B (solo): the west ledge. Longer, narrow, and blocked by a fallen
	beam that has to be dragged aside. No second player needed.

	Document 3 (the condemned bridge notice) is nailed to the winch post.

	Detail pass: the gully walls are cut stone courses, the ledge has a rock
	face and loose stone, the rail carries a sagging chain, and the footbridge
	is ten separate boards with rope handrails. All of that decoration is
	non-collidable, so no route, reach or walk height changes. Only the parts
	named "Plank..." are walk surfaces: Index.luau makes those solid when the
	span is up and every other bridge part non-collidable.
]]

local Make = require(script.Parent.Make)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local Path = {}

-- The open gully runs from the station apron (z = 8) to the gravel approach
-- (z = 28), so the span is 20 studs and sits between those two banks.
Path.BRIDGE_X = 6
Path.BRIDGE_Z = 18
Path.BRIDGE_SPAN = 20
Path.BRIDGE_REST_Y = 2.1
Path.BRIDGE_UP_Y = 4.2
Path.LEDGE_X = -33
Path.LEDGE_Z = 14

-- ---------------------------------------------------------------- palette
local WET_ROCK = {
	Color3.fromRGB(58, 64, 68),
	Color3.fromRGB(68, 74, 78),
	Color3.fromRGB(50, 56, 60),
	Color3.fromRGB(76, 81, 82),
}
local ROCK_DARK = Color3.fromRGB(44, 50, 54)
local WEED = Color3.fromRGB(48, 62, 52)
local WEED_DARK = Color3.fromRGB(40, 54, 46)
local SALT = Color3.fromRGB(148, 146, 132)
local IRON = Color3.fromRGB(62, 66, 70)
local IRON_LIGHT = Color3.fromRGB(84, 90, 94)
local RUST = Color3.fromRGB(108, 64, 40)
local RUST_DARK = Color3.fromRGB(84, 50, 32)
local ROPE = Color3.fromRGB(134, 118, 92)
local ROPE_DARK = Color3.fromRGB(108, 94, 72)

-- ---------------------------------------------------------------- helpers
--- A stable pseudo random number in 0..1. The island is the same on every
--- server, so the rock reads as varied but never changes between runs.
local function noise(index, seed)
	local value = math.sin(index * 127.1 + seed * 311.7) * 43758.5453
	return value - math.floor(value)
end

--- One non-collidable stone.
local function stone(parent, name, position, size, rx, ry, rz, color)
	local part = Make.part(
		parent,
		name,
		size,
		CFrame.new(position) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)),
		color or Make.STONE[1],
		Enum.Material.Slate
	)
	part.CanCollide = false
	return part
end

--- A small tuft of weed at the waterline. Non-collidable.
local function weedTuft(parent, name, position, height, lean)
	local tuft = Make.part(
		parent,
		name,
		Vector3.new(0.14, height, 0.14),
		CFrame.new(position) * CFrame.Angles(math.rad(lean), 0, math.rad(lean * 0.6)),
		WEED,
		Enum.Material.Grass
	)
	tuft.CanCollide = false
	return tuft
end

function Path.build(root, refs)
	local path = Instance.new("Folder")
	path.Name = "Path"
	path.Parent = root

	-- ------------------------------------------------------------------ gully
	-- A cut in the rock, open to the sea. Falling in is wet, not fatal.
	local gullyFloor = Make.box(path, "GullyFloor", Vector3.new(94, 4, 30), Vector3.new(6, -0.2, 14), Make.ROCK, Enum.Material.Rock)
	Make.surface(gullyFloor, "Gravel")

	local gullyWater = Make.box(path, "GullyWater", Vector3.new(94, 0.6, 30), Vector3.new(6, 1.5, 14), Color3.fromRGB(26, 45, 49), Enum.Material.Water)
	gullyWater.CanCollide = false
	gullyWater.Transparency = 0.4
	Make.surface(gullyWater, "Water")

	-- Two low steps against the gully walls, so a player who falls in can
	-- always climb back out. Floor top is 1.8, step top is 3.2, bank is 4.
	for _, side in ipairs({ 1, -1 }) do
		local z = 14 + side * 12.5
		Make.box(path, "GullyStep", Vector3.new(14, 1.4, 3), Vector3.new(6, 2.5, z), Make.ROCK, Enum.Material.Rock)
	end

	-- ------------------------------------------------------ gully stone faces
	-- Three cut courses at the top of each wall, rough blocks below them, then
	-- a wet band and a salt line at the water. Decoration only: none of these
	-- parts can carry weight, so the gully keeps its shape for gameplay.
	local gullyStone = Instance.new("Folder")
	gullyStone.Name = "GullyStone"
	gullyStone.Parent = path

	for side = 0, 1 do
		local faceZ = (side == 0) and 8.0 or 28.0
		local depth = (side == 0) and 1.0 or -1.0

		-- Cut courses, each block set a little proud of the one below.
		for row = 0, 2 do
			local y = 3.52 - row * 0.78
			for i = 0, 19 do
				local n = noise(i * 3 + row * 7 + side * 41, 1)
				stone(
					gullyStone,
					"WallCourse" .. side .. "_" .. row .. "_" .. i,
					Vector3.new(-16 + i * 2.4 + n * 0.4, y, faceZ + depth * (0.35 + n * 0.28)),
					Vector3.new(2.2 - n * 0.5, 0.74 + n * 0.16, 1.0 + n * 0.35),
					0,
					n * 8 - 4,
					n * 5 - 2.5,
					Make.tone(WET_ROCK, i + row + side)
				)
			end
		end

		-- Rough blocks from the lowest course down to the water.
		for i = 0, 26 do
			local n = noise(i * 5 + side * 13, 2)
			stone(
				gullyStone,
				"WallBlock" .. side .. "_" .. i,
				Vector3.new(-18 + i * 1.75, 2.42 - n * 0.65, faceZ + depth * (0.45 + n * 0.3)),
				Vector3.new(1.2 + n * 0.9, 0.7 + n * 0.5, 0.8 + n * 0.5),
				n * 12 - 6,
				n * 20 - 10,
				n * 10 - 5,
				Make.tone(WET_ROCK, i + side * 3)
			)
		end

		-- Wet band under the waterline and the salt line just above it.
		local bandZ = faceZ + depth * 1.12
		for i = 0, 15 do
			local x = -14 + i * 2.8
			local band = Make.part(gullyStone, "WetBand" .. side .. "_" .. i, Vector3.new(2.6, 0.6, 0.1), CFrame.new(x, 1.75, bandZ), ROCK_DARK, Enum.Material.Rock)
			band.CanCollide = false
			local salt = Make.part(gullyStone, "SaltBand" .. side .. "_" .. i, Vector3.new(2.3, 0.13, 0.09), CFrame.new(x, 2.14, bandZ + depth * 0.02), SALT, Enum.Material.SmoothPlastic)
			salt.CanCollide = false
		end

		-- Weed along the waterline, in clumps of two or three.
		for i = 0, 9 do
			local x = -12 + i * 4.2
			local n = noise(i + side * 23, 4)
			weedTuft(gullyStone, "Weed" .. side .. "_" .. i, Vector3.new(x, 1.85, bandZ - depth * 0.06), 0.55 + n * 0.5, 8 + n * 22)
			weedTuft(gullyStone, "WeedB" .. side .. "_" .. i, Vector3.new(x + 0.7, 1.8, bandZ - depth * 0.1), 0.4 + n * 0.35, -(6 + n * 18))
		end
	end

	-- Boulders and wet stone on the gully floor, clear of the steps.
	local gullyFloorStone = Instance.new("Folder")
	gullyFloorStone.Name = "GullyFloorStone"
	gullyFloorStone.Parent = path
	for i = 0, 29 do
		local n = noise(i * 3.3, 5)
		local x = -14 + noise(i * 1.7, 6) * 42
		local z = 10 + noise(i * 2.9, 7) * 16
		local size = 0.55 + n * 0.75
		local part = Make.part(
			gullyFloorStone,
			"FloorStone" .. i,
			Vector3.new(size * 1.4, size * 0.6, size),
			CFrame.new(x, 1.8 + size * 0.2, z) * CFrame.Angles(math.rad(n * 14 - 7), math.rad(n * 40 - 20), math.rad(n * 10 - 5)),
			Make.tone(WET_ROCK, i),
			Enum.Material.Rock
		)
		part.CanCollide = false
	end

	-- Step detail: a worn nose on each step and an iron staple to climb by.
	for _, side in ipairs({ 1, -1 }) do
		local z = 14 + side * 12.5
		local nose = Make.part(path, "StepNose" .. side, Vector3.new(13.8, 0.2, 0.32), CFrame.new(6, 3.12, z - side * 1.42), Color3.fromRGB(80, 84, 82), Enum.Material.Rock)
		nose.CanCollide = false
		Make.part(path, "StepStaplePin" .. side, Vector3.new(0.16, 0.5, 0.16), CFrame.new(11.4, 3.05, z - side * 1.5), IRON, Enum.Material.Metal).CanCollide = false
		Make.part(path, "StepStaplePinB" .. side, Vector3.new(0.16, 0.5, 0.16), CFrame.new(12.1, 3.05, z - side * 1.5), IRON, Enum.Material.Metal).CanCollide = false
		Make.part(path, "StepStapleBar" .. side, Vector3.new(0.85, 0.16, 0.16), CFrame.new(11.75, 3.3, z - side * 1.5), IRON_LIGHT, Enum.Material.Metal).CanCollide = false
		weedTuft(path, "StepWeedA" .. side, Vector3.new(3.2, 1.95, z - side * 1.3), 0.6, 12)
		weedTuft(path, "StepWeedB" .. side, Vector3.new(8.6, 1.9, z - side * 1.2), 0.45, -9)
	end

	-- ------------------------------------------------------------- gravel path
	local approach = Make.box(path, "Approach", Vector3.new(14, 0.4, 12), Vector3.new(6, 4.2, 34), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(approach, "Gravel")

	-- The apron is wide enough for the bridge landing (x 2..10) and the pin
	-- post, so nobody steps off the north bank into the gully.
	local apron = Make.box(path, "StationApron", Vector3.new(26, 0.4, 8), Vector3.new(11, 4.2, 4), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(apron, "Gravel")

	-- Wet grit along both banks: flat patches, no height change.
	for i = 0, 15 do
		local n = noise(i * 4.1, 8)
		local x = -10 + i * 2.4
		local patch = Make.part(path, "BankGrit" .. i, Vector3.new(1.6 + n, 0.05, 0.9 + n * 0.6), CFrame.new(x, 4.42, 8.6 + n * 0.4), Color3.fromRGB(38, 42, 44), Enum.Material.Ground)
		patch.CanCollide = false
		local patch2 = Make.part(path, "BankGritB" .. i, Vector3.new(1.4 + n * 0.8, 0.05, 0.8 + n * 0.5), CFrame.new(x + 0.6, 4.42, 27.4 - n * 0.4), Color3.fromRGB(40, 44, 46), Enum.Material.Ground)
		patch2.CanCollide = false
	end

	-- ------------------------------------------------------------------ ledge
	-- The solo road. Narrow, no rail on the inside, wind on the outside.
	local ledge = Make.box(path, "WestLedge", Vector3.new(5, 1, 28), Vector3.new(Path.LEDGE_X, 3.5, Path.LEDGE_Z), Make.ROCK, Enum.Material.Rock)
	Make.surface(ledge, "Gravel")

	-- Support under the ledge. Without it the shelf hangs over the gully.
	Make.box(path, "LedgeBase", Vector3.new(5, 1.2, 28), Vector3.new(Path.LEDGE_X, 2.4, Path.LEDGE_Z), Make.ROCK, Enum.Material.Rock)

	-- Rock shelf from the north end of the ledge to the station apron. This is
	-- the last link of the solo route: ledge -> apron -> forecourt -> door.
	local causeway = Make.box(path, "LedgeCauseway", Vector3.new(29.5, 2.2, 4), Vector3.new(-15.75, 2.9, 0), Make.ROCK, Enum.Material.Rock)
	Make.surface(causeway, "Gravel")

	-- Rail on the sea side only. The other side is a wall of rock.
	Make.box(path, "LedgeRail", Vector3.new(0.25, 0.25, 28), Vector3.new(Path.LEDGE_X - 2.2, 6.4, Path.LEDGE_Z), Make.RUST, Enum.Material.Metal)
	for i = 0, 6 do
		Make.box(path, "LedgeRailPost", Vector3.new(0.25, 2.6, 0.25), Vector3.new(Path.LEDGE_X - 2.2, 5.2, 1 + i * 4), Make.RUST, Enum.Material.Metal)
	end

	-- Rail detail: a bracket plate and two bolts at every post, then a chain
	-- that sags between the posts. It is the only thing between you and the
	-- gully, and it is not one piece any more.
	local railDetail = Instance.new("Folder")
	railDetail.Name = "LedgeRailDetail"
	railDetail.Parent = path
	local railX = Path.LEDGE_X - 2.2
	for i = 0, 6 do
		local z = 1 + i * 4
		local plate = Make.part(railDetail, "RailBracket" .. i, Vector3.new(0.12, 0.62, 0.5), CFrame.new(railX + 0.16, 5.55, z), IRON, Enum.Material.Metal)
		plate.CanCollide = false
		Make.rivets(railDetail, "RailBolt" .. i, Vector3.new(railX + 0.22, 5.34, z - 0.16), Vector3.new(railX + 0.22, 5.34, z + 0.16), 2, 0.09, IRON_LIGHT)
		local cap = Make.part(railDetail, "RailCap" .. i, Vector3.new(0.4, 0.14, 0.4), CFrame.new(railX, 6.55, z), RUST_DARK, Enum.Material.CorrodedMetal)
		cap.CanCollide = false
		if i < 6 then
			local a = Vector3.new(railX, 6.34, z)
			local b = Vector3.new(railX, 6.34, z + 4)
			Make.chain(railDetail, "RailChain" .. i, a, b, 0.34, 5, 0.075, IRON)
			Make.chain(railDetail, "RailChainB" .. i, a - Vector3.new(0, 0.3, 0), b - Vector3.new(0, 0.3, 0), 0.4, 5, 0.062, RUST_DARK)
		end
	end
	-- A length of wire with a broken, hanging end.
	Make.pipe(railDetail, "BrokenWire", Vector3.new(railX, 6.3, 24.9), Vector3.new(railX + 0.1, 5.85, 25.4), 0.045, RUST, Enum.Material.Metal)
	Make.pipe(railDetail, "BrokenWireB", Vector3.new(railX + 0.1, 5.85, 25.4), Vector3.new(railX + 0.05, 5.7, 25.8), 0.04, RUST_DARK, Enum.Material.Metal)

	-- Rock face on the inside of the ledge: courses, a crack, a bulge.
	local ledgeStone = Instance.new("Folder")
	ledgeStone.Name = "LedgeStone"
	ledgeStone.Parent = path
	for row = 0, 6 do
		local y = 4.7 + row * 1.5
		for i = 0, 11 do
			local n = noise(i * 7 + row * 11, 3)
			stone(
				ledgeStone,
				"FaceStone" .. row .. "_" .. i,
				Vector3.new(-30.82 - n * 0.18, y, 2.4 + i * 2.2 + n * 0.3),
				Vector3.new(0.85 + n * 0.45, 1.32 + n * 0.36, 2.0 - n * 0.5),
				n * 6 - 3,
				n * 8 - 4,
				n * 4 - 2,
				Make.tone(Make.STONE, i + row)
			)
		end
	end
	-- A dark crack running up the face, and a course that juts out.
	Make.part(ledgeStone, "FaceCrack", Vector3.new(0.1, 3.4, 0.35), CFrame.new(-30.35, 7.4, 12.6) * CFrame.Angles(0, 0, math.rad(6)), ROCK_DARK, Enum.Material.Slate).CanCollide = false
	Make.part(ledgeStone, "FaceShelf", Vector3.new(1.5, 0.34, 5.4), CFrame.new(-30.6, 9.9, 20.4) * CFrame.Angles(math.rad(4), 0, 0), Make.STONE[2], Enum.Material.Slate).CanCollide = false
	Make.part(ledgeStone, "FaceShelfUnder", Vector3.new(1.1, 0.5, 5.0), CFrame.new(-30.8, 9.6, 20.4), ROCK_DARK, Enum.Material.Slate).CanCollide = false

	-- Loose stone on the ledge and a fall of small rock under the beam.
	local ledgeLoose = Instance.new("Folder")
	ledgeLoose.Name = "LedgeLoose"
	ledgeLoose.Parent = path
	for i = 0, 15 do
		local n = noise(i * 5.7, 9)
		local x = Path.LEDGE_X - 2.1 + n * 3.6
		local z = 2.5 + noise(i * 3.1, 10) * 24
		local size = 0.34 + n * 0.5
		local part = Make.part(
			ledgeLoose,
			"LooseStone" .. i,
			Vector3.new(size * 1.3, size * 0.7, size),
			CFrame.new(x, 4.0 + size * 0.25, z) * CFrame.Angles(math.rad(n * 18 - 9), math.rad(n * 60 - 30), 0),
			Make.tone(WET_ROCK, i + 1),
			Enum.Material.Rock
		)
		part.CanCollide = false
	end
	for i = 0, 11 do
		local n = noise(i * 8.3, 11)
		local part = Make.part(
			ledgeLoose,
			"BeamFall" .. i,
			Vector3.new(0.4 + n * 0.5, 0.3 + n * 0.4, 0.35 + n * 0.45),
			CFrame.new(Path.LEDGE_X - 1.4 + n * 2.6, 4.15 + n * 0.35, 16.6 + n * 1.8) * CFrame.Angles(math.rad(n * 24 - 12), math.rad(n * 50 - 25), math.rad(n * 12 - 6)),
			Make.tone(WET_ROCK, i + 2),
			Enum.Material.Rock
		)
		part.CanCollide = false
	end

	-- Fallen beam across the ledge. The solo player must drag it aside.
	local beamA = Make.box(path, "FallenBeamA", Vector3.new(12, 1.2, 1.2), Vector3.new(Path.LEDGE_X, 4.6, 17), Make.WET_OAK, Enum.Material.WoodPlanks)
	beamA.CFrame = CFrame.new(Path.LEDGE_X, 4.6, 17) * CFrame.Angles(0, 0, math.rad(6))
	beamA:SetAttribute("Surface", "WetWood")

	local beamB = Make.box(path, "FallenBeamB", Vector3.new(10, 1, 1), Vector3.new(Path.LEDGE_X + 0.5, 5.6, 18), Make.WET_OAK, Enum.Material.WoodPlanks)
	-- Beam detail: iron banding, bolt heads, a split end.
	for i = 0, 3 do
		local band = Make.part(path, "BeamBand" .. i, Vector3.new(0.34, 1.28, 1.28), CFrame.new(Path.LEDGE_X - 4.5 + i * 3.0, 4.6, 17) * CFrame.Angles(0, 0, math.rad(6)), RUST, Enum.Material.CorrodedMetal)
		band.CanCollide = false
	end
	Make.rivets(path, "BeamBolt", Vector3.new(Path.LEDGE_X - 4.2, 5.2, 17.58), Vector3.new(Path.LEDGE_X + 4.2, 5.05, 17.58), 5, 0.1, IRON_LIGHT)
	Make.wedge(path, "BeamSplit", Vector3.new(0.5, 1.1, 1.1), CFrame.new(Path.LEDGE_X + 5.9, 4.55, 16.6) * CFrame.Angles(0, 0, math.rad(6)), Make.WET_OAK, Enum.Material.WoodPlanks).CanCollide = false

	Make.prompt(beamA, {
		tag = "LiftBeam",
		action = "Drag beam",
		object = "Fallen Beam",
		hold = Config.Beam.Hold,
		distance = 8,
	})

	-- Rock wall on the inside of the ledge, so it reads as a cut path. It
	-- stops at z = 2 to leave room for the causeway at the north end.
	Make.box(path, "LedgeWall", Vector3.new(2, 12.2, 26), Vector3.new(Path.LEDGE_X + 3.4, 7.9, 15), Make.ROCK, Enum.Material.Rock)

	-- Oil lamp on the wall above the fallen beam. It reads the ledge edge and
	-- the beam without a torch.
	local ledgeLamp = Make.box(path, "LedgeLamp", Vector3.new(0.6, 1, 1), Vector3.new(Path.LEDGE_X + 2.1, 6, 20), Make.BRASS, Enum.Material.Metal)
	Make.light(ledgeLamp, "LedgeLampLight", ledgeLamp.Position, Color3.fromRGB(255, 186, 118), 28, 1.9)
	-- Bracket and shade, so the lamp is fixed to the wall and not floating.
	local lampArm = Make.part(path, "LedgeLampArm", Vector3.new(0.9, 0.14, 0.14), CFrame.new(Path.LEDGE_X + 2.3, 6.6, 20), IRON, Enum.Material.Metal)
	lampArm.CanCollide = false
	local lampPlate = Make.part(path, "LedgeLampPlate", Vector3.new(0.12, 0.7, 0.7), CFrame.new(Path.LEDGE_X + 2.66, 6.6, 20), IRON, Enum.Material.Metal)
	lampPlate.CanCollide = false
	local lampShade = Make.wedge(path, "LedgeLampShade", Vector3.new(0.75, 0.38, 0.9), CFrame.new(Path.LEDGE_X + 2.1, 6.68, 20) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(72, 68, 60), Enum.Material.Metal)
	lampShade.CanCollide = false

	-- ------------------------------------------------------------- footbridge
	-- Ten separate boards with gaps. Every part whose name starts with "Plank"
	-- is a walk surface: Index.luau makes those collidable when the span is up
	-- and leaves every other bridge part non-collidable, so the rope and the
	-- posts move with the span but never catch a player.
	local bridge = Instance.new("Model")
	bridge.Name = "Footbridge"
	bridge.Parent = path

	local plankCount = 10
	local pitch = Path.BRIDGE_SPAN / plankCount
	for i = 1, plankCount do
		local z = Path.BRIDGE_Z - Path.BRIDGE_SPAN / 2 + (i - 0.5) * pitch
		local plank = Make.part(
			bridge,
			"Plank" .. i,
			Vector3.new(8, 0.5, 1.5),
			CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, z),
			Make.tone(Make.TIMBER, i),
			Enum.Material.WoodPlanks
		)
		plank.CanCollide = false
		Make.surface(plank, "WetWood")
		if i == 5 then
			bridge.PrimaryPart = plank
		end
	end
	bridge.WorldPivot = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, Path.BRIDGE_Z)

	-- Nail heads and the stringers the boards are fixed to.
	local deckDetail = Instance.new("Folder")
	deckDetail.Name = "DeckDetail"
	deckDetail.Parent = bridge
	for i = 1, plankCount do
		local z = Path.BRIDGE_Z - Path.BRIDGE_SPAN / 2 + (i - 0.5) * pitch
		Make.rivets(deckDetail, "DeckNailA" .. i, Vector3.new(Path.BRIDGE_X - 3.3, Path.BRIDGE_UP_Y + 0.26, z), Vector3.new(Path.BRIDGE_X + 3.3, Path.BRIDGE_UP_Y + 0.26, z), 2, 0.09, Color3.fromRGB(48, 46, 44))
	end
	for _, side in ipairs({ -1, 1 }) do
		local stringer = Make.part(deckDetail, "Stringer" .. side, Vector3.new(0.38, 0.45, 19.4), CFrame.new(Path.BRIDGE_X + side * 3.0, Path.BRIDGE_UP_Y - 0.46, Path.BRIDGE_Z), Make.WET_OAK, Enum.Material.WoodPlanks)
		stringer.CanCollide = false
		local strap = Make.part(deckDetail, "EndStrap" .. side, Vector3.new(8.2, 0.16, 0.4), CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y - 0.22, Path.BRIDGE_Z + side * 9.6), RUST, Enum.Material.CorrodedMetal)
		strap.CanCollide = false
	end

	-- End posts at both ends of the span, with a cross brace and a bolt each.
	local postDetail = Instance.new("Folder")
	postDetail.Name = "Handrail"
	postDetail.Parent = bridge
	local postZ = { Path.BRIDGE_Z - 9.4, Path.BRIDGE_Z + 9.4 }
	for _, z in ipairs(postZ) do
		for _, side in ipairs({ -1, 1 }) do
			local x = Path.BRIDGE_X + side * 3.4
			local post = Make.part(postDetail, "Post" .. side .. "_" .. math.floor(z), Vector3.new(0.34, 3.1, 0.34), CFrame.new(x, 4.95, z), Make.WET_OAK, Enum.Material.WoodPlanks)
			post.CanCollide = false
			local cap = Make.part(postDetail, "PostCap" .. side .. "_" .. math.floor(z), Vector3.new(0.42, 0.12, 0.42), CFrame.new(x, 6.56, z), IRON, Enum.Material.Metal)
			cap.CanCollide = false
			Make.rivets(postDetail, "PostBolt" .. side .. "_" .. math.floor(z), Vector3.new(x, 4.35, z - 0.18), Vector3.new(x, 4.35, z + 0.18), 2, 0.09, IRON_LIGHT)
		end
		local brace = Make.part(postDetail, "PostBrace" .. math.floor(z), Vector3.new(6.9, 0.26, 0.26), CFrame.new(Path.BRIDGE_X, 5.9, z), Make.WET_OAK, Enum.Material.WoodPlanks)
		brace.CanCollide = false
	end

	-- Three rope strands a side, sagging between the end posts.
	local handX = 3.34
	local railA = Path.BRIDGE_Z - 9.4
	local railB = Path.BRIDGE_Z + 9.4
	for _, side in ipairs({ -1, 1 }) do
		local x = Path.BRIDGE_X + side * handX
		for strand = 0, 2 do
			local y = 6.36 - strand * 0.3
			local a = Vector3.new(x, y, railA)
			local b = Vector3.new(x, y, railB)
			Make.chain(postDetail, "HandRope" .. side .. "_" .. strand, a, b, 0.42 + strand * 0.04, 9, 0.058, (strand == 1) and ROPE_DARK or ROPE)
		end
		-- Rope wraps where the strands meet the posts.
		for _, z in ipairs({ railA, railB }) do
			for wrap = 0, 2 do
				local w = Make.part(postDetail, "RopeWrap" .. side .. "_" .. math.floor(z) .. "_" .. wrap, Vector3.new(0.46, 0.1, 0.46), CFrame.new(x, 5.5 + wrap * 0.34, z), ROPE, Enum.Material.Fabric)
				w.CanCollide = false
			end
		end
	end

	-- Chains from the span up to the winch gantry.
	for _, side in ipairs({ -1, 1 }) do
		local chain = Make.box(bridge, "Chain", Vector3.new(0.2, 8, 0.2), Vector3.new(Path.BRIDGE_X + side * 4, Path.BRIDGE_UP_Y + 4, Path.BRIDGE_Z), Make.IRON, Enum.Material.Metal)
		chain.CanCollide = false
	end

	-- ------------------------------------------------------------ drum winch
	local winchPost = Make.box(path, "WinchPost", Vector3.new(2, 8, 2), Vector3.new(16, 8, 31), Make.RUST, Enum.Material.CorrodedMetal)
	winchPost:SetAttribute("Surface", "Metal")

	local drum = Make.box(path, "WinchDrum", Vector3.new(3.2, 3.2, 1.2), Vector3.new(16, 8.6, 31.6), Make.IRON, Enum.Material.Metal)
	drum.CFrame = CFrame.new(16, 8.6, 31.6) * CFrame.Angles(0, math.rad(90), 0)

	local crank = Make.box(path, "WinchCrank", Vector3.new(0.4, 4, 0.4), Vector3.new(16.8, 8.6, 32.4), Make.RUST, Enum.Material.Metal)
	Make.prompt(winchPost, {
		tag = "Winch",
		action = "Turn winch",
		object = "Bridge Winch",
		hold = Config.Winch.PumpHold,
		data = { Winch = true },
	})

	-- The winch stands on a cast pad. The pad is decoration: the built winch
	-- model still sits on the rock at y = 4.
	local pad = Make.part(path, "WinchPad", Vector3.new(7.4, 0.1, 4.2), CFrame.new(16.6, 3.97, 33.3), Color3.fromRGB(74, 76, 72), Enum.Material.Concrete)
	pad.CanCollide = false
	Make.rivets(path, "WinchPadBolt", Vector3.new(13.3, 4.02, 35.15), Vector3.new(19.9, 4.02, 35.15), 6, 0.11, IRON)
	local rustRun = Make.part(path, "WinchRustRun", Vector3.new(0.5, 3.2, 0.07), CFrame.new(15.0, 6.4, 30.96), RUST_DARK, Enum.Material.CorrodedMetal)
	rustRun.CanCollide = false
	Make.part(path, "WinchGrease", Vector3.new(0.9, 0.7, 0.06), CFrame.new(16.4, 8.3, 30.98), Color3.fromRGB(36, 34, 32), Enum.Material.SmoothPlastic).CanCollide = false

	-- Document 3: the condemnation notice, nailed to the winch frame. The
	-- frame is the built DockWinch model, whose south face is at z = 31.19.
	local notice = Make.box(path, "BridgeNotice", Vector3.new(2, 2.6, 0.1), Vector3.new(16.6, 7.0, 31.13), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	Make.prompt(notice, {
		tag = "ReadDoc",
		action = "Read",
		object = "Notice",
		data = { DocId = "doc_bridge_notice" },
	})

	-- Pin on the far bank. Reachable only by someone who already crossed.
	-- The pin post stands on the apron, not in the air north of it.
	local pinPost = Make.box(path, "PinPost", Vector3.new(1.2, 6, 1.2), Vector3.new(11.5, 7, 2), Make.RUST, Enum.Material.CorrodedMetal)
	local pin = Make.box(path, "BridgePin", Vector3.new(0.6, 1.4, 0.6), Vector3.new(11.5, 10, 2), Make.IRON, Enum.Material.Metal)
	Make.prompt(pin, {
		tag = "LatchBridge",
		action = "Drop pin",
		object = "Bridge Pin",
		hold = Config.Winch.LatchHold,
		data = { Latch = true },
	})

	-- Chain from the pin post to a ground anchor, and a bolt row at the foot.
	local anchor = Make.part(path, "PinAnchor", Vector3.new(1.0, 0.5, 1.0), CFrame.new(13.4, 4.35, 2.8), IRON, Enum.Material.Metal)
	anchor.CanCollide = false
	Make.chain(path, "PinChain", Vector3.new(11.9, 8.6, 2.1), Vector3.new(13.4, 4.7, 2.8), 0.25, 6, 0.075, IRON)
	Make.rivets(path, "PinFootBolt", Vector3.new(10.86, 4.34, 1.1), Vector3.new(10.86, 4.34, 2.9), 3, 0.1, IRON_LIGHT)

	-- The sign at the split: bridge straight on, ledge to the left. The paint
	-- has weathered, but the letters are still cut into it. The blank board
	-- read as a white panel from the dock side, so it carries text now.
	local signPart = Make.box(path, "RouteSign", Vector3.new(4, 2, 0.2), Vector3.new(6, 7, 36), Make.PAINT, Enum.Material.WoodPlanks)
	-- Back face is the south face, the side the player walks up to.
	Make.display(signPart, "BRIDGE  >\nLEDGE  <", Enum.NormalId.Back, Color3.fromRGB(52, 56, 54))
	for index, bar in ipairs({
		{ Vector3.new(3.7, 0.18, 0.1), Vector3.new(0, 0.86, 0.12) },
		{ Vector3.new(3.7, 0.18, 0.1), Vector3.new(0, -0.86, 0.12) },
		{ Vector3.new(0.18, 1.6, 0.1), Vector3.new(-1.86, 0, 0.12) },
		{ Vector3.new(0.18, 1.6, 0.1), Vector3.new(1.86, 0, 0.12) },
	}) do
		local rail = Make.part(path, "SignBorder" .. index, bar[1], CFrame.new(Vector3.new(6, 7, 36) + bar[2]), Color3.fromRGB(126, 132, 124), Enum.Material.WoodPlanks)
		rail.CanCollide = false
	end
	local batten = Make.part(path, "SignBatten", Vector3.new(3.5, 0.22, 0.14), CFrame.new(6, 7, 35.86), Make.WET_OAK, Enum.Material.WoodPlanks)
	batten.CanCollide = false
	Make.rivets(path, "SignBolt", Vector3.new(5.0, 7, 35.76), Vector3.new(7.0, 7, 35.76), 2, 0.1, IRON)
	Make.wedge(path, "SignChip", Vector3.new(0.55, 0.45, 0.22), CFrame.new(6.86, 7.82, 36.0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(58, 62, 60), Enum.Material.WoodPlanks).CanCollide = false
	Make.part(path, "SignFade", Vector3.new(1.5, 0.7, 0.05), CFrame.new(5.95, 7.05, 36.11), Color3.fromRGB(138, 140, 128), Enum.Material.SmoothPlastic).CanCollide = false
	Make.box(path, "SignPost", Vector3.new(0.4, 5, 0.4), Vector3.new(6, 6.9, 36.3), Make.WET_OAK, Enum.Material.WoodPlanks)

	-- Lantern nailed to the sign post. The split is the one place where the
	-- player has to choose a road, so it is lit.
	local signLamp = Make.box(path, "SignLamp", Vector3.new(0.8, 1, 0.8), Vector3.new(6, 5.3, 36.3), Make.BRASS, Enum.Material.Metal)
	Make.light(signLamp, "SignLampLight", signLamp.Position, Color3.fromRGB(255, 188, 120), 26, 1.8)
	Make.part(path, "SignLampBracket", Vector3.new(0.14, 0.14, 0.5), CFrame.new(6, 5.9, 36.05), IRON, Enum.Material.Metal).CanCollide = false

	refs.Bridge = bridge
	refs.BridgePivotRest = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_REST_Y, Path.BRIDGE_Z)
	refs.BridgePivotUp = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, Path.BRIDGE_Z)
	refs.FallenBeamA = beamA
	refs.FallenBeamB = beamB
	refs.WinchPost = winchPost
	refs.WinchPrompt = winchPost:FindFirstChildOfClass("ProximityPrompt")
	refs.WinchDrum = drum
	refs.WinchCrank = crank
	refs.LedgeStart = Vector3.new(Path.LEDGE_X, 4, 29)
end

return Path
