--[[
	Dock.luau

	The landing. The player starts here.
	Scope: the dock, the crane, the supply crates, the boat that is the way
	back, and document 1.

	Coordinates in this project:
	  +X is east, -Z is north (towards the station), +Y is up.
	  Sea level is y = 0. The island surface is y = 4.

	Detail pass: the deck is real boards with gaps and nail heads, the pilings
	are braced with iron shoes, the shore has a broken rock rim, weed and a
	waterline stain, and the crane and the boat have their fittings. Every walk
	height is unchanged (boards are flush with the slab tops) and all new
	shore detail is non-collidable and set outside the walkable tops.
]]

local Make = require(script.Parent.Make)
local Doors = require(script.Parent.Doors)

local Dock = {}

local IRON = Make.IRON
local RUST = Make.RUST
local OAK = Make.OAK
local WET = Make.WET_OAK
local BRASS = Make.BRASS
local ROCK = Make.ROCK
local PAINT = Make.PAINT

local METAL = Enum.Material.Metal
local CORRODED = Enum.Material.CorrodedMetal
local TIMBER = Enum.Material.WoodPlanks
local SLATE = Enum.Material.Slate
local ROCKMAT = Enum.Material.Rock
local SMOOTH = Enum.Material.SmoothPlastic
local FABRIC = Enum.Material.Fabric
local GLASS = Enum.Material.Glass
local CONCRETE = Enum.Material.Concrete
local GROUND = Enum.Material.Ground
local WATER = Enum.Material.Water

local NAIL = Color3.fromRGB(58, 56, 54)
local SALT = Color3.fromRGB(150, 152, 142)
local WEED = Color3.fromRGB(38, 58, 44)
local WETDARK = Color3.fromRGB(34, 38, 38)
local GRIME = Color3.fromRGB(52, 48, 42)

local function noCollide(part)
	if part then
		part.CanCollide = false
	end
	return part
end

--- A ball, the cheap way to make a rounded stone.
local function ball(parent, name, radius, position, color, material)
	local part = Make.box(parent, name, Vector3.new(radius * 2, radius * 2, radius * 2), position, color, material)
	part.Shape = Enum.PartType.Ball
	part.CanCollide = false
	return part
end

--- A cast mooring bollard: base plate, waisted body, cap and four bolts.
--- `position` is on the deck, at the foot of the bollard.
local function bollard(parent, name, position)
	noCollide(Make.box(parent, name .. "Plate", Vector3.new(1.25, 0.14, 1.25), position + Vector3.new(0, 0.07, 0), IRON, CORRODED))
	local body = noCollide(Make.box(parent, name .. "Body", Vector3.new(0.95, 0.34, 0.34), position + Vector3.new(0, 0.55, 0), IRON, METAL))
	body.Shape = Enum.PartType.Cylinder
	body.CFrame = CFrame.new(position + Vector3.new(0, 0.55, 0)) * CFrame.Angles(0, 0, math.rad(90))
	local waist = noCollide(Make.box(parent, name .. "Waist", Vector3.new(0.34, 0.5, 0.5), position + Vector3.new(0, 0.36, 0), IRON, METAL))
	waist.Shape = Enum.PartType.Cylinder
	waist.CFrame = CFrame.new(position + Vector3.new(0, 0.36, 0)) * CFrame.Angles(0, 0, math.rad(90))
	local cap = noCollide(Make.box(parent, name .. "Cap", Vector3.new(0.22, 0.62, 0.62), position + Vector3.new(0, 0.99, 0), IRON, METAL))
	cap.Shape = Enum.PartType.Cylinder
	cap.CFrame = CFrame.new(position + Vector3.new(0, 0.99, 0)) * CFrame.Angles(0, 0, math.rad(90))
	for i = 1, 4 do
		local a = math.rad(45 + (i - 1) * 90)
		local bolt = noCollide(Make.box(parent, name .. "Bolt" .. i, Vector3.new(0.16, 0.16, 0.16), position + Vector3.new(math.cos(a) * 0.46, 0.17, math.sin(a) * 0.46), Color3.fromRGB(116, 112, 104), METAL))
		bolt.Shape = Enum.PartType.Ball
	end
end

