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
	-- One big rock block under the landing. Fog hides the far edges.
	local slab = Make.box(dock, "LandingRock", Vector3.new(86, 24, 40), Vector3.new(0, -8, 48), Make.ROCK, Enum.Material.Slate)
	Make.surface(slab, "Gravel")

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
	Make.light(lampHead, "DockLamp", lampHead.Position, Color3.fromRGB(255, 190, 120), 30, 1.1)

	-- ----------------------------------------------------------------- crane
	local crane = Instance.new("Folder")
	crane.Name = "Crane"
	crane.Parent = dock

	local post = Make.box(crane, "CranePost", Vector3.new(2, 13, 2), Vector3.new(9, 10.5, 76), Make.RUST, Enum.Material.CorrodedMetal)
	post:SetAttribute("Surface", "Metal")
	Make.box(crane, "CraneFoot", Vector3.new(4, 0.6, 4), Vector3.new(9, 4.3, 76), Make.IRON, Enum.Material.Metal)
	Make.box(crane, "CraneJib", Vector3.new(2, 0.8, 9), Vector3.new(9, 16.4, 72.5), Make.RUST, Enum.Material.CorrodedMetal)
	Make.box(crane, "CraneCable", Vector3.new(0.15, 7, 0.15), Vector3.new(9, 12.8, 69), Make.IRON, Enum.Material.Metal)
	Make.box(crane, "CraneHook", Vector3.new(0.8, 0.8, 0.8), Vector3.new(9, 9.2, 69), Make.RUST, Enum.Material.Metal)

	-- Document 1: the salvage company's note, nailed to the crane post.
	local notice = Make.box(crane, "DispatchNotice", Vector3.new(2.2, 3, 0.1), Vector3.new(7.85, 10, 76), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	Make.prompt(notice, {
		tag = "ReadDoc",
		action = "Read",
		object = "Dispatch",
		hold = 0,
		data = { DocId = "doc_landing_notice" },
	})

	-- ---------------------------------------------------------------- crates
	for i = 1, 3 do
		local crate = Make.box(dock, "SupplyCrate", Vector3.new(4, 3, 4), Vector3.new(13 + i * 0.3, 5.7, 86 - i * 5), Color3.fromRGB(74, 79, 66), Enum.Material.WoodPlanks)
		crate:SetAttribute("Surface", "WetWood")
	end

	-- ------------------------------------------------------------------ boat
	-- Behind the player at spawn. It is the way back, and it never leaves.
	local boat = Instance.new("Folder")
	boat.Name = "Boat"
	boat.Parent = dock

	local hull = Make.box(boat, "Hull", Vector3.new(12, 4.5, 26), Vector3.new(0, 2.4, 104), Color3.fromRGB(64, 66, 62), Enum.Material.WoodPlanks)
	hull:SetAttribute("Surface", "WetWood")
	Make.box(boat, "HullStripe", Vector3.new(12.2, 1, 4), Vector3.new(0, 4.2, 104), Color3.fromRGB(122, 108, 68), Enum.Material.SmoothPlastic)
	Make.box(boat, "Cabin", Vector3.new(8, 5, 9), Vector3.new(0, 7, 100), Color3.fromRGB(88, 92, 84), Enum.Material.WoodPlanks)
	Make.box(boat, "CabinWindow", Vector3.new(6.4, 1.6, 0.2), Vector3.new(0, 8, 95.6), Color3.fromRGB(24, 30, 32), Enum.Material.Glass)
	Make.box(boat, "Mast", Vector3.new(0.4, 14, 0.4), Vector3.new(0, 14, 108), Make.IRON, Enum.Material.Metal)
	local boatLamp = Make.box(boat, "BoatLamp", Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 18.6, 108), Make.BRASS, Enum.Material.Metal)
	Make.light(boatLamp, "BoatLampLight", boatLamp.Position, Color3.fromRGB(255, 176, 110), 22, 1)

	-- Mooring line from the boat to the last bollard.
	local rope = Make.box(dock, "MooringLine", Vector3.new(0.2, 0.2, 12), Vector3.new(5, 4.6, 94), Color3.fromRGB(58, 50, 40), Enum.Material.Fabric)
	rope.CanCollide = false

	-- ------------------------------------------------------------------ spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LandingSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 4.6, 88)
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
