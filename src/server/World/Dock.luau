--[[
	Dock.luau

	The landing. The player starts here.
	Scope: the dock, the crane, the supply crates, the boat that is the way
	back, and document 1.

	Coordinates in this project:
	  +X is east, -Z is north (towards the station), +Y is up.
	  Sea level is y = 0. The island surface is y = 4.
]]

local Make = require(script.Parent.Make)

local Dock = {}

function Dock.build(root, refs)
	local dock = Instance.new("Folder")
	dock.Name = "Dock"
	dock.Parent = root

	-- ------------------------------------------------------------------ sea
	local sea = Make.box(dock, "Sea", Vector3.new(900, 1, 900), Vector3.new(0, 0, 0), Color3.fromRGB(19, 31, 37), Enum.Material.Water)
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
		local slab = Make.box(dock, piece.name, piece.size, piece.position, Make.ROCK, Enum.Material.Slate)
		Make.surface(slab, "Gravel")
	end

	-- Wet gravel beach between the dock and the boathouse.
	local beach = Make.box(dock, "Beach", Vector3.new(40, 0.4, 14), Vector3.new(-4, 4.2, 62), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(beach, "Gravel")

	-- ---------------------------------------------------------------- boardwalk
	local deck = Make.box(dock, "Boardwalk", Vector3.new(14, 1, 26), Vector3.new(0, 3.5, 80), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(deck, "WetWood")

	-- Plank lines, so the deck reads as boards and not a slab.
	for i = 0, 12 do
		local z = 68 + i * 2
		local seam = Make.box(dock, "PlankSeam", Vector3.new(13.6, 0.06, 0.12), Vector3.new(0, 4.03, z), Color3.fromRGB(30, 24, 19), Enum.Material.WoodPlanks)
		seam.CanCollide = false
	end

	-- Pilings under the deck. The rock ends at z = 68, so the deck need feet.
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			Make.box(dock, "DeckPiling", Vector3.new(0.8, 3, 0.8), Vector3.new(side * 5.5, 1.5, 70 + i * 7), Make.WET_OAK, Enum.Material.WoodPlanks)
		end
	end

	-- Rails along both sides. Kept low so the sea stays visible.
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 6.6
		Make.box(dock, "Rail", Vector3.new(0.3, 0.3, 24), Vector3.new(x, 6.2, 80), Make.RUST, Enum.Material.Metal)
		for i = 0, 6 do
			Make.box(dock, "RailPost", Vector3.new(0.3, 2.2, 0.3), Vector3.new(x, 5.1, 68 + i * 4), Make.RUST, Enum.Material.Metal)
		end
	end

	-- Bitter little dock lamp. The only warm light at the landing.
	local lampPost = Make.box(dock, "LampPost", Vector3.new(0.5, 8, 0.5), Vector3.new(-6, 8, 74), Make.IRON, Enum.Material.Metal)
	local lampHead = Make.box(dock, "LampHead", Vector3.new(1.2, 0.5, 1.2), Vector3.new(-6, 12.2, 74), Make.BRASS, Enum.Material.Metal)
	Make.light(lampHead, "DockLamp", lampHead.Position, Color3.fromRGB(255, 190, 120), 36, 1.8)

	-- ----------------------------------------------------------------- crane
	local crane = Instance.new("Folder")
	crane.Name = "Crane"
	crane.Parent = dock

	-- Stone apron east of the deck. The crane and the crates stand on it
	-- instead of in the air over the sea.
	local cranePlatform = Make.box(dock, "CranePlatform", Vector3.new(10, 1, 16), Vector3.new(12, 3.5, 76), Make.ROCK, Enum.Material.Concrete)
	Make.surface(cranePlatform, "Gravel")
	for _, z in ipairs({ 70, 77, 84 }) do
		Make.box(dock, "CranePiling", Vector3.new(0.8, 3, 0.8), Vector3.new(16, 1.5, z), Make.WET_OAK, Enum.Material.WoodPlanks)
	end

	local post = Make.box(crane, "CranePost", Vector3.new(2, 13, 2), Vector3.new(9, 10.5, 76), Make.RUST, Enum.Material.CorrodedMetal)
	post:SetAttribute("Surface", "Metal")
	Make.box(crane, "CraneFoot", Vector3.new(4, 0.6, 4), Vector3.new(9, 4.3, 76), Make.IRON, Enum.Material.Metal)
	Make.box(crane, "CraneJib", Vector3.new(2, 0.8, 9), Vector3.new(9, 16.4, 72.5), Make.RUST, Enum.Material.CorrodedMetal)
	Make.box(crane, "CraneCable", Vector3.new(0.15, 7, 0.15), Vector3.new(9, 12.8, 69), Make.IRON, Enum.Material.Metal)
	Make.box(crane, "CraneHook", Vector3.new(0.8, 0.8, 0.8), Vector3.new(9, 9.2, 69), Make.RUST, Enum.Material.Metal)

	-- Document 1: the salvage company's note, nailed to the crane post.
	-- Turned to lie flat against the post's west face at x = 8.
	local notice = Make.box(crane, "DispatchNotice", Vector3.new(2.2, 3, 0.1), Vector3.new(7.9, 10, 76), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	notice.CFrame = CFrame.new(7.9, 10, 76) * CFrame.Angles(0, math.rad(90), 0)
	Make.prompt(notice, {
		tag = "ReadDoc",
		action = "Read",
		object = "Dispatch",
		hold = 0,
		data = { DocId = "doc_landing_notice" },
	})

	-- ---------------------------------------------------------------- crates
	for i = 1, 3 do
		local crate = Make.box(dock, "SupplyCrate", Vector3.new(4, 3, 4), Vector3.new(13 + i * 0.3, 5.5, 86 - i * 5), Color3.fromRGB(74, 79, 66), Enum.Material.WoodPlanks)
		crate:SetAttribute("Surface", "WetWood")
	end

	-- ------------------------------------------------------------------ boat
	-- Behind the player at spawn. It is the way back, and it never leaves.
	local boat = Instance.new("Folder")
	boat.Name = "Boat"
	boat.Parent = dock

	-- Hull starts at z = 97 so it is clear of the deck, which ends at z = 93.
	local hull = Make.box(boat, "Hull", Vector3.new(12, 4.5, 26), Vector3.new(0, 2.4, 110), Color3.fromRGB(64, 66, 62), Enum.Material.WoodPlanks)
	hull:SetAttribute("Surface", "WetWood")
	Make.box(boat, "HullStripe", Vector3.new(12.2, 1, 4), Vector3.new(0, 4.2, 110), Color3.fromRGB(122, 108, 68), Enum.Material.SmoothPlastic)
	Make.box(boat, "Cabin", Vector3.new(8, 5, 9), Vector3.new(0, 7, 106), Color3.fromRGB(88, 92, 84), Enum.Material.WoodPlanks)
	Make.box(boat, "CabinWindow", Vector3.new(6.4, 1.6, 0.2), Vector3.new(0, 8, 101.6), Color3.fromRGB(24, 30, 32), Enum.Material.Glass)
	Make.box(boat, "Mast", Vector3.new(0.4, 14, 0.4), Vector3.new(0, 11.5, 114), Make.IRON, Enum.Material.Metal)
	local boatLamp = Make.box(boat, "BoatLamp", Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 18.9, 114), Make.BRASS, Enum.Material.Metal)
	Make.light(boatLamp, "BoatLampLight", boatLamp.Position, Color3.fromRGB(255, 176, 110), 24, 1.2)

	-- Bollard at the deck end, and the mooring line from it to the boat.
	Make.box(dock, "Bollard", Vector3.new(0.8, 1.2, 0.8), Vector3.new(5, 4.6, 92), Make.IRON, Enum.Material.Metal)
	local rope = Make.box(dock, "MooringLine", Vector3.new(0.2, 0.2, 12), Vector3.new(5, 4.6, 97), Color3.fromRGB(58, 50, 40), Enum.Material.Fabric)
	rope.CanCollide = false

	-- ------------------------------------------------------------------ spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LandingSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 4.5, 88)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Make.WET_OAK
	spawn.Material = Enum.Material.WoodPlanks
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = dock
	Make.surface(spawn, "WetWood")

	refs.Spawn = spawn
	refs.DockFolder = dock
	refs.WaterSea = sea
end

return Dock