--- A rocky lip along one edge of the island rock.
local function rockRim(parent, name, a, b, normal, count, seed)
	for i = 1, count do
		local t = (i - 0.5) / count
		local p = a:Lerp(b, t)
		local wob = math.sin(i * 2.7 + seed)
		local size = Vector3.new(
			1.5 + 1.0 * math.abs(math.sin(i * 1.31 + seed)),
			1.0 + 0.8 * math.abs(math.cos(i * 0.93 + seed)),
			1.1 + 0.7 * math.abs(math.sin(i * 0.71 + seed))
		)
		local out = 0.45 + 0.55 * math.abs(math.cos(i * 1.7 + seed))
		local pos = p + normal * out + Vector3.new(0, 4.02 - size.Y / 2 + wob * 0.14, 0)
		local cf = CFrame.new(pos) * CFrame.Angles(math.rad(wob * 11), math.rad((i * 47) % 360), math.rad(wob * 8))
		local block = Make.part(parent, name .. i, size, cf, Make.tone(Make.STONE, i + seed), i % 2 == 0 and SLATE or ROCKMAT)
		block.CanCollide = false
		if i % 3 == 0 then
			local wedge = Make.wedge(parent, name .. "Cap" .. i, Vector3.new(size.X * 0.8, size.Y * 0.5, size.Z * 0.8), cf * CFrame.new(0, size.Y * 0.5, 0) * CFrame.Angles(0, 0, math.rad(180)), Make.tone(Make.STONE, i + seed + 1), ROCKMAT)
			wedge.CanCollide = false
		end
		-- weed and a waterline stain at the foot of the block
		if i % 2 == 1 then
			local weed = noCollide(Make.box(parent, name .. "Weed" .. i, Vector3.new(size.X * 0.9, 0.5, 0.1), pos + normal * (size.Z * 0.5) + Vector3.new(0, -3.1, 0), WEED, SMOOTH))
			weed.CFrame = weed.CFrame * CFrame.Angles(0, math.rad((i * 31) % 360), math.rad(6))
		end
		if i % 4 == 2 then
			local stain = noCollide(Make.box(parent, name .. "Stain" .. i, Vector3.new(size.X * 0.95, 0.9, 0.08), pos + normal * (size.Z * 0.5) + Vector3.new(0, -2.7, 0), WETDARK, SMOOTH))
			stain.CFrame = stain.CFrame * CFrame.Angles(0, math.rad((i * 53) % 360), 0)
		end
	end
end

