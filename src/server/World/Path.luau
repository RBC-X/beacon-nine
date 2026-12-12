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
]]

local Make = require(script.Parent.Make)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local Path = {}

Path.BRIDGE_X = 6
Path.BRIDGE_Z = 14
Path.BRIDGE_SPAN = 28
Path.BRIDGE_REST_Y = 2.6
Path.BRIDGE_UP_Y = 4.2
Path.LEDGE_X = -33
Path.LEDGE_Z = 14

function Path.build(root, refs)
	local path = Instance.new("Folder")
	path.Name = "Path"
	path.Parent = root

	-- ------------------------------------------------------------------ gully
	-- A cut in the rock, open to the sea. Falling in is wet, not fatal.
	local gullyFloor = Make.box(path, "GullyFloor", Vector3.new(94, 4, 30), Vector3.new(6, -0.2, 14), Make.ROCK, Enum.Material.Rock)
	Make.surface(gullyFloor, "Gravel")

	local gullyWater = Make.box(path, "GullyWater", Vector3.new(94, 0.6, 30), Vector3.new(6, 2.5, 14), Color3.fromRGB(26, 45, 49), Enum.Material.Water)
	gullyWater.CanCollide = false
	gullyWater.Transparency = 0.4
	Make.surface(gullyWater, "Water")

	-- Two low steps against the gully walls, so a player who falls in can
	-- always climb back out. Floor top is 1.8, step top is 3.2, bank is 4.
	for _, side in ipairs({ 1, -1 }) do
		local z = 14 + side * 12.5
		Make.box(path, "GullyStep", Vector3.new(14, 1.4, 3), Vector3.new(6, 2.5, z), Make.ROCK, Enum.Material.Rock)
	end

	-- ------------------------------------------------------------- gravel path
	local approach = Make.box(path, "Approach", Vector3.new(14, 0.4, 12), Vector3.new(6, 4.2, 34), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(approach, "Gravel")

	local apron = Make.box(path, "StationApron", Vector3.new(20, 0.4, 8), Vector3.new(14, 4.2, 4), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(apron, "Gravel")

	-- ------------------------------------------------------------------ ledge
	-- The solo road. Narrow, no rail on the inside, wind on the outside.
	local ledge = Make.box(path, "WestLedge", Vector3.new(5, 1, 28), Vector3.new(Path.LEDGE_X, 3.5, Path.LEDGE_Z), Make.ROCK, Enum.Material.Rock)
	Make.surface(ledge, "Gravel")

	-- Rail on the sea side only. The other side is a wall of rock.
	Make.box(path, "LedgeRail", Vector3.new(0.25, 0.25, 28), Vector3.new(Path.LEDGE_X - 2.2, 6.4, Path.LEDGE_Z), Make.RUST, Enum.Material.Metal)
	for i = 0, 7 do
		Make.box(path, "LedgeRailPost", Vector3.new(0.25, 2.6, 0.25), Vector3.new(Path.LEDGE_X - 2.2, 5.2, 1 + i * 4), Make.RUST, Enum.Material.Metal)
	end

	-- Fallen beam across the ledge. The solo player must drag it aside.
	local beamA = Make.box(path, "FallenBeamA", Vector3.new(12, 1.2, 1.2), Vector3.new(Path.LEDGE_X, 4.6, 17), Make.WET_OAK, Enum.Material.WoodPlanks)
	beamA.CFrame = CFrame.new(Path.LEDGE_X, 4.6, 17) * CFrame.Angles(0, 0, math.rad(6))
	beamA:SetAttribute("Surface", "WetWood")

	local beamB = Make.box(path, "FallenBeamB", Vector3.new(10, 1, 1), Vector3.new(Path.LEDGE_X + 0.5, 5.6, 18), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.prompt(beamA, {
		tag = "LiftBeam",
		action = "Drag beam",
		object = "Fallen Beam",
		hold = Config.Beam.Hold,
		distance = 8,
	})

	-- Rock wall on the inside of the ledge, so it reads as a cut path.
	Make.box(path, "LedgeWall", Vector3.new(2, 10, 28), Vector3.new(Path.LEDGE_X + 3.4, 9, Path.LEDGE_Z), Make.ROCK, Enum.Material.Rock)

	-- ------------------------------------------------------------- footbridge
	local bridge = Instance.new("Model")
	bridge.Name = "Footbridge"
	bridge.Parent = path

	local plankCount = 4
	local plankDepth = Path.BRIDGE_SPAN / plankCount
	for i = 1, plankCount do
		local z = Path.BRIDGE_Z - Path.BRIDGE_SPAN / 2 + (i - 0.5) * plankDepth
		local plank = Make.part(
			bridge,
			"Plank" .. i,
			Vector3.new(8, 0.5, plankDepth - 0.4),
			CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, z),
			Make.WET_OAK,
			Enum.Material.WoodPlanks
		)
		Make.surface(plank, "WetWood")
		if i == 2 then
			bridge.PrimaryPart = plank
		end
	end
	bridge.WorldPivot = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, Path.BRIDGE_Z)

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

	-- Document 3: the condemnation notice, nailed to the winch post.
	local notice = Make.box(path, "BridgeNotice", Vector3.new(2, 2.6, 0.1), Vector3.new(16, 9.6, 30.05), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	Make.prompt(notice, {
		tag = "ReadDoc",
		action = "Read",
		object = "Notice",
		data = { DocId = "doc_bridge_notice" },
	})

	-- Pin on the far bank. Reachable only by someone who already crossed.
	local pinPost = Make.box(path, "PinPost", Vector3.new(1.2, 6, 1.2), Vector3.new(11.5, 7, -2), Make.RUST, Enum.Material.CorrodedMetal)
	local pin = Make.box(path, "BridgePin", Vector3.new(0.6, 1.4, 0.6), Vector3.new(11.5, 10, -2), Make.IRON, Enum.Material.Metal)
	Make.prompt(pin, {
		tag = "LatchBridge",
		action = "Drop pin",
		object = "Bridge Pin",
		hold = Config.Winch.LatchHold,
		data = { Latch = true },
	})

	-- A small sign at the split: bridge straight on, ledge to the left.
	local signPart = Make.box(path, "RouteSign", Vector3.new(4, 2, 0.2), Vector3.new(6, 7, 36), Make.PAINT, Enum.Material.WoodPlanks)
	Make.display(signPart, "STATION\nBRIDGE ->\nLEDGE WEST", Enum.NormalId.Back, Color3.fromRGB(28, 28, 28))

	refs.Bridge = bridge
	refs.BridgePivotRest = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_REST_Y, Path.BRIDGE_Z)
	refs.BridgePivotUp = CFrame.new(Path.BRIDGE_X, Path.BRIDGE_UP_Y, Path.BRIDGE_Z)
	refs.FallenBeamA = beamA
	refs.FallenBeamB = beamB
	refs.WinchPost = winchPost
	refs.WinchPrompt = winchPost:FindFirstChildOfClass("ProximityPrompt")
	refs.WinchCrank = crank
	refs.LedgeStart = Vector3.new(Path.LEDGE_X, 4, 29)
end

return Path
