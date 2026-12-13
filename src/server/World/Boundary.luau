--[[
	Boundary.luau

	The edges of the playable island.

	The rule the owner set: a player may not walk out of the finished part of
	the island, and may never be stopped by a soft wall they can see through
	into finished-looking space.

	So there are two kinds of edge here:

	  1. Invisible blockers. Every one of them stands on the seaward side of a
	     walkable edge, with open sea, fog or bare rock behind it. There is
	     nothing to see through, because there is nothing there. They are 16
	     studs tall from the island surface, so a jump cannot carry a player
	     over one, and they are 4 studs thick so a sprint cannot tunnel one.

	  2. Real geometry. Where the far side of a gap shows something built (the
	     boat behind the deck, for example) the gap is closed with timber and
	     iron the player can see and touch, not with air.

	Nothing here moves, collides with a route, or covers a prompt. Every
	blocker is CanQuery false and CastShadow false, so it never blocks a ray
	or a shadow: only the player's body meets it.

	Coordinates: +X is east, -Z is north, +Y is up. Sea level y = 0, island
	walk surface y = 4.
]]

local Make = require(script.Parent.Make)

local Boundary = {}

-- The island surface, and how far up a blocker reaches from it.
local GROUND = 4
local HEIGHT = 16
local THICK = 4

--- An invisible body blocker. The player meets it; light, rays and shadows
--- do not.
local function blocker(parent, name, size, position)
	local part = Make.part(parent, name, size, CFrame.new(position), Make.ROCK, Enum.Material.Concrete)
	part.Transparency = 1
	part.CanCollide = true
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	return part
end

--- A blocker whose near face sits on `edge` and whose body goes away from the
--- island. axis is "X" or "Z"; sign is +1 when the sea is towards +X or +Z.
local function edge(parent, name, axis, edgeAt, from, to, sign)
	local length = math.abs(to - from)
	local middle = (from + to) / 2
	if axis == "X" then
		local x = edgeAt + sign * THICK / 2
		return blocker(parent, name, Vector3.new(THICK, HEIGHT, length), Vector3.new(x, GROUND + HEIGHT / 2, middle))
	end
	local z = edgeAt + sign * THICK / 2
	return blocker(parent, name, Vector3.new(length, HEIGHT, THICK), Vector3.new(middle, GROUND + HEIGHT / 2, z))
end

function Boundary.build(root, refs)
	local folder = Instance.new("Folder")
	folder.Name = "Boundaries"
	folder.Parent = root

	------------------------------------------------------------------ the landing
	-- South edge of the landing rock, either side of the boardwalk deck. The
	-- deck itself ends at a boarded rail below, so the two runs stop at its
	-- edges (x -7 and x 7) and never cross the walk.
	edge(folder, "BoundaryRockSouthWest", "Z", 68, -45, -7, 1)
	edge(folder, "BoundaryRockSouthEast", "Z", 68, 7, 45, 1)

	-- East and west coasts of the landing rock.
	edge(folder, "BoundaryRockEast", "X", 43, 26, 70, 1)
	edge(folder, "BoundaryRockWest", "X", -43, 26, 70, -1)

	-- The deck end, closed with timber and a chain: the boat is behind it, so
	-- this gap must not be a sheet of air. Posts, a rail and a chain, all real.
	local endRail = Make.box(folder, "DeckEndRail", Vector3.new(14, 0.3, 0.3), Vector3.new(0, 5.05, 92.6), Make.WET_OAK, Enum.Material.WoodPlanks)
	endRail:SetAttribute("Surface", "WetWood")
	for i, x in ipairs({ -6.4, -3.2, 0, 3.2, 6.4 }) do
		Make.box(folder, "DeckEndPost" .. i, Vector3.new(0.3, 1.4, 0.3), Vector3.new(x, 4.6, 92.6), Make.RUST, Enum.Material.Metal)
	end
	local chain = Make.span(folder, "DeckEndChain", Vector3.new(-6.4, 4.55, 92.75), Vector3.new(6.4, 4.55, 92.75), 0.12, 0.12, Make.IRON, Enum.Material.Metal)
	if chain then
		chain.CanCollide = true
	end

	------------------------------------------------------------------ the gully
	-- The two ends of the cut. The gully is a real place a player may fall
	-- into and climb out of; the sea at either end is not.
	edge(folder, "BoundaryGullyWest", "X", -41, -2, 29, -1)
	edge(folder, "BoundaryGullyEast", "X", 53, -2, 29, 1)

	----------------------------------------------------------------- the station
	-- The station walls are solid. These close the ground outside them, so
	-- nobody walks round the back of the building and off the rock.
	edge(folder, "BoundaryStationWest", "X", -6, -49, -8, -1)
	edge(folder, "BoundaryStationEast", "X", 34, -49, -8, 1)
	edge(folder, "BoundaryStationNorth", "Z", -48, -8, 36, -1)

	-- The forecourt is a 26 stud strip between the apron and the front door.
	-- Its two ends are open to the sea, so they are closed here.
	-- The west end of the forecourt stops short of the ledge causeway, which
	-- lands on it between z = -2 and z = 0. That strip is the solo route in.
	edge(folder, "BoundaryForecourtWest", "X", -2, -8, -2, -1)
	edge(folder, "BoundaryForecourtEast", "X", 24, -8, 0, 1)

	-- The west ledge and its causeway are left exactly as the route needs
	-- them: the gully is the drop on the sea side, and the rock wall is the
	-- inside. Both already exist, so nothing is added over them.

	refs.Boundaries = folder
	return folder
end

return Boundary