function Dock.build(root, refs)
	local dock = Instance.new("Folder")
	dock.Name = "Dock"
	dock.Parent = root

	-- ------------------------------------------------------------------ sea
	local sea = Make.box(dock, "Sea", Vector3.new(900, 1, 900), Vector3.new(0, 0, 0), Color3.fromRGB(19, 31, 37), WATER)
	sea.CanCollide = false
	sea.Transparency = 0.15
	Make.surface(sea, "Water")

	-- --------------------------------------------------------------- island
	-- The rock under the landing, cut into four blocks so the boathouse has
	-- its own floor slab instead of a slab buried in rock.
	-- The boathouse footprint is x -30..-2, z 31..53.
	local rockPieces = {
		{ name = "LandingRockSouth", size = Vector3.new(86, 24, 15), position = Vector3.new(0, -8, 60.5) },
		{ name = "LandingRockNorth", size = Vector3.new(86, 24, 3), position = Vector3.new(0, -8, 29.5) },
		{ name = "LandingRockEast", size = Vector3.new(45, 24, 22), position = Vector3.new(20.5, -8, 42) },
		{ name = "LandingRockWest", size = Vector3.new(13, 24, 22), position = Vector3.new(-36.5, -8, 42) },
	}
	for _, piece in ipairs(rockPieces) do
		local slab = Make.box(dock, piece.name, piece.size, piece.position, ROCK, SLATE)
		Make.surface(slab, "Gravel")
	end

	-- The rock is not a straight cut. A broken lip of blocks and wedges runs
	-- along the seaward edges, with weed and a waterline stain at the water.
	local shore = Instance.new("Folder")
	shore.Name = "Shore"
	shore.Parent = dock

	rockRim(shore, "RimSouthWest", Vector3.new(-39, 4.0, 68.6), Vector3.new(-25, 4.0, 68.6), Vector3.new(0, 0, 1), 7, 1)
	rockRim(shore, "RimSouthEast", Vector3.new(17.5, 4.0, 68.6), Vector3.new(41, 4.0, 68.6), Vector3.new(0, 0, 1), 10, 4)
	rockRim(shore, "RimEast", Vector3.new(43.4, 4.0, 32), Vector3.new(43.4, 4.0, 52), Vector3.new(1, 0, 0), 8, 7)
	rockRim(shore, "RimWest", Vector3.new(-43.4, 4.0, 32), Vector3.new(-43.4, 4.0, 52), Vector3.new(-1, 0, 0), 8, 11)

	-- Boulders in the surf, below the walkable top so nothing is blocked.
	local boulders = {
		{ Vector3.new(43.8, 2.3, 57), 1.7 },
		{ Vector3.new(-44.4, 2.2, 62), 1.5 },
		{ Vector3.new(22.5, 2.4, 67.4), 1.6 },
		{ Vector3.new(-30, 2.5, 67.2), 1.3 },
		{ Vector3.new(38, 2.0, 30.5), 1.8 },
		{ Vector3.new(-40.5, 2.1, 34), 1.4 },
	}
	for i, entry in ipairs(boulders) do
		ball(shore, "Boulder" .. i, entry[2], entry[1], Make.tone(Make.STONE, i + 2), i % 2 == 0 and SLATE or ROCKMAT)
		-- a second, smaller stone wedged against the first
		ball(shore, "BoulderChip" .. i, entry[2] * 0.45, entry[1] + Vector3.new(entry[2] * 0.9, -0.4, entry[2] * 0.5), Make.tone(Make.STONE, i + 3), ROCKMAT)
		-- weed line on the stone
		local skirt = noCollide(Make.box(shore, "BoulderWeed" .. i, Vector3.new(entry[2] * 2.1, 0.4, entry[2] * 2.1), entry[1] + Vector3.new(0, -entry[2] * 0.45, 0), WEED, SMOOTH))
		skirt.Shape = Enum.PartType.Cylinder
		skirt.CFrame = CFrame.new(entry[1] + Vector3.new(0, -entry[2] * 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90))
	end

	-- Weed fronds in the wash: flat patches plus a few hanging strands.
	for i = 1, 10 do
		local x = -40 + i * 8.2
		local z = 68.9 + (i % 2) * 0.7
		local patch = noCollide(Make.box(shore, "WeedPatch" .. i, Vector3.new(1.6 + (i % 3) * 0.7, 0.12, 1.1), Vector3.new(x, 0.62, z), Make.tone({ WEED, Color3.fromRGB(46, 66, 50), Color3.fromRGB(32, 52, 40) }, i), SMOOTH))
		patch.CFrame = patch.CFrame * CFrame.Angles(math.rad(4 * (i % 3)), math.rad(i * 23), 0)
		local frond = Make.pipe(shore, "WeedFrond" .. i, Vector3.new(x + 0.4, 0.95, z), Vector3.new(x + 1.1, 0.2, z + 0.4), 0.09, WEED, SMOOTH)
		noCollide(frond)
	end

	-- Waterline stain band on the seaward faces: wet, dark, salt bleached.
	-- The four slabs have their faces at z = 68 and x = ±43, so the bands sit
	-- 0.04 stud proud of the rock and read under the broken rim above them.
	local stains = {
		{ Vector3.new(6, 0.95, 68.04), Vector3.new(30, 0.9, 0.1) },
		{ Vector3.new(-30, 0.95, 68.04), Vector3.new(18, 0.9, 0.1) },
		{ Vector3.new(43.04, 0.95, 44), Vector3.new(0.1, 0.9, 20) },
		{ Vector3.new(-43.04, 0.95, 44), Vector3.new(0.1, 0.9, 20) },
	}
	for i, entry in ipairs(stains) do
		local band = noCollide(Make.box(shore, "WaterStain" .. i, entry[2], entry[1], WETDARK, SMOOTH))
		local bleach = noCollide(Make.box(shore, "SaltBleach" .. i, Vector3.new(entry[2].X * 0.98, 0.22, entry[2].Z * 0.98), entry[1] + Vector3.new(0, 0.62, 0), Color3.fromRGB(96, 100, 94), SMOOTH))
		bleach.CFrame = band.CFrame
	end

	-- Wet gravel beach between the dock and the boathouse.
	local beach = Make.box(dock, "Beach", Vector3.new(40, 0.4, 14), Vector3.new(-4, 4.2, 62), Color3.fromRGB(48, 52, 54), GROUND)
	Make.surface(beach, "Gravel")

	-- Stones and weed scattered on the beach, all flush or below its top.
	for i = 1, 9 do
		local x = -22 + (i % 5) * 8.4
		local z = 56.5 + ((i * 3) % 5) * 2.2
		ball(dock, "BeachStone" .. i, 0.34 + (i % 3) * 0.12, Vector3.new(x, 4.36, z), Make.tone(Make.STONE, i), ROCKMAT)
	end

	-- ---------------------------------------------------------------- boardwalk
	local deck = Make.box(dock, "Boardwalk", Vector3.new(14, 1, 26), Vector3.new(0, 3.5, 80), WET, TIMBER)
	Make.surface(deck, "WetWood")

	-- Real boards on the deck. The slab stays as the structure and the walk
	-- surface, and every board top is flush with it at y = 4.0, so the gaps
	-- read as dark seams and no walk height changes.
	Make.planks(dock, "DeckBoard", Vector3.new(0, 3.5, 80), Vector3.new(13.7, 1, 26), 27, "X", Make.TIMBER, { thickness = 0.22, gap = 0.13 })

	-- Kerb board along both edges, flush with the deck.
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(dock, "DeckKerb" .. i, Vector3.new(0.34, 0.22, 26), Vector3.new(side * 6.83, 3.89, 80), WET, TIMBER))
		-- fascia board down the edge of the deck, so it does not end in a slab
		noCollide(Make.box(dock, "DeckFascia" .. i, Vector3.new(0.18, 0.9, 26), Vector3.new(side * 7.02, 3.5, 80), WET, TIMBER))
	end

	-- Joists under the deck, so the boards are carried and not floating.
	for i = 0, 6 do
		noCollide(Make.box(dock, "DeckJoist" .. i, Vector3.new(14.2, 0.42, 0.32), Vector3.new(0, 2.79, 68.4 + i * 4), WET, TIMBER))
	end
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(dock, "DeckLedger" .. i, Vector3.new(0.28, 0.34, 25), Vector3.new(side * 6.4, 2.75, 80), WET, TIMBER))
	end

	-- A worn patch where every boot lands, and a loose board leaning on the
	-- rail instead of lying under foot.
	local worn = noCollide(Make.box(dock, "DeckWorn", Vector3.new(3.2, 0.05, 2.2), Vector3.new(0.4, 3.99, 86.5), Color3.fromRGB(112, 100, 82), TIMBER))
	worn.CFrame = worn.CFrame * CFrame.Angles(0, math.rad(7), 0)
	local loose = noCollide(Make.box(dock, "LoosePlank", Vector3.new(0.62, 2.4, 0.14), Vector3.new(-6.34, 5.2, 82.5), Make.tone(Make.TIMBER, 2), TIMBER))
	loose.CFrame = loose.CFrame * CFrame.Angles(math.rad(7), 0, math.rad(-13))

	-- ------------------------------------------------- the way to the boathouse
	-- Third play test: a player walked off this deck with W held and stopped on
	-- the boathouse wall. The house now has a south doorway on that walk line,
	-- and these two low kerbs are the signpost to it. They are 0.3 studs wide
	-- and stand 0.28 studs proud of the boards, which a character steps over
	-- without slowing, so they guide a player and can never catch one.
	for i, side in ipairs({ -1, 1 }) do
		local kerb = Make.box(dock, "DeckGuideKerb" .. i, Vector3.new(0.3, 0.3, 16), Vector3.new(side * 4.5, 4.14, 76), Color3.fromRGB(96, 82, 62), TIMBER)
		Make.surface(kerb, "WetWood")
	end
	-- The two kerbs on the beach funnel the same walk into the south doorway,
	-- whose opening is 11.5 studs between them and 13.5 studs wide overall.
	for i, x in ipairs({ -4.6, -16.2 }) do
		local kerb = Make.box(dock, "BeachGuideKerb" .. i, Vector3.new(0.3, 0.3, 11), Vector3.new(x, 4.54, 60.5), Color3.fromRGB(96, 82, 62), TIMBER)
		Make.surface(kerb, "WetWood")
	end
	-- The boat door itself, so the opening reads as a door and not a missing
	-- wall: a raised sill plate flush with the floor, worn in the middle.
	noCollide(Make.box(dock, "BoatDoorSill", Vector3.new(13.9, 0.1, 1.3), Vector3.new(-10.25, 3.97, 52.5), WET, TIMBER))

	-- Pilings under the deck. The rock ends at z = 68, so the deck need feet.
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			Make.box(dock, "DeckPiling", Vector3.new(0.8, 3, 0.8), Vector3.new(side * 5.5, 1.5, 70 + i * 7), WET, TIMBER)
		end
	end

	-- Corner piles, then a shoe, a bolt row and a salt line on every pile.
	local pileZ = { 67.4, 70, 77, 84, 91, 92.6 }
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 5.5
		for i, z in ipairs(pileZ) do
			if i == 1 or i == #pileZ then
				noCollide(Make.box(dock, "CornerPiling" .. side .. i, Vector3.new(0.8, 3.1, 0.8), Vector3.new(x, 1.55, z), WET, TIMBER))
			end
			-- rusted iron shoe at the waterline
			noCollide(Make.box(dock, "PilingShoe" .. side .. i, Vector3.new(0.94, 0.38, 0.94), Vector3.new(x, 0.72, z), RUST, CORRODED))
			noCollide(Make.box(dock, "PilingShoeCap" .. side .. i, Vector3.new(1.0, 0.08, 1.0), Vector3.new(x, 0.93, z), Make.tone(Make.RUST_TONES, 3), CORRODED))
			-- salt bloom above the water, grime below the deck
			noCollide(Make.box(dock, "PilingSalt" .. side .. i, Vector3.new(0.1, 0.7, 0.7), Vector3.new(x + side * 0.42, 1.55, z), SALT, SMOOTH))
			noCollide(Make.box(dock, "PilingGrime" .. side .. i, Vector3.new(0.84, 0.3, 0.84), Vector3.new(x, 2.66, z), GRIME, SMOOTH))
			Make.rivets(dock, "PilingBolt" .. side .. i, Vector3.new(x - 0.41, 2.55, z), Vector3.new(x + 0.41, 2.55, z), 3, 0.07, Color3.fromRGB(112, 108, 100))
		end
		-- X bracing between neighbouring piles
		for i = 1, #pileZ - 1 do
			local z0, z1 = pileZ[i], pileZ[i + 1]
			noCollide(Make.span(dock, "PilingBrace" .. side .. i .. "A", Vector3.new(x, 0.95, z0), Vector3.new(x, 2.85, z1), 0.16, 0.3, Make.tone(Make.RUST_TONES, i), CORRODED))
			noCollide(Make.span(dock, "PilingBrace" .. side .. i .. "B", Vector3.new(x, 2.85, z0), Vector3.new(x, 0.95, z1), 0.16, 0.3, Make.tone(Make.RUST_TONES, i + 1), CORRODED))
		end
	end

	-- Rails along both sides. Kept low so the sea stays visible.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 6.6
		Make.box(dock, "Rail", Vector3.new(0.3, 0.3, 24), Vector3.new(x, 6.2, 80), RUST, METAL)
		for i = 0, 6 do
			Make.box(dock, "RailPost", Vector3.new(0.3, 2.2, 0.3), Vector3.new(x, 5.1, 68 + i * 4), RUST, METAL)
		end
		-- cap rail, a bolt at every post joint and a slack lower wire
		noCollide(Make.box(dock, "RailCap" .. side, Vector3.new(0.46, 0.12, 24), Vector3.new(x, 6.41, 80), Color3.fromRGB(96, 88, 78), CORRODED))
		for i = 0, 6 do
			local z = 68 + i * 4
			Make.rivets(dock, "RailBolt" .. side .. i, Vector3.new(x, 6.2, z), Vector3.new(x, 6.2, z), 1, 0.09, Color3.fromRGB(120, 112, 100))
			noCollide(Make.box(dock, "RailFoot" .. side .. i, Vector3.new(0.44, 0.12, 0.44), Vector3.new(x, 4.06, z), IRON, METAL))
		end
		for i = 0, 5 do
			local z0, z1 = 68 + i * 4, 72 + i * 4
			Make.chain(dock, "RailWire" .. side .. i, Vector3.new(x, 5.55, z0), Vector3.new(x, 5.55, z1), 0.2, 4, 0.05, Color3.fromRGB(66, 64, 58))
		end
	end

	-- Bitter little dock lamp. The only warm light at the landing.
	local lampPost = Make.box(dock, "LampPost", Vector3.new(0.5, 8, 0.5), Vector3.new(-6, 8, 74), IRON, METAL)
	local lampHead = Make.box(dock, "LampHead", Vector3.new(1.2, 0.5, 1.2), Vector3.new(-6, 12.2, 74), BRASS, METAL)
	Make.light(lampHead, "DockLamp", lampHead.Position, Color3.fromRGB(255, 190, 120), 44, 2.5)

	-- Lamp bracket, shade and a rust streak under the head.
	noCollide(Make.box(dock, "LampBase", Vector3.new(0.9, 0.26, 0.9), Vector3.new(-6, 4.13, 74), IRON, CORRODED))
	noCollide(Make.box(dock, "LampBracket", Vector3.new(0.24, 0.24, 0.9), Vector3.new(-6, 11.85, 74.4), IRON, METAL))
	noCollide(Make.box(dock, "LampShade", Vector3.new(1.5, 0.16, 1.5), Vector3.new(-6, 12.5, 74), Color3.fromRGB(72, 64, 52), CORRODED))
	noCollide(Make.box(dock, "LampStreak", Vector3.new(0.12, 2.4, 0.1), Vector3.new(-6.22, 10.5, 74), Make.tone(Make.RUST_TONES, 1), CORRODED))

	-- ----------------------------------------------------------------- crane
	local crane = Instance.new("Folder")
	crane.Name = "Crane"
	crane.Parent = dock

	-- Stone apron east of the deck. The crane and the crates stand on it
	-- instead of in the air over the sea.
	local cranePlatform = Make.box(dock, "CranePlatform", Vector3.new(10, 1, 16), Vector3.new(12, 3.5, 76), ROCK, CONCRETE)
	Make.surface(cranePlatform, "Gravel")
	for _, z in ipairs({ 70, 77, 84 }) do
		Make.box(dock, "CranePiling", Vector3.new(0.8, 3, 0.8), Vector3.new(16, 1.5, z), WET, TIMBER)
	end

	local post = Make.box(crane, "CranePost", Vector3.new(2, 13, 2), Vector3.new(9, 10.5, 76), RUST, CORRODED)
	post:SetAttribute("Surface", "Metal")
	Make.box(crane, "CraneFoot", Vector3.new(4, 0.6, 4), Vector3.new(9, 4.3, 76), IRON, METAL)
	Make.box(crane, "CraneJib", Vector3.new(2, 0.8, 9), Vector3.new(9, 16.4, 72.5), RUST, CORRODED)
	Make.box(crane, "CraneCable", Vector3.new(0.15, 7, 0.15), Vector3.new(9, 12.8, 69), IRON, METAL)
	Make.box(crane, "CraneHook", Vector3.new(0.8, 0.8, 0.8), Vector3.new(9, 9.2, 69), RUST, METAL)

	-- Bolted base plate with gussets, a rivet row up the post, and a jib end.
	noCollide(Make.box(crane, "CraneBasePlate", Vector3.new(4.6, 0.16, 4.6), Vector3.new(9, 4.08, 76), IRON, CORRODED))
	for i = 1, 4 do
		local x = 9 + ((i % 2 == 0) and 1.05 or -1.05)
		local z = 76 + ((i < 3) and 1.05 or -1.05)
		noCollide(Make.box(crane, "CraneGusset" .. i, Vector3.new(0.7, 0.12, 0.7), Vector3.new(x, 4.6, z), IRON, METAL))
		Make.rivets(crane, "CraneFootBolt" .. i, Vector3.new(x, 4.68, z), Vector3.new(x, 4.68, z), 1, 0.1, Color3.fromRGB(122, 118, 108))
	end
	for i = 1, 7 do
		local y = 5.0 + i * 1.5
		Make.rivets(crane, "CranePostBoltW" .. i, Vector3.new(7.99, y, 75), Vector3.new(7.99, y, 77), 1, 0.09, Color3.fromRGB(122, 118, 108))
		Make.rivets(crane, "CranePostBoltE" .. i, Vector3.new(10.01, y, 75), Vector3.new(10.01, y, 77), 1, 0.09, Color3.fromRGB(122, 118, 108))
	end
	noCollide(Make.box(crane, "CraneJibCap", Vector3.new(2.2, 0.9, 0.18), Vector3.new(9, 16.4, 68.06), IRON, CORRODED))
	noCollide(Make.box(crane, "CraneJibBracket", Vector3.new(2.3, 0.3, 0.5), Vector3.new(9, 15.9, 69.0), IRON, METAL))
	-- sheave block and hook gear at the jib tip
	local sheave = noCollide(Make.box(crane, "CraneSheave", Vector3.new(0.3, 0.9, 0.9), Vector3.new(9, 15.9, 68.35), IRON, METAL))
	sheave.Shape = Enum.PartType.Cylinder
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(crane, "CraneSheaveCheek" .. i, Vector3.new(0.08, 0.95, 0.8), Vector3.new(9 + side * 0.16, 15.9, 68.35), Color3.fromRGB(78, 68, 56), CORRODED))
	end
	-- the cable is three thin strands, so it reads as wire and not a rod
	for i, dx in ipairs({ -0.05, 0.05 }) do
		local strand = Make.pipe(crane, "CraneStrand" .. i, Vector3.new(9 + dx, 16.0, 69), Vector3.new(9 + dx, 9.3, 69), 0.045, Color3.fromRGB(88, 86, 78), METAL)
		noCollide(strand)
	end
	noCollide(Make.box(crane, "CraneShackle", Vector3.new(0.5, 0.34, 0.34), Vector3.new(9, 9.65, 69), IRON, METAL))
	local hookBend = noCollide(Make.box(crane, "CraneHookBend", Vector3.new(0.3, 0.3, 0.7), Vector3.new(9, 8.85, 69.2), RUST, CORRODED))
	hookBend.CFrame = hookBend.CFrame * CFrame.Angles(0, math.rad(20), 0)

	-- Document 1: the salvage company's note, nailed to the crane post.
	-- Turned to lie flat against the post's west face at x = 8.
	local notice = Make.box(crane, "DispatchNotice", Vector3.new(2.2, 3, 0.1), Vector3.new(7.9, 10, 76), Color3.fromRGB(206, 199, 178), SMOOTH)
	notice.CFrame = CFrame.new(7.9, 10, 76) * CFrame.Angles(0, math.rad(90), 0)
	-- The board is not blank. The stencil faces west, over the deck, so it
	-- reads from the walk in and not only from the prompt.
	Make.display(notice, "HALVARD\nSALVAGE\n\nLANDING 9", Enum.NormalId.Front, Color3.fromRGB(54, 52, 46))
	Make.prompt(notice, {
		tag = "ReadDoc",
		action = "Read",
		object = "Dispatch",
		hold = 0,
		data = { DocId = "doc_landing_notice" },
	})

	-- ---------------------------------------------------------------- crates
	-- The three diesel crates are the built WoodenCrate model now, placed by
	-- World/Models.luau at (13.3, 4.0, 81), (13.6, 4.0, 76) and
	-- (13.9, 4.0, 71). No plain box is built here, so they are not doubled.

	-- A spare cleat and a coil of line on the apron, for the working dock look.
	noCollide(Make.box(dock, "ApronCleat", Vector3.new(0.9, 0.22, 0.3), Vector3.new(10.2, 4.15, 82.4), IRON, METAL))
	for i = 1, 3 do
		local coil = noCollide(Make.pipe(dock, "ApronLine" .. i, Vector3.new(11.0, 4.1 + i * 0.14, 82.2), Vector3.new(11.9, 4.1 + i * 0.14, 82.9), 0.11, Color3.fromRGB(120, 106, 84), FABRIC))
		coil.CFrame = coil.CFrame * CFrame.Angles(0, math.rad(30 * i), 0)
	end

	-- ------------------------------------------------------------------ boat
	-- Behind the player at spawn. It is the way back, and it never leaves.
	local boat = Instance.new("Folder")
	boat.Name = "Boat"
	boat.Parent = dock

	-- Hull starts at z = 97 so it is clear of the deck, which ends at z = 93.
	local hull = Make.box(boat, "Hull", Vector3.new(12, 4.5, 26), Vector3.new(0, 2.4, 110), Color3.fromRGB(64, 66, 62), TIMBER)
	hull:SetAttribute("Surface", "WetWood")
	Make.box(boat, "HullStripe", Vector3.new(12.2, 1, 4), Vector3.new(0, 4.2, 110), Color3.fromRGB(122, 108, 68), SMOOTH)
	Make.box(boat, "Cabin", Vector3.new(8, 5, 9), Vector3.new(0, 7, 106), Color3.fromRGB(88, 92, 84), TIMBER)
	Make.box(boat, "CabinWindow", Vector3.new(6.4, 1.6, 0.2), Vector3.new(0, 8, 101.6), Color3.fromRGB(24, 30, 32), GLASS)
	Make.box(boat, "Mast", Vector3.new(0.4, 14, 0.4), Vector3.new(0, 11.5, 114), IRON, METAL)
	local boatLamp = Make.box(boat, "BoatLamp", Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 18.9, 114), BRASS, METAL)
	Make.light(boatLamp, "BoatLampLight", boatLamp.Position, Color3.fromRGB(255, 176, 110), 30, 1.8)

	-- Hull fittings: frames, a gunwale cap, a rubbing strake and a fender.
	for i = 0, 5 do
		noCollide(Make.box(boat, "HullRib" .. i, Vector3.new(11.3, 0.4, 0.34), Vector3.new(0, 4.1, 99.5 + i * 4.2), WET, TIMBER))
	end
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(boat, "Gunwale" .. i, Vector3.new(0.5, 0.26, 26), Vector3.new(side * 5.85, 4.75, 110), Make.tone(Make.TIMBER, 3), TIMBER))
		noCollide(Make.box(boat, "RubbingStrake" .. i, Vector3.new(0.22, 0.5, 25), Vector3.new(side * 6.12, 3.9, 110), Color3.fromRGB(58, 50, 40), SMOOTH))
		noCollide(Make.box(boat, "BoatBollard" .. i, Vector3.new(0.3, 0.5, 0.3), Vector3.new(side * 4.6, 5.1, 104.5), IRON, METAL))
	end
	local boatTyre = noCollide(Make.box(boat, "BoatFender", Vector3.new(0.5, 1.5, 1.5), Vector3.new(-6.3, 2.9, 106), Color3.fromRGB(44, 44, 42), SMOOTH))
	boatTyre.Shape = Enum.PartType.Cylinder

	-- Cabin window frame and mullions. The glass sits in the frame.
	noCollide(Make.box(boat, "CabinWinTop", Vector3.new(6.9, 0.22, 0.34), Vector3.new(0, 8.9, 101.5), WET, TIMBER))
	noCollide(Make.box(boat, "CabinWinSill", Vector3.new(6.9, 0.3, 0.5), Vector3.new(0, 7.15, 101.5), WET, TIMBER))
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(boat, "CabinWinJamb" .. i, Vector3.new(0.28, 1.9, 0.34), Vector3.new(side * 3.3, 8.05, 101.5), WET, TIMBER))
	end
	for i = -1, 1 do
		noCollide(Make.box(boat, "CabinWinMullion" .. i, Vector3.new(0.16, 1.6, 0.28), Vector3.new(i * 1.6, 8.05, 101.45), WET, TIMBER))
	end

	-- Bollard at the deck end, and the mooring line from it to the boat.
	Make.box(dock, "Bollard", Vector3.new(0.8, 1.2, 0.8), Vector3.new(5, 4.6, 92), IRON, METAL)
	local rope = Make.box(dock, "MooringLine", Vector3.new(0.2, 0.2, 12), Vector3.new(5, 4.6, 97), Color3.fromRGB(58, 50, 40), FABRIC)
	rope.CanCollide = false

	-- Two more bollards, a slack line to the boat, a fender and a ladder.
	bollard(dock, "MooringBollardW1", Vector3.new(-5.7, 4.0, 91))
	bollard(dock, "MooringBollardW2", Vector3.new(-5.7, 4.0, 84.5))
	bollard(dock, "MooringBollardE", Vector3.new(5.8, 4.0, 87.5))

	for i = 1, 9 do
		local t = (i - 1) / 8
		local a = Vector3.new(5, 4.85, 92.4)
		local b = Vector3.new(5.6, 3.6, 103.5)
		local p = a:Lerp(b, t)
		p = p - Vector3.new(0, 1.1 * 4 * t * (1 - t), 0)
		local q = a:Lerp(b, t + 0.13)
		q = q - Vector3.new(0, 1.1 * 4 * (t + 0.13) * (1 - t - 0.13), 0)
		local seg = Make.pipe(dock, "MooringSag" .. i, p, q, 0.1, Color3.fromRGB(58, 50, 40), FABRIC)
		noCollide(seg)
	end
	-- fender tyre on the seaward face, hung from the rail
	for i = 1, 12 do
		local a = math.rad((i - 0.5) * 30)
		local pos = Vector3.new(-7.35, 3.15 + 0.55 * math.cos(a), 86 + 0.55 * math.sin(a))
		local tangent = Vector3.new(0, -math.sin(a), math.cos(a)) * 0.17
		noCollide(Make.pipe(dock, "FenderTyre" .. i, pos - tangent, pos + tangent, 0.17, Color3.fromRGB(44, 44, 42), SMOOTH))
	end
	Make.chain(dock, "FenderChain", Vector3.new(-6.85, 4.0, 86), Vector3.new(-7.25, 3.7, 86), 0.06, 3, 0.06, Color3.fromRGB(72, 68, 60))

	-- A ladder down to the water on the west face.
	for i, z in ipairs({ 70.6, 75.4 }) do
		noCollide(Make.box(dock, "LadderStringer" .. i, Vector3.new(0.22, 3.4, 0.22), Vector3.new(-7.45, 1.9, z), IRON, CORRODED))
		noCollide(Make.span(dock, "LadderBracket" .. i, Vector3.new(-6.9, 4.0, z), Vector3.new(-7.45, 3.72, z), 0.18, 0.26, IRON, METAL))
		noCollide(Make.box(dock, "LadderBolt" .. i, Vector3.new(0.34, 0.14, 0.34), Vector3.new(-6.95, 4.02, z), IRON, METAL))
	end
	for i = 0, 8 do
		local y = 0.55 + i * 0.36
		noCollide(Make.pipe(dock, "LadderRung" .. i, Vector3.new(-7.45, y, 70.6), Vector3.new(-7.45, y, 75.4), 0.09, IRON, CORRODED))
	end

	-- A broken fence on the rock north-east of the beach, off the route.
	local fence = Instance.new("Folder")
	fence.Name = "BrokenFence"
	fence.Parent = dock
	local fenceX = { 18.5, 20.4, 22.2, 24.0, 25.7, 27.2 }
	for i, x in ipairs(fenceX) do
		local lean = (i - 3.5) * 3
		local z = 59.5 + (i % 2) * 1.4
		local height = (i == 5) and 1.1 or 2.6
		local post = noCollide(Make.box(fence, "FencePost" .. i, Vector3.new(0.22, height, 0.22), Vector3.new(x, 4.0 + height / 2, z), Color3.fromRGB(78, 70, 58), TIMBER))
		post.CFrame = CFrame.new(post.Position) * CFrame.Angles(0, math.rad(lean * 2), math.rad(lean))
		noCollide(Make.box(fence, "FencePostCap" .. i, Vector3.new(0.3, 0.12, 0.3), Vector3.new(x, 4.0 + height, z), Color3.fromRGB(62, 56, 46), TIMBER))
		Make.rivets(fence, "FenceNail" .. i, Vector3.new(x, 4.0 + height * 0.8, z - 0.13), Vector3.new(x, 4.0 + height * 0.8, z - 0.13), 1, 0.07, NAIL)
	end
	-- two rails, one snapped and hanging from a single post
	noCollide(Make.span(fence, "FenceRailA", Vector3.new(18.5, 5.6, 59.7), Vector3.new(22.2, 5.9, 60.1), 0.16, 0.3, Color3.fromRGB(86, 78, 64), TIMBER))
	noCollide(Make.span(fence, "FenceRailB", Vector3.new(22.6, 5.7, 60.4), Vector3.new(24.0, 4.6, 60.9), 0.16, 0.3, Color3.fromRGB(70, 62, 52), TIMBER))
	noCollide(Make.box(fence, "FenceSnappedPost", Vector3.new(0.2, 0.7, 0.2), Vector3.new(23.3, 4.2, 60.6), Color3.fromRGB(70, 62, 52), TIMBER))

	-- A sliding gate in the fence gap. It runs in a frame of two posts and a
	-- head, and it slides along them: no hinge, no swing, nothing in the walk.
	-- It shuts a gap in a decoration fence on the off-route rock, so it never
	-- stands between a player and anything the chapter needs.
	local gatePostA = Make.box(fence, "GatePostA", Vector3.new(0.26, 3.4, 0.26), Vector3.new(23.6, 5.7, 60.35), Make.IRON, CORRODED)
	Make.box(fence, "GatePostB", Vector3.new(0.26, 3.4, 0.26), Vector3.new(26.2, 5.7, 60.35), Make.IRON, CORRODED)
	noCollide(Make.box(fence, "GateHead", Vector3.new(2.9, 0.22, 0.22), Vector3.new(24.9, 7.3, 60.35), Make.IRON, METAL))
	noCollide(Make.box(fence, "GateSill", Vector3.new(2.9, 0.14, 0.3), Vector3.new(24.9, 4.07, 60.35), Color3.fromRGB(74, 76, 72), CONCRETE))

	local gateHinge = CFrame.new(23.75, 4.2, 60.35)
	local gateLeaf = Instance.new("Model")
	gateLeaf.Name = "DockGateLeaf"
	gateLeaf.Parent = fence
	for i = 1, 5 do
		Make.part(gateLeaf, "GateBar" .. i, Vector3.new(0.12, 2.9, 0.12), gateHinge * CFrame.new(0.35 + (i - 1) * 0.45, 1.45, 0), Make.RUST, Enum.Material.CorrodedMetal)
	end
	for i, localY in ipairs({ 0.5, 1.45, 2.4 }) do
		Make.part(gateLeaf, "GateRail" .. i, Vector3.new(2.3, 0.12, 0.1), gateHinge * CFrame.new(1.2, localY, 0), Make.RUST, Enum.Material.CorrodedMetal)
	end
	gateLeaf.WorldPivot = gateHinge
	Doors.register("dock_gate", gateLeaf, gateHinge, gateHinge + Vector3.new(2.4, 0, 0), {
		seconds = 0.7,
		sound = "DoorMetal",
		startsOpen = false,
		solid = true,
		blockCentre = Vector3.new(24.9, 5.5, 60.35),
		blockRadius = 2.5,
	})
	Make.prompt(gatePostA, {
		tag = "Hinge",
		action = "Open gate",
		object = "Fence Gate",
		distance = 8,
		data = { DoorId = "dock_gate", OpenText = "Open gate", CloseText = "Close gate" },
	})

	-- Grease, rust and damp marks, so the timber and the iron look used.
	for i = 1, 6 do
		local z = 71 + i * 3.4
		noCollide(Make.box(dock, "DeckDamp" .. i, Vector3.new(2.4, 0.05, 1.2), Vector3.new(((i % 3) - 1) * 2.6, 4.0, z), WETDARK, TIMBER))
	end
	for i, z in ipairs({ 70, 77, 84, 91 }) do
		noCollide(Make.box(dock, "RailRust" .. i, Vector3.new(0.16, 0.7, 0.4), Vector3.new(-6.44, 5.7, z), Make.tone(Make.RUST_TONES, i), CORRODED))
	end
	noCollide(Make.box(dock, "CraneRustLow", Vector3.new(2.1, 0.5, 2.1), Vector3.new(9, 4.7, 76), Make.tone(Make.RUST_TONES, 2), CORRODED))

	-- ------------------------------------------------------------------ spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LandingSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 4.5, 88)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = WET
	spawn.Material = TIMBER
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = dock
	Make.surface(spawn, "WetWood")

	-- Spawn deck edging, so the spawn slab reads as part of the boards.
	for i, side in ipairs({ -1, 1 }) do
		noCollide(Make.box(dock, "SpawnEdge" .. i, Vector3.new(0.24, 0.24, 8), Vector3.new(side * 4.05, 4.62, 88), Make.tone(Make.TIMBER, 4), TIMBER))
		noCollide(Make.box(dock, "SpawnEdgeEnd" .. i, Vector3.new(8.1, 0.24, 0.24), Vector3.new(0, 4.62, 88 + side * 4.05), Make.tone(Make.TIMBER, 2), TIMBER))
	end

	refs.Spawn = spawn
	refs.DockFolder = dock
	refs.WaterSea = sea
end

return Dock
