--[[
	Station.luau

	The station's lower floor: the hall, the radio room and the machine room.
	Chapter 1 ends here. The crew quarters door and the lantern stair are
	sealed, and they belong to Chapter 2 and Chapter 3.

	Machine chain inside this building:
	  breaker panel -> main fuse (boathouse) -> install -> fuel valve ->
	  hand crank -> engine catches -> hall and radio lights come up.

	Documents 4 (hall), 5 (machine room), 6 and 7 (radio room) are here.
	Radio bursts 2 and 3 come from the radio set.
]]

local Make = require(script.Parent.Make)
local Doors = require(script.Parent.Doors)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local Station = {}

-- Interior is y = 4 (floor) to y = 14 (ceiling).
local FLOOR = 4
local CEIL = 14

local function roomLight(parent, name, position, color, range, brightness)
	local holder = Make.box(parent, name, Vector3.new(1.2, 0.4, 1.2), position, Color3.fromRGB(46, 46, 44), Enum.Material.Metal)
	-- Short stem to the ceiling, so the fixture is not hanging in the air.
	Make.box(parent, name .. "Stem", Vector3.new(0.12, 0.8, 0.12), Vector3.new(position.X, position.Y + 0.6, position.Z), Make.IRON, Enum.Material.Metal)
	local light = Make.light(holder, name .. "Light", position, color or Color3.fromRGB(255, 214, 168), range or 26, brightness or 1.2)
	light.Enabled = false -- off until the generator runs
	return { part = holder, light = light }
end

--- A lamp that is already on: bright enough to work by, not the main lights.
--- A spun enamel shade hung from the ceiling on a rod, with a bulb under it.
local function workLight(parent, name, position, color, range, brightness)
	local rod = Make.box(parent, name .. "Stem", Vector3.new(0.16, 1.1, 0.16), Vector3.new(position.X, position.Y + 0.95, position.Z), Make.IRON, Enum.Material.Metal)
	rod.CanCollide = false
	local holder = Make.box(parent, name, Vector3.new(1.1, 0.16, 1.1), Vector3.new(position.X, position.Y + 0.36, position.Z), Color3.fromRGB(78, 80, 74), Enum.Material.Metal)
	holder.CanCollide = false
	local shades = { { 0.48, 0.30 }, { 0.70, 0.18 }, { 0.92, 0.06 } }
	for i, spec in ipairs(shades) do
		local shade = Make.box(parent, name .. "Shade" .. i, Vector3.new(0.10, spec[1] * 2, spec[1] * 2), Vector3.new(position.X, position.Y + spec[2], position.Z), Color3.fromRGB(84, 86, 78), Enum.Material.SmoothPlastic)
		shade.Shape = Enum.PartType.Cylinder
		shade.CFrame = CFrame.new(position.X, position.Y + spec[2], position.Z) * CFrame.Angles(0, 0, math.rad(90))
		shade.CanCollide = false
	end
	local bulb = Make.box(parent, name .. "Bulb", Vector3.new(0.38, 0.38, 0.38), Vector3.new(position.X, position.Y - 0.06, position.Z), Color3.fromRGB(210, 196, 158), Enum.Material.SmoothPlastic)
	bulb.Shape = Enum.PartType.Ball
	bulb.CanCollide = false
	Make.rivets(parent, name .. "Screw", Vector3.new(position.X - 0.4, position.Y + 0.45, position.Z), Vector3.new(position.X + 0.4, position.Y + 0.45, position.Z), 2, 0.09, Color3.fromRGB(120, 116, 104))
	Make.light(holder, name .. "Light", position, color, range, brightness)
	return holder
end

function Station.build(root, refs)
	local station = Instance.new("Folder")
	station.Name = "Station"
	station.Parent = root

	---------------------------------------------------------------- exterior
	local floor = Make.box(station, "StationFloor", Vector3.new(40, 1, 40), Vector3.new(14, FLOOR - 0.5, -28), Color3.fromRGB(74, 72, 66), Enum.Material.Concrete)
	Make.surface(floor, "WetWood")

	-- Gravel forecourt between the front door and the gully apron. Without
	-- it there is an 8 stud hole in the route from the apron to the door.
	local forecourt = Make.box(station, "Forecourt", Vector3.new(26, 0.4, 8), Vector3.new(11, 4.2, -4), Color3.fromRGB(48, 52, 54), Enum.Material.Ground)
	Make.surface(forecourt, "Gravel")

	-- Machine room gets a metal grate deck on top of the concrete.
	local grate = Make.box(station, "MachineGrate", Vector3.new(18, 0.2, 17), Vector3.new(4, FLOOR + 0.1, -39), Color3.fromRGB(58, 62, 64), Enum.Material.DiamondPlate)
	Make.surface(grate, "Metal")

	-- South wall (faces the landing), split around the front door.
	Make.box(station, "WallSouthA", Vector3.new(10, 10, 1), Vector3.new(-1, FLOOR + 5, -8), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "WallSouthB", Vector3.new(24, 10, 1), Vector3.new(22, FLOOR + 5, -8), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "FrontDoorHeader", Vector3.new(6, 3, 1), Vector3.new(7, FLOOR + 8.5, -8), Make.COLD_PAINT, Enum.Material.Concrete)

	-- Boarded windows in the hall's south wall.
	for _, x in ipairs({ 2, 30 }) do
		local glass = Make.box(station, "HallWindow", Vector3.new(4, 4, 0.4), Vector3.new(x, FLOOR + 6, -7.3), Color3.fromRGB(40, 58, 66), Enum.Material.Glass)
		glass.CanCollide = true
		for i = 0, 2 do
			Make.box(station, "WindowBoard", Vector3.new(4.4, 0.6, 0.3), Vector3.new(x, FLOOR + 4.8 + i * 1.2, -8.65), Make.WET_OAK, Enum.Material.WoodPlanks)
		end
	end

	Make.box(station, "WallEast", Vector3.new(1, 10, 40), Vector3.new(34, FLOOR + 5, -28), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "WallWest", Vector3.new(1, 10, 40), Vector3.new(-6, FLOOR + 5, -28), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "WallNorth", Vector3.new(40, 10, 1), Vector3.new(14, FLOOR + 5, -48), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "Roof", Vector3.new(40, 1, 40), Vector3.new(14, CEIL + 0.5, -28), Color3.fromRGB(52, 55, 54), Enum.Material.Concrete)

	-- Front door, propped open with its own weight. Walking through it is
	-- the first time the station feels like a building and not a ruin.
	-- Hinged at the west jamb and folded back into the hall, so the doorway
	-- itself stays clear for walking and for the Keeper.
	local doorLeaf = Make.box(station, "FrontDoor", Vector3.new(5.6, 7, 0.3), Vector3.new(4.2, FLOOR + 3.5, -5.2), Make.IRON, Enum.Material.CorrodedMetal)
	doorLeaf.CFrame = CFrame.new(4.2, FLOOR + 3.5, -5.2) * CFrame.Angles(0, math.rad(90), 0)

	---------------------------------------------------------- interior walls
	-- Rear wall of the hall, split around the two interior doors. Both
	-- openings are 7 studs wide: machine room x 1..8, radio room x 20..27.
	Make.box(station, "HallRearA", Vector3.new(7, 10, 1), Vector3.new(-2.5, FLOOR + 5, -30), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "HallRearB", Vector3.new(12, 10, 1), Vector3.new(14, FLOOR + 5, -30), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "HallRearC", Vector3.new(7, 10, 1), Vector3.new(30.5, FLOOR + 5, -30), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "MachineDoorHeader", Vector3.new(7, 3, 1), Vector3.new(4.5, FLOOR + 8.5, -30), Make.COLD_PAINT, Enum.Material.Concrete)
	Make.box(station, "RadioDoorHeader", Vector3.new(7, 3, 1), Vector3.new(23.5, FLOOR + 8.5, -30), Make.COLD_PAINT, Enum.Material.Concrete)

	-- Wall between the machine room and the radio room.
	Make.box(station, "MachineRadioWall", Vector3.new(1, 10, 17), Vector3.new(14, FLOOR + 5, -39), Make.COLD_PAINT, Enum.Material.Concrete)

	------------------------------------------------------------------ lights
	local hallLights = {
		roomLight(station, "HallLightA", Vector3.new(6, CEIL - 0.6, -14), Color3.fromRGB(255, 214, 168), 32, 1.9),
		roomLight(station, "HallLightB", Vector3.new(20, CEIL - 0.6, -24), Color3.fromRGB(255, 214, 168), 32, 1.75),
	}
	local machineLight = roomLight(station, "MachineLight", Vector3.new(2, CEIL - 0.6, -34), Color3.fromRGB(210, 226, 210), 30, 1.8)
	local radioLight = roomLight(station, "RadioLight", Vector3.new(24, CEIL - 0.6, -39), Color3.fromRGB(255, 206, 150), 30, 1.8)

	-- Two lamps that do not need the generator. The machine room puzzle and
	-- the radio room documents must be readable before the power is on.
	workLight(station, "ShedWorkLight", Vector3.new(2, CEIL - 1.4, -40), Color3.fromRGB(255, 216, 172), 30, 2.2)
	workLight(station, "RadioWorkLight", Vector3.new(18, CEIL - 1.4, -40), Color3.fromRGB(255, 208, 158), 28, 2.1)

	--------------------------------------------------------------------- hall
	-- Long table, nine plates, six chairs. The beat the steward wrote about.
	local tableTop = Make.box(station, "TableTop", Vector3.new(12, 0.3, 4), Vector3.new(21, FLOOR + 3.4, -20), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(tableTop, "WetWood")
	for _, offset in ipairs({ Vector3.new(-5.2, 0, -1.4), Vector3.new(5.2, 0, -1.4), Vector3.new(-5.2, 0, 1.4), Vector3.new(5.2, 0, 1.4) }) do
		Make.box(station, "TableLeg", Vector3.new(0.4, 3.3, 0.4), tableTop.Position + offset + Vector3.new(0, -1.65, 0), Make.WET_OAK, Enum.Material.WoodPlanks)
	end

	for row = 0, 2 do
		for column = 0, 2 do
			-- A cylinder's long axis is X, so a plate is 0.16 thick and 1.4 wide.
			local plate = Make.box(
				station,
				"Plate",
				Vector3.new(0.16, 1.4, 1.4),
				Vector3.new(18 + column * 3, FLOOR + 3.63, -20.6 + row * 1.2),
				Color3.fromRGB(190, 188, 174),
				Enum.Material.SmoothPlastic
			)
			plate.Shape = Enum.PartType.Cylinder
			plate.CanCollide = false
		end
	end

	-- Six chairs. Two are pushed back, one is missing.
	local chairSpots = {
		Vector3.new(16, FLOOR, -22.8),
		Vector3.new(20, FLOOR, -22.8),
		Vector3.new(24, FLOOR, -22.8),
		Vector3.new(16, FLOOR, -17.2),
		Vector3.new(20, FLOOR, -17.2),
		Vector3.new(24, FLOOR, -17.2),
	}
	for index, spot in ipairs(chairSpots) do
		local seat = Make.box(station, "ChairSeat" .. index, Vector3.new(2, 0.3, 2), spot + Vector3.new(0, 1.8, 0), Make.WET_OAK, Enum.Material.WoodPlanks)
		local back = Make.box(station, "ChairBack" .. index, Vector3.new(2, 3, 0.25), spot + Vector3.new(0, 3.4, 0.9), Make.WET_OAK, Enum.Material.WoodPlanks)
		Make.box(station, "ChairLeg" .. index, Vector3.new(1.6, 1.65, 1.6), spot + Vector3.new(0, 0.825, 0), Make.WET_OAK, Enum.Material.WoodPlanks)
		if index == 2 then
			-- Pulled out, turned away from the table.
			seat.CFrame = seat.CFrame * CFrame.Angles(0, math.rad(35), 0)
			back.CFrame = back.CFrame * CFrame.Angles(0, math.rad(35), 0)
		end
	end

	-- The chief's chair, facing the south window. Nobody sits in it.
	local chiefSeat = Make.box(station, "ChiefChairSeat", Vector3.new(2.2, 0.3, 2.2), Vector3.new(30, FLOOR + 1.8, -14), Make.WET_OAK, Enum.Material.WoodPlanks)
	local chiefBack = Make.box(station, "ChiefChairBack", Vector3.new(2.2, 3.2, 0.3), Vector3.new(30, FLOOR + 3.4, -14.9), Make.WET_OAK, Enum.Material.WoodPlanks)
	chiefSeat.CFrame = CFrame.new(30, FLOOR + 1.8, -14) * CFrame.Angles(0, math.rad(180), 0)
	chiefBack.CFrame = CFrame.new(30, FLOOR + 3.4, -13.2) * CFrame.Angles(0, math.rad(180), 0)
	Make.box(station, "ChiefChairLeg", Vector3.new(1.8, 1.65, 1.8), Vector3.new(30, FLOOR + 0.825, -14), Make.WET_OAK, Enum.Material.WoodPlanks)

	-- The hall lantern. Bright, free, and it is not on the generator circuit.
	-- Turning it off is an escape tool in the encounter.
	local lanternBody = Make.box(station, "HallLantern", Vector3.new(1.6, 2.2, 1.6), Vector3.new(12, FLOOR + 7.4, -24), Make.BRASS, Enum.Material.Metal)
	Make.box(station, "LanternCage", Vector3.new(2, 0.3, 2), Vector3.new(12, FLOOR + 8.5, -24), Make.IRON, Enum.Material.Metal)
	Make.box(station, "LanternHook", Vector3.new(0.2, 3, 0.2), Vector3.new(12, FLOOR + 9.6, -24), Make.IRON, Enum.Material.Metal)
	local lanternLight = Make.light(lanternBody, "HallLanternLight", lanternBody.Position, Color3.fromRGB(255, 178, 96), 42, 2.8)
	Make.prompt(lanternBody, {
		tag = "ToggleHallLantern",
		action = "Turn off",
		object = "Hall Lantern",
		distance = 8,
	})

	-- Documents on the table. The paper lies flat in the clear strip at the
	-- east end, beside the plates, so it does not stand through the boards.
	local stewardNote = Make.box(station, "StewardNote", Vector3.new(2.2, 0.1, 2.8), Vector3.new(25.9, FLOOR + 3.6, -20), Color3.fromRGB(206, 199, 178), Enum.Material.SmoothPlastic)
	stewardNote.CFrame = CFrame.new(25.9, FLOOR + 3.6, -20) * CFrame.Angles(0, math.rad(-8), 0)
	Make.prompt(stewardNote, {
		tag = "ReadDoc",
		action = "Read",
		object = "Steward's Note",
		data = { DocId = "doc_hall_steward" },
	})

	-- Counter against the east side of the hall. Crouching behind it blocks
	-- the Keeper's line of sight: this is the second way to hide.
	-- It is tall on purpose: 9.5 studs of oak blocks the Keeper's eye line
	-- to a crouched player, which makes it real cover and not decoration.
	local counter = Make.box(station, "HallCounter", Vector3.new(2.5, 5.5, 10), Vector3.new(29, FLOOR + 2.75, -20), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(counter, "WetWood")
	Make.box(station, "CounterTop", Vector3.new(3, 0.3, 10.6), Vector3.new(29, FLOOR + 5.65, -20), Make.OAK, Enum.Material.WoodPlanks)

	-- A coat on a hook by the front door. Still wet.
	local coat = Make.box(station, "WetCoat", Vector3.new(2.4, 4, 0.6), Vector3.new(2.5, FLOOR + 5, -8.6), Color3.fromRGB(48, 54, 50), Enum.Material.Fabric)
	coat.CanCollide = false

	----------------------------------------------------------------- locker
	-- The locker is the only true hiding place. It is open, and the player
	-- can stand inside it and pull the door shut.
	local locker = Instance.new("Folder")
	locker.Name = "HallLocker"
	locker.Parent = station

	-- 6.6 studs tall, not 8.5. That was 2.38 m on a 5 stud player, a third
	-- over a real crew locker. 6.6 studs is 1.85 m: a player still fits
	-- inside it standing up, and it reads as furniture and not as a wardrobe.
	Make.box(locker, "LockerBack", Vector3.new(0.3, 6.6, 4.4), Vector3.new(33.6, FLOOR + 3.3, -12), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerSideA", Vector3.new(3.2, 6.6, 0.3), Vector3.new(32, FLOOR + 3.3, -14.2), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerSideB", Vector3.new(3.2, 6.6, 0.3), Vector3.new(32, FLOOR + 3.3, -9.8), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerTop", Vector3.new(3.4, 0.3, 4.6), Vector3.new(32, FLOOR + 6.75, -12), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)

	-- The door is a Model on its hinge, so it swings instead of jumping.
	local lockerHinge = CFrame.new(30.6, FLOOR + 3.2, -14.1)
	local lockerDoor = Instance.new("Model")
	lockerDoor.Name = "LockerDoor"
	lockerDoor.Parent = locker
	local lockerLeaf = Make.part(lockerDoor, "LockerDoorLeaf", Vector3.new(0.25, 6.3, 4.2), lockerHinge * CFrame.new(0, 0, 2.0), Color3.fromRGB(70, 78, 70), Enum.Material.CorrodedMetal)
	lockerLeaf.CanCollide = false
	for i, localY in ipairs({ -1.9, 1.9 }) do
		Make.pipe(lockerDoor, "LockerHinge" .. i, Vector3.new(30.44, FLOOR + 3.2 + localY - 0.2, -13.95), Vector3.new(30.44, FLOOR + 3.2 + localY + 0.2, -13.95), 0.1, Make.RUST, Enum.Material.CorrodedMetal)
	end
	Make.part(lockerDoor, "LockerHandle", Vector3.new(0.14, 0.5, 0.16), lockerHinge * CFrame.new(-0.2, 0, 3.7), Make.BRASS, Enum.Material.Metal).CanCollide = false
	local lockerDoorClosed = lockerHinge
	local lockerDoorOpen = lockerHinge * CFrame.Angles(0, math.rad(-95), 0)
	lockerDoor.WorldPivot = lockerHinge
	Doors.register("locker", lockerDoor, lockerDoorClosed, lockerDoorOpen, {
		seconds = 0.7,
		sound = "LockerDoor",
		startsOpen = true,
		solid = false,
		blockCentre = Vector3.new(30.6, FLOOR + 3.2, -12),
		blockRadius = 3.5,
	})

	local lockerHidePoint = Make.box(locker, "HidePoint", Vector3.new(2, 0.2, 2), Vector3.new(32.8, FLOOR + 0.1, -12), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	lockerHidePoint.Transparency = 1
	lockerHidePoint.CanCollide = false
	lockerHidePoint:SetAttribute("HideSpot", true)
	Make.prompt(lockerHidePoint, {
		tag = "Hide",
		action = "Hide",
		object = "Locker",
		distance = 8,
		data = { HideSpot = "locker" },
	})

	-- Sealed door: crew quarters. The leaf hangs on its hinge like every other
	-- door, so trying it shivers it on that hinge and it stays shut. The
	-- prompt says one word, because a locked thing says "Locked." and nothing
	-- else: no chapter name, no hint, no excuse.
	local crewDoorHinge = CFrame.new(33.6, FLOOR + 3.5, -20)
	local crewDoor = Instance.new("Model")
	crewDoor.Name = "CrewQuartersDoor"
	crewDoor.Parent = station
	local crewLeaf = Make.part(crewDoor, "CrewQuartersDoorLeaf", Vector3.new(0.3, 7, 4), crewDoorHinge * CFrame.new(0, 0, 2.0), Make.IRON, Enum.Material.CorrodedMetal)
	for i, localY in ipairs({ -2.2, 0, 2.2 }) do
		Make.pipe(crewDoor, "CrewDoorHinge" .. i, Vector3.new(33.42, FLOOR + 3.5 + localY - 0.3, -19.9), Vector3.new(33.42, FLOOR + 3.5 + localY + 0.3, -19.9), 0.13, Make.RUST, Enum.Material.CorrodedMetal)
	end
	Make.part(crewDoor, "CrewDoorHandle", Vector3.new(0.16, 0.5, 0.18), crewDoorHinge * CFrame.new(-0.24, 0, 3.6), Make.BRASS, Enum.Material.Metal).CanCollide = false
	crewDoor.WorldPivot = crewDoorHinge
	Doors.register("crew_door", crewDoor, crewDoorHinge, crewDoorHinge, {
		seconds = 0.6,
		sound = "DoorMetal",
		startsOpen = false,
		solid = true,
		blockCentre = Vector3.new(33.6, FLOOR + 3.5, -18),
		blockRadius = 3.5,
	})

	local crewDoorSign = Make.box(station, "CrewDoorSign", Vector3.new(0.2, 1.6, 4.4), Vector3.new(33.3, FLOOR + 6.6, -18), Make.PAINT, Enum.Material.WoodPlanks)
	Make.display(crewDoorSign, "CREW QUARTERS - SEALED 1981", Enum.NormalId.Left, Color3.fromRGB(30, 30, 30))
	Make.prompt(crewLeaf, {
		tag = "LockedDoor",
		action = "Try",
		object = "Crew Quarters",
		data = { Message = "Locked.", DoorId = "crew_door" },
	})

	------------------------------------------------------------- machine room
	local machine = Instance.new("Folder")
	machine.Name = "MachineRoom"
	machine.Parent = station

	-- The generator: a heavy block with a flywheel and an exhaust stack.
	local generator = Make.box(machine, "Generator", Vector3.new(6, 5, 9), Vector3.new(2, FLOOR + 2.5, -40), Color3.fromRGB(58, 66, 60), Enum.Material.CorrodedMetal)
	generator:SetAttribute("Surface", "Metal")
	Make.box(machine, "GeneratorTop", Vector3.new(6.4, 0.4, 9.4), Vector3.new(2, FLOOR + 5.2, -40), Make.IRON, Enum.Material.Metal)
	Make.box(machine, "ExhaustStack", Vector3.new(1.2, 6, 1.2), Vector3.new(4.4, FLOOR + 8, -44), Make.RUST, Enum.Material.CorrodedMetal)
	Make.box(machine, "FuelTank", Vector3.new(3, 2.4, 3), Vector3.new(-3, FLOOR + 1.2, -44), Color3.fromRGB(72, 74, 60), Enum.Material.CorrodedMetal)

	local flywheel = Make.box(machine, "Flywheel", Vector3.new(4, 4, 1), Vector3.new(5.2, FLOOR + 3, -38), Make.IRON, Enum.Material.Metal)
	flywheel.CFrame = CFrame.new(5.2, FLOOR + 3, -38) * CFrame.Angles(0, math.rad(90), 0)

	-- The handle sits on the wheel's east face, so the wheel is not floating
	-- free of the generator block.
	local crankHandle = Make.box(machine, "CrankHandle", Vector3.new(0.4, 3.4, 0.4), Vector3.new(5.9, FLOOR + 3, -37), Make.RUST, Enum.Material.Metal)
	Make.prompt(crankHandle, {
		tag = "CrankGenerator",
		action = "Crank engine",
		object = "Generator",
		hold = Config.Generator.CrankHold,
		distance = 8,
		data = { Crank = true },
	})

	-- Breaker panel on the west wall. The panel, its door and the socket all
	-- sit on the wall face at x = -5.5 instead of hanging in the room.
	local panel = Make.box(machine, "BreakerPanel", Vector3.new(0.5, 5, 4), Vector3.new(-5.3, FLOOR + 4.5, -36), Color3.fromRGB(52, 58, 56), Enum.Material.Metal)
	Make.box(machine, "PanelDoor", Vector3.new(0.2, 4.6, 3.6), Vector3.new(-4.95, FLOOR + 4.5, -36), Color3.fromRGB(62, 70, 66), Enum.Material.CorrodedMetal)
	Make.prompt(panel, {
		tag = "InspectBreaker",
		action = "Inspect panel",
		object = "Breaker Panel",
		distance = 8,
		data = { Inspect = true },
	})

	local fuseSocket = Make.box(machine, "FuseSocket", Vector3.new(0.4, 1.2, 1.2), Vector3.new(-4.8, FLOOR + 5.4, -36), Make.BRASS, Enum.Material.Metal)
	local fusePrompt = Make.prompt(fuseSocket, {
		tag = "InstallFuse",
		action = "Fit fuse",
		object = "Main Fuse Socket",
		distance = 8,
		data = { Fuse = true },
	})
	fusePrompt.Enabled = false

	-- Fuel valve on the tank top. The line lies on the tank, so the valve is
	-- not standing in the air and not inside the generator block.
	Make.box(machine, "FuelLine", Vector3.new(3, 0.4, 0.4), Vector3.new(-3, FLOOR + 2.4, -44), Make.RUST, Enum.Material.Metal)
	local valve = Make.box(machine, "FuelValve", Vector3.new(0.4, 2.2, 2.2), Vector3.new(-3, FLOOR + 3.4, -44), Make.RUST, Enum.Material.CorrodedMetal)
	valve.Shape = Enum.PartType.Cylinder
	local valvePrompt = Make.prompt(valve, {
		tag = "PrimeFuel",
		action = "Open valve",
		object = "Fuel Valve",
		hold = Config.Generator.ValveHold,
		distance = 8,
		data = { Valve = true },
	})
	valvePrompt.Enabled = false

	-- Machinery card clipped inside the breaker panel door.
	local card = Make.box(machine, "MachineryCard", Vector3.new(0.1, 2.6, 2), Vector3.new(-4.8, FLOOR + 3.3, -37), Color3.fromRGB(200, 192, 170), Enum.Material.SmoothPlastic)
	Make.prompt(card, {
		tag = "ReadDoc",
		action = "Read",
		object = "Machinery Card",
		data = { DocId = "doc_machinery_card" },
	})

	-- Pipe run along the north wall, for silhouette. It touches the wall face.
	Make.box(machine, "PipeRun", Vector3.new(17, 0.6, 0.6), Vector3.new(5, FLOOR + 7.8, -47.2), Make.RUST, Enum.Material.Metal)
	for i = 0, 3 do
		Make.box(machine, "PipeBracket", Vector3.new(0.3, 1.2, 0.6), Vector3.new(-2 + i * 5, FLOOR + 7, -47.2), Make.IRON, Enum.Material.Metal)
	end

	-- Locked stair door to the lantern room. Chapter 3.
	local stairDoor = Make.box(machine, "LanternStairDoor", Vector3.new(4, 7, 0.3), Vector3.new(8, FLOOR + 3.5, -47.4), Make.IRON, Enum.Material.CorrodedMetal)
	local stairSign = Make.box(machine, "StairSign", Vector3.new(4, 1.2, 0.2), Vector3.new(8, FLOOR + 7.8, -47.3), Make.PAINT, Enum.Material.WoodPlanks)
	Make.display(stairSign, "LANTERN - NO ENTRY", Enum.NormalId.Back, Color3.fromRGB(30, 30, 30))
	Make.prompt(stairDoor, {
		tag = "LockedDoor",
		action = "Try",
		object = "Lantern Stair",
		data = { Message = "Locked." },
	})

	---------------------------------------------------------------- radio room
	local radio = Instance.new("Folder")
	radio.Name = "RadioRoom"
	radio.Parent = station

	local console = Make.box(radio, "RadioConsole", Vector3.new(8, 4.4, 3), Vector3.new(24, FLOOR + 2.2, -46), Color3.fromRGB(64, 66, 58), Enum.Material.Metal)
	Make.box(radio, "ConsoleTop", Vector3.new(8.4, 0.3, 3.4), Vector3.new(24, FLOOR + 4.5, -46), Make.WET_OAK, Enum.Material.WoodPlanks)

	local displayPart = Make.box(radio, "RadioDisplay", Vector3.new(4, 1.6, 0.2), Vector3.new(24, FLOOR + 3.6, -44.4), Color3.fromRGB(24, 28, 28), Enum.Material.SmoothPlastic)
	local readout = Make.display(displayPart, "SET  -  OFF\n87.0 MHz", Enum.NormalId.Back, Color3.fromRGB(255, 120, 70))

	local powerSwitch = Make.box(radio, "RadioSwitch", Vector3.new(1, 1, 0.6), Vector3.new(27, FLOOR + 4.7, -45.4), Make.IRON, Enum.Material.Metal)
	local powerPrompt = Make.prompt(powerSwitch, {
		tag = "RadioPower",
		action = "Switch on",
		object = "Radio Set",
		distance = 8,
		data = { Power = true },
	})
	powerPrompt.Enabled = false -- needs the generator

	-- A disc on the front face of the console: cylinder axis along Z, so the
	-- disc reads from the room and does not sit inside the cabinet.
	local dial = Make.box(radio, "RadioDial", Vector3.new(0.4, 2, 2), Vector3.new(21, FLOOR + 3.4, -44.3), Make.BRASS, Enum.Material.Metal)
	dial.Shape = Enum.PartType.Cylinder
	dial.CFrame = CFrame.new(21, FLOOR + 3.4, -44.3) * CFrame.Angles(0, math.rad(90), 0)
	local dialPrompt = Make.prompt(dial, {
		tag = "RadioTune",
		action = "Turn dial",
		object = "Tuning Dial",
		hold = 0.6,
		distance = 8,
		data = { Tune = true },
	})
	dialPrompt.Enabled = false

	local speaker = Make.box(radio, "RadioSpeaker", Vector3.new(2.4, 2.4, 0.6), Vector3.new(29, FLOOR + 4.4, -45.6), Color3.fromRGB(48, 46, 42), Enum.Material.Fabric)
	speaker.CanCollide = false

	-- Desk with the two radio room documents.
	local desk = Make.box(radio, "RadioDesk", Vector3.new(5, 0.4, 3), Vector3.new(18, FLOOR + 3, -40), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.surface(desk, "WetWood")
	for _, offset in ipairs({ Vector3.new(-2.2, 0, -1.2), Vector3.new(2.2, 0, -1.2), Vector3.new(-2.2, 0, 1.2), Vector3.new(2.2, 0, 1.2) }) do
		Make.box(radio, "DeskLeg", Vector3.new(0.3, 2.8, 0.3), desk.Position + offset + Vector3.new(0, -1.5, 0), Make.WET_OAK, Enum.Material.WoodPlanks)
	end

	local logPage = Make.box(radio, "LogPage", Vector3.new(2, 0.1, 2.2), Vector3.new(16.7, FLOOR + 3.26, -40), Color3.fromRGB(198, 190, 168), Enum.Material.SmoothPlastic)
	logPage.CFrame = CFrame.new(16.7, FLOOR + 3.26, -40) * CFrame.Angles(0, math.rad(12), 0)
	Make.prompt(logPage, {
		tag = "ReadDoc",
		action = "Read",
		object = "Torn Log Page",
		data = { DocId = "doc_log_page" },
	})

	local doctorNote = Make.box(radio, "DoctorNote", Vector3.new(1.8, 0.1, 2), Vector3.new(19.2, FLOOR + 3.26, -40), Color3.fromRGB(206, 200, 180), Enum.Material.SmoothPlastic)
	doctorNote.CFrame = CFrame.new(19.2, FLOOR + 3.26, -40) * CFrame.Angles(0, math.rad(-24), 0)
	Make.prompt(doctorNote, {
		tag = "ReadDoc",
		action = "Read",
		object = "Physician's Note",
		data = { DocId = "doc_doctor_note" },
	})

	local stool = Make.box(radio, "Stool", Vector3.new(1.6, 0.4, 1.6), Vector3.new(23, FLOOR + 2.4, -42.4), Make.WET_OAK, Enum.Material.WoodPlanks)
	Make.box(radio, "StoolLeg", Vector3.new(0.3, 2.2, 0.3), stool.Position + Vector3.new(0, -1.3, 0), Make.WET_OAK, Enum.Material.WoodPlanks)

	-- Cable running from the set up through the ceiling toward the aerial.
	Make.box(radio, "RadioCable", Vector3.new(0.15, 12, 0.15), Vector3.new(27.8, FLOOR + 7, -47.2), Make.IRON, Enum.Material.Metal)

	-- Aerial mast outside the radio room, on its own rock plinth in the sea.
	Make.box(station, "AerialBase", Vector3.new(3, 4, 3), Vector3.new(30, 2, -52), Make.ROCK, Enum.Material.Rock)
	Make.box(station, "AerialMast", Vector3.new(0.6, 30, 0.6), Vector3.new(30, FLOOR + 15, -52), Make.RUST, Enum.Material.CorrodedMetal)

	----------------------------------------------------------------- detail
	-- Decoration pass. Every part in this block is non-collidable, so it can
	-- never block a route, a doorway, a prompt or the Keeper's path. The cold
	-- 1981 palette: grey stone, grey-blue steel, dark green iron, rust, wet
	-- timber, aged brass, dirty enamel. Nothing pure white or pure black.
	local detail = Instance.new("Folder")
	detail.Name = "Detail"
	detail.Parent = station

	local STONE = Make.STONE
	local IRON = Make.IRON
	local RUST = Make.RUST
	local BRASS = Make.BRASS
	local SALT = Color3.fromRGB(150, 148, 138)
	local ENAMEL = Color3.fromRGB(96, 100, 94)
	local SOOT = Color3.fromRGB(52, 50, 46)

	local function deco(parent, name, size, position, color, material)
		local part = Make.box(parent, name, size, position, color, material)
		part.CanCollide = false
		return part
	end

	local function decoCF(parent, name, size, cframe, color, material)
		local part = Make.part(parent, name, size, cframe, color, material)
		part.CanCollide = false
		return part
	end

	--- A short cylinder standing on its end (axis Y), not collidable.
	local function disc(parent, name, radius, thickness, position, color, material)
		local part = decoCF(parent, name, Vector3.new(thickness, radius * 2, radius * 2), CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)), color, material)
		part.Shape = Enum.PartType.Cylinder
		return part
	end

	--- A ring of short pipes in the plane whose normal is `axis` ("X", "Y", "Z").
	local function ring(parent, name, centre, radius, axis, segments, tube, color)
		local function point(t)
			if axis == "X" then
				return Vector3.new(centre.X, centre.Y + radius * math.cos(t), centre.Z + radius * math.sin(t))
			elseif axis == "Z" then
				return Vector3.new(centre.X + radius * math.cos(t), centre.Y + radius * math.sin(t), centre.Z)
			end
			return Vector3.new(centre.X + radius * math.cos(t), centre.Y, centre.Z + radius * math.sin(t))
		end
		for i = 0, segments - 1 do
			local a = 2 * math.pi * i / segments
			local b = 2 * math.pi * (i + 1) / segments
			Make.pipe(parent, string.format("%s%02d", name, i + 1), point(a), point(b), tube, color or IRON, Enum.Material.Metal)
		end
	end

	-- ------------------------------------------------------------- outside stone
	-- A stone plinth course, 1.4 high and proud of the wall, skipping the door.
	local function courseX(name, x0, x1, z, y, height, depth, width, skipFrom, skipTo)
		local count = math.max(1, math.floor((x1 - x0) / width))
		local step = (x1 - x0) / count
		for i = 1, count do
			local x = x0 + step * (i - 0.5)
			if not (skipFrom and x > skipFrom and x < skipTo) then
				deco(detail, string.format("%s%02d", name, i), Vector3.new(step - 0.07, height, depth), Vector3.new(x, y, z), Make.tone(STONE, i), Enum.Material.Slate)
			end
		end
	end
	local function courseZ(name, z0, z1, x, y, height, depth, width)
		local count = math.max(1, math.floor((z1 - z0) / width))
		local step = (z1 - z0) / count
		for i = 1, count do
			local z = z0 + step * (i - 0.5)
			deco(detail, string.format("%s%02d", name, i), Vector3.new(depth, height, step - 0.07), Vector3.new(x, y, z), Make.tone(STONE, i + 2), Enum.Material.Slate)
		end
	end

	courseX("PlinthSouth", -6.2, 34.2, -7.22, 4.7, 1.4, 0.55, 2.1, 3.4, 10.6)
	courseX("PlinthNorth", -6.2, 34.2, -48.78, 4.7, 1.4, 0.55, 2.1)
	courseZ("PlinthWest", -48.4, -7.6, -6.78, 4.7, 1.4, 0.55, 2.1)
	courseZ("PlinthEast", -48.4, -7.6, 34.78, 4.7, 1.4, 0.55, 2.1)
	courseX("DripSouth", -6.2, 34.2, -7.3, 13.3, 0.5, 0.42, 3.3)
	courseX("DripNorth", -6.2, 34.2, -48.7, 13.3, 0.5, 0.42, 3.3)
	courseZ("DripWest", -48.4, -7.6, -6.7, 13.3, 0.5, 0.42, 3.3)
	courseZ("DripEast", -48.4, -7.6, 34.7, 13.3, 0.5, 0.42, 3.3)

	-- Quoins at the four outside corners, long and short blocks alternating.
	local corners = {
		{ fx = 34.5, fz = -7.5, sx = 1, sz = 1 },
		{ fx = 34.5, fz = -48.5, sx = 1, sz = -1 },
		{ fx = -6.5, fz = -7.5, sx = -1, sz = 1 },
		{ fx = -6.5, fz = -48.5, sx = -1, sz = -1 },
	}
	for ci, corner in ipairs(corners) do
		for row = 0, 9 do
			local y = 4.4 + row * 0.62
			local longA = row % 2 == 0
			local lenA = longA and 1.5 or 0.9
			local lenB = longA and 0.9 or 1.5
			deco(detail, string.format("QuoinA%d_%d", ci, row), Vector3.new(0.6, 0.56, lenA), Vector3.new(corner.fx + corner.sx * 0.17, y, corner.fz - corner.sz * (lenA / 2)), Make.tone(STONE, row + 1), Enum.Material.Slate)
			deco(detail, string.format("QuoinB%d_%d", ci, row), Vector3.new(lenB, 0.56, 0.6), Vector3.new(corner.fx - corner.sx * (lenB / 2), y, corner.fz + corner.sz * 0.17), Make.tone(STONE, row + 2), Enum.Material.Slate)
		end
	end

	-- Salt bloom low on the outside walls, and wet stone at the door.
	for i, x in ipairs({ -3.0, 6.5, 15.0, 24.0, 31.0 }) do
		deco(detail, "SaltBloom" .. i, Vector3.new(1.7, 0.5, 0.06), Vector3.new(x, 5.05, -6.93), SALT, Enum.Material.Slate)
	end
	deco(detail, "DoorWetPatch", Vector3.new(5.2, 0.06, 2.4), Vector3.new(7, 4.44, -6.3), Color3.fromRGB(38, 40, 40), Enum.Material.SmoothPlastic)

	-- --------------------------------------------------------------- hall windows
	-- Stone surround, frame, two mullions, a projecting sill and a drip bead.
	for wi, x in ipairs({ 2, 30 }) do
		deco(detail, "WindowLintel" .. wi, Vector3.new(6.0, 0.9, 0.5), Vector3.new(x, 12.45, -7.6), Make.tone(STONE, wi), Enum.Material.Slate)
		deco(detail, "WindowSillStone" .. wi, Vector3.new(6.0, 0.9, 0.5), Vector3.new(x, 7.55, -7.6), Make.tone(STONE, wi + 1), Enum.Material.Slate)
		deco(detail, "WindowJambA" .. wi, Vector3.new(0.9, 4.0, 0.5), Vector3.new(x - 2.55, 10, -7.6), Make.tone(STONE, wi + 2), Enum.Material.Slate)
		deco(detail, "WindowJambB" .. wi, Vector3.new(0.9, 4.0, 0.5), Vector3.new(x + 2.55, 10, -7.6), Make.tone(STONE, wi + 3), Enum.Material.Slate)
		deco(detail, "WindowSill" .. wi, Vector3.new(6.6, 0.26, 1.1), Vector3.new(x, 7.0, -7.85), Color3.fromRGB(88, 92, 90), Enum.Material.Slate)
		deco(detail, "WindowDrip" .. wi, Vector3.new(5.8, 0.16, 0.22), Vector3.new(x, 6.8, -8.3), Color3.fromRGB(78, 82, 80), Enum.Material.Slate)
		deco(detail, "WindowFrameTop" .. wi, Vector3.new(3.7, 0.2, 0.3), Vector3.new(x, 11.9, -7.58), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowFrameBottom" .. wi, Vector3.new(3.7, 0.2, 0.3), Vector3.new(x, 8.1, -7.58), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowFrameA" .. wi, Vector3.new(0.2, 3.7, 0.3), Vector3.new(x - 1.85, 10, -7.58), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowFrameB" .. wi, Vector3.new(0.2, 3.7, 0.3), Vector3.new(x + 1.85, 10, -7.58), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowMullionA" .. wi, Vector3.new(0.16, 3.6, 0.24), Vector3.new(x - 0.62, 10, -7.56), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowMullionB" .. wi, Vector3.new(0.16, 3.6, 0.24), Vector3.new(x + 0.62, 10, -7.56), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowTransom" .. wi, Vector3.new(3.7, 0.16, 0.24), Vector3.new(x, 10, -7.56), ENAMEL, Enum.Material.WoodPlanks)
		deco(detail, "WindowGrime" .. wi, Vector3.new(3.5, 3.5, 0.08), Vector3.new(x, 10, -7.45), Color3.fromRGB(62, 68, 64), Enum.Material.SmoothPlastic)
		deco(detail, "WindowRustStreak" .. wi, Vector3.new(0.34, 1.7, 0.14), Vector3.new(x - 1.4, 6.1, -7.4), RUST, Enum.Material.CorrodedMetal)
	end

	-- ----------------------------------------------------------------- front door
	-- Dressed jambs, a stone lintel, a worn threshold and the ironwork on the leaf.
	deco(detail, "DoorJambA", Vector3.new(0.9, 7.4, 1.5), Vector3.new(3.55, 7.5, -8.05), Make.tone(STONE, 2), Enum.Material.Slate)
	deco(detail, "DoorJambB", Vector3.new(0.9, 7.4, 1.5), Vector3.new(10.45, 7.5, -8.05), Make.tone(STONE, 3), Enum.Material.Slate)
	deco(detail, "DoorLintel", Vector3.new(7.4, 0.8, 1.5), Vector3.new(7, 10.9, -8.05), Make.tone(STONE, 1), Enum.Material.Slate)
	deco(detail, "DoorThreshold", Vector3.new(6.0, 0.1, 1.3), Vector3.new(7, 4.04, -8.0), Make.WET_OAK, Enum.Material.WoodPlanks)
	for hi = 1, 3 do
		local y = 4.9 + (hi - 1) * 1.9
		Make.pipe(detail, "DoorHingeBarrel" .. hi, Vector3.new(4.2, y, -7.75), Vector3.new(4.2, y + 0.55, -7.75), 0.16, IRON, Enum.Material.Metal)
		Make.pipe(detail, "DoorHingePin" .. hi, Vector3.new(4.2, y - 0.06, -7.75), Vector3.new(4.2, y + 0.61, -7.75), 0.06, Color3.fromRGB(74, 70, 62), Enum.Material.Metal)
		deco(detail, "DoorHingePlate" .. hi, Vector3.new(0.06, 0.42, 0.5), Vector3.new(4.03, y + 0.27, -7.55), IRON, Enum.Material.Metal)
	end
	deco(detail, "DoorRingPlate", Vector3.new(0.05, 0.6, 0.6), Vector3.new(4.02, 7.3, -3.2), Color3.fromRGB(84, 78, 62), Enum.Material.Metal)
	Make.pipe(detail, "DoorRingBoss", Vector3.new(4.03, 7.3, -3.2), Vector3.new(3.84, 7.3, -3.2), 0.1, BRASS, Enum.Material.Metal)
	ring(detail, "DoorRing", Vector3.new(3.86, 7.3, -3.2), 0.3, "X", 8, 0.055, Color3.fromRGB(96, 90, 74))
	deco(detail, "DoorKickPlate", Vector3.new(0.06, 1.3, 4.8), Vector3.new(4.02, 4.78, -5.2), RUST, Enum.Material.CorrodedMetal)
	deco(detail, "DoorBoltPlate", Vector3.new(0.05, 0.34, 0.6), Vector3.new(4.02, 10.3, -3.0), IRON, Enum.Material.Metal)
	deco(detail, "DoorBoltBar", Vector3.new(0.09, 0.18, 0.85), Vector3.new(4.02, 10.3, -2.55), Color3.fromRGB(104, 108, 104), Enum.Material.Metal)
	deco(detail, "DoorCoatHook", Vector3.new(0.14, 0.14, 0.5), Vector3.new(2.5, 9.1, -8.36), IRON, Enum.Material.Metal)
	deco(detail, "DoorCoatHookArm", Vector3.new(0.12, 0.3, 0.12), Vector3.new(2.5, 8.95, -8.14), IRON, Enum.Material.Metal)

	-- -------------------------------------------------------------- machine room
	-- Real grating on the deck: slats, bearers and fixing bolts, level with 4.2.
	for i = 0, 25 do
		local z = -47.2 + i * 0.64
		deco(machine, string.format("GrateSlat%02d", i + 1), Vector3.new(17.6, 0.12, 0.34), Vector3.new(4, 4.16, z), Color3.fromRGB(58, 62, 64), Enum.Material.DiamondPlate)
	end
	deco(machine, "GrateRailA", Vector3.new(0.22, 0.2, 17.0), Vector3.new(-4.9, 4.16, -39), Color3.fromRGB(72, 76, 76), Enum.Material.Metal)
	deco(machine, "GrateRailB", Vector3.new(0.22, 0.2, 17.0), Vector3.new(12.9, 4.16, -39), Color3.fromRGB(72, 76, 76), Enum.Material.Metal)
	for i, z in ipairs({ -47.4, -42.2, -36.0, -30.6 }) do
		deco(machine, "GrateBearer" .. i, Vector3.new(17.8, 0.18, 0.3), Vector3.new(4, 4.14, z), Color3.fromRGB(64, 68, 68), Enum.Material.Metal)
	end
	for i = 0, 7 do
		local x = -4.4 + i * 2.4
		Make.rivets(machine, "GrateBolt" .. i, Vector3.new(x, 4.24, -47.0), Vector3.new(x, 4.24, -30.9), 4, 0.075, Color3.fromRGB(96, 100, 98))
	end

	-- Pipes on the north wall, clipped with collars, with a valve wheel.
	-- The low run stops either side of the sealed stair door, which is 4 wide.
	Make.pipe(machine, "WallPipeLowA", Vector3.new(-4.6, 9.4, -47.2), Vector3.new(5.7, 9.4, -47.2), 0.3, RUST, Enum.Material.CorrodedMetal)
	Make.pipe(machine, "WallPipeLowB", Vector3.new(10.3, 9.4, -47.2), Vector3.new(13.2, 9.4, -47.2), 0.3, RUST, Enum.Material.CorrodedMetal)
	for i, x in ipairs({ -4.0, -1.0, 2.0, 5.0, 11.0, 12.9 }) do
		Make.pipe(machine, "WallPipeCollar" .. i, Vector3.new(x, 9.4, -47.6), Vector3.new(x, 9.4, -46.75), 0.4, IRON, Enum.Material.Metal)
		deco(machine, "WallPipeSaddle" .. i, Vector3.new(0.22, 0.62, 0.2), Vector3.new(x, 9.7, -47.42), IRON, Enum.Material.Metal)
	end
	for i = 0, 5 do
		local x = -3.0 + i * 3.2
		Make.pipe(machine, "PipeClip" .. i, Vector3.new(x, 11.5, -47.6), Vector3.new(x, 11.5, -46.75), 0.4, IRON, Enum.Material.Metal)
	end
	Make.pipe(machine, "ValveRiser", Vector3.new(12, 11.8, -47.2), Vector3.new(12, 9.2, -47.2), 0.26, RUST, Enum.Material.CorrodedMetal)
	Make.pipe(machine, "ValveElbow", Vector3.new(12, 11.8, -47.2), Vector3.new(12.9, 11.8, -47.2), 0.3, RUST, Enum.Material.CorrodedMetal)
	Make.pipe(machine, "ValveStem", Vector3.new(12, 9.3, -47.2), Vector3.new(12, 9.3, -46.4), 0.12, BRASS, Enum.Material.Metal)
	ring(machine, "ValveWheel", Vector3.new(12, 9.3, -46.4), 0.85, "Z", 8, 0.09, Color3.fromRGB(104, 66, 44))
	for i = 1, 4 do
		local a = math.pi * 2 * (i - 1) / 4
		Make.pipe(machine, "ValveSpoke" .. i, Vector3.new(12, 9.3, -46.4), Vector3.new(12 + 0.82 * math.cos(a), 9.3 + 0.82 * math.sin(a), -46.4), 0.065, Color3.fromRGB(104, 66, 44), Enum.Material.Metal)
	end
	Make.pipe(machine, "ValveHub", Vector3.new(12, 9.3, -46.55), Vector3.new(12, 9.3, -46.3), 0.17, BRASS, Enum.Material.Metal)

	-- Conduit run along the west wall, with saddles and junction boxes.
	Make.pipe(machine, "Conduit", Vector3.new(-5.35, 6.4, -12), Vector3.new(-5.35, 6.4, -46), 0.12, Color3.fromRGB(58, 58, 54), Enum.Material.Metal)
	Make.pipe(machine, "ConduitRiser", Vector3.new(-5.35, 6.4, -46), Vector3.new(-5.35, 11.2, -46), 0.12, Color3.fromRGB(58, 58, 54), Enum.Material.Metal)
	for i = 0, 7 do
		deco(machine, "ConduitSaddle" .. i, Vector3.new(0.3, 0.44, 0.18), Vector3.new(-5.3, 6.4, -14 - i * 4), IRON, Enum.Material.Metal)
	end
	for i, z in ipairs({ -18, -30, -42 }) do
		deco(machine, "JunctionBox" .. i, Vector3.new(0.5, 0.8, 0.8), Vector3.new(-5.3, 6.4, z), Color3.fromRGB(72, 74, 68), Enum.Material.Metal)
		Make.rivets(machine, "JunctionScrew" .. i, Vector3.new(-5.02, 6.7, z - 0.28), Vector3.new(-5.02, 6.1, z - 0.28), 2, 0.07, Color3.fromRGB(126, 120, 108))
	end

	-- Fuse board ironwork on the breaker panel: hinges, latch, carriers, label.
	for hi = 1, 2 do
		local z = -37.6
		Make.pipe(machine, "PanelHinge" .. hi, Vector3.new(-4.84, 6.5 + hi * 1.9, z), Vector3.new(-4.84, 7.05 + hi * 1.9, z), 0.13, IRON, Enum.Material.Metal)
	end
	deco(machine, "PanelLatch", Vector3.new(0.16, 0.5, 0.3), Vector3.new(-4.8, 8.5, -34.4), BRASS, Enum.Material.Metal)
	deco(machine, "PanelLabelPlate", Vector3.new(0.06, 0.5, 2.6), Vector3.new(-4.79, 10.4, -36), BRASS, Enum.Material.Metal)
	Make.rivets(machine, "PanelLabelScrew", Vector3.new(-4.75, 10.4, -37.1), Vector3.new(-4.75, 10.4, -34.9), 2, 0.07, Color3.fromRGB(126, 120, 108))
	for row = 1, 3 do
		for column = 1, 2 do
			local y = 9.6 - row * 0.7
			local z = -35.7 + (column - 1) * 0.9
			Make.pipe(machine, string.format("FuseCap%d%d", row, column), Vector3.new(-4.86, y, z), Vector3.new(-4.66, y, z), 0.17, BRASS, Enum.Material.Metal)
			deco(machine, string.format("FuseCarrier%d%d", row, column), Vector3.new(0.08, 0.6, 0.22), Vector3.new(-4.82, y, z), Color3.fromRGB(70, 66, 58), Enum.Material.SmoothPlastic)
		end
	end
	Make.rivets(machine, "PanelBolt", Vector3.new(-4.82, 6.35, -37.5), Vector3.new(-4.82, 6.35, -34.5), 4, 0.08, Color3.fromRGB(104, 100, 92))

	-- ---------------------------------------------------------------- radio room
	deco(radio, "RadioWallBoard", Vector3.new(7.0, 2.4, 0.18), Vector3.new(24, 9.6, -47.36), Color3.fromRGB(58, 62, 58), Enum.Material.SmoothPlastic)
	deco(radio, "RadioWallBoardRim", Vector3.new(7.2, 0.14, 0.24), Vector3.new(24, 10.85, -47.34), Color3.fromRGB(78, 80, 72), Enum.Material.Metal)
	for i, x in ipairs({ 21, 23, 25, 27 }) do
		Make.pipe(radio, "ConduitDrop" .. i, Vector3.new(x, 8.4, -47.36), Vector3.new(x, 4.3, -47.36), 0.09, Color3.fromRGB(52, 52, 48), Enum.Material.Metal)
		deco(radio, "ConduitDropSaddle" .. i, Vector3.new(0.2, 0.18, 0.16), Vector3.new(x, 6.2, -47.42), IRON, Enum.Material.Metal)
	end
	local tray = Make.span(radio, "CableTrayRail", Vector3.new(20, 7.6, -47.15), Vector3.new(28, 7.6, -47.15), 0.12, 0.3, IRON, Enum.Material.Metal)
	tray.CanCollide = false
	for i = 0, 5 do
		deco(radio, "CableTrayRung" .. i, Vector3.new(0.5, 0.08, 0.18), Vector3.new(20.4 + i * 1.4, 7.75, -47.15), IRON, Enum.Material.Metal)
	end
	deco(radio, "HeadsetHook", Vector3.new(0.4, 0.12, 0.12), Vector3.new(33.25, 8.8, -44), BRASS, Enum.Material.Metal)
	Make.pipe(radio, "HeadsetCupA", Vector3.new(33.05, 8.55, -44.3), Vector3.new(32.8, 8.55, -44.3), 0.22, Color3.fromRGB(50, 48, 44), Enum.Material.SmoothPlastic)
	Make.pipe(radio, "HeadsetCupB", Vector3.new(33.05, 8.55, -43.7), Vector3.new(32.8, 8.55, -43.7), 0.22, Color3.fromRGB(50, 48, 44), Enum.Material.SmoothPlastic)
	Make.pipe(radio, "HeadsetBand", Vector3.new(33.2, 8.6, -44.3), Vector3.new(33.2, 9.0, -44.3), 0.05, Color3.fromRGB(70, 70, 66), Enum.Material.Metal)
	Make.pipe(radio, "HeadsetBandB", Vector3.new(33.2, 9.0, -44.3), Vector3.new(33.2, 8.6, -43.7), 0.05, Color3.fromRGB(70, 70, 66), Enum.Material.Metal)

	-- Chair by the console, worn seat, and the log book on the desk.
	deco(radio, "RadioChairSeat", Vector3.new(1.9, 0.24, 1.9), Vector3.new(29.6, 5.35, -43.4), Make.tone(Make.TIMBER, 2), Enum.Material.WoodPlanks)
	deco(radio, "RadioChairWorn", Vector3.new(1.3, 0.06, 1.3), Vector3.new(29.6, 5.49, -43.4), Color3.fromRGB(62, 56, 46), Enum.Material.Fabric)
	deco(radio, "RadioChairBack", Vector3.new(1.9, 2.0, 0.22), Vector3.new(29.6, 6.4, -44.25), Make.tone(Make.TIMBER, 2), Enum.Material.WoodPlanks)
	for i, offset in ipairs({ Vector3.new(-0.72, 0, -0.72), Vector3.new(0.72, 0, -0.72), Vector3.new(-0.72, 0, 0.72), Vector3.new(0.72, 0, 0.72) }) do
		deco(radio, "RadioChairLeg" .. i, Vector3.new(0.18, 1.05, 0.18), Vector3.new(29.6, 4.72, -43.4) + offset, Make.tone(Make.TIMBER, 3), Enum.Material.WoodPlanks)
	end
	deco(radio, "LogBook", Vector3.new(1.5, 0.14, 1.05), Vector3.new(18.8, 7.27, -40.9), Make.tone(Make.TIMBER, 1), Enum.Material.WoodPlanks)
	deco(radio, "LogBookPages", Vector3.new(1.34, 0.08, 0.92), Vector3.new(18.8, 7.37, -40.9), Color3.fromRGB(196, 190, 172), Enum.Material.SmoothPlastic)
	Make.pipe(radio, "Pencil", Vector3.new(17.5, 7.28, -40.5), Vector3.new(18.3, 7.28, -40.62), 0.06, Color3.fromRGB(150, 118, 60), Enum.Material.Wood)

	-- Window in the north wall of the radio room, two mullions, dirty glass.
	deco(radio, "RadioWindowLintel", Vector3.new(4.8, 0.7, 0.4), Vector3.new(30.5, 12.35, -47.55), Make.tone(STONE, 2), Enum.Material.Slate)
	deco(radio, "RadioWindowSill", Vector3.new(4.8, 0.7, 0.4), Vector3.new(30.5, 7.65, -47.55), Make.tone(STONE, 3), Enum.Material.Slate)
	deco(radio, "RadioWindowJambA", Vector3.new(0.7, 4.0, 0.4), Vector3.new(28.45, 10, -47.55), Make.tone(STONE, 4), Enum.Material.Slate)
	deco(radio, "RadioWindowJambB", Vector3.new(0.7, 4.0, 0.4), Vector3.new(32.55, 10, -47.55), Make.tone(STONE, 1), Enum.Material.Slate)
	deco(radio, "RadioWindowGlass", Vector3.new(3.6, 3.6, 0.1), Vector3.new(30.5, 10, -47.5), Color3.fromRGB(58, 66, 62), Enum.Material.Glass)
	deco(radio, "RadioWindowMullionA", Vector3.new(0.14, 3.7, 0.2), Vector3.new(30.5, 10, -47.42), ENAMEL, Enum.Material.WoodPlanks)
	deco(radio, "RadioWindowMullionB", Vector3.new(3.7, 0.14, 0.2), Vector3.new(30.5, 10, -47.42), ENAMEL, Enum.Material.WoodPlanks)
	deco(radio, "RadioWindowRim", Vector3.new(4.0, 0.16, 0.24), Vector3.new(30.5, 11.9, -47.42), ENAMEL, Enum.Material.WoodPlanks)

	-- ---------------------------------------------------------------------- hall
	-- Dado rail and skirting along every hall wall, stopping at the doors.
	local runs = {
		{ "South", "X", -8.39, -0.8, 9.4 },
		{ "South", "X", -8.39, 21.8, 23.4 },
		{ "East", "Z", 33.39, -12.2, 7.4 },
		{ "East", "Z", 33.39, -24.8, 9.4 },
		{ "West", "Z", -5.39, -19.0, 21.0 },
		{ "Rear", "X", -29.39, -2.3, 6.4 },
		{ "Rear", "X", -29.39, 14.0, 11.8 },
		{ "Rear", "X", -29.39, 30.3, 6.4 },
	}
	for i, run in ipairs(runs) do
		local axis, fixed, middle, length = run[2], run[3], run[4], run[5]
		if axis == "X" then
			deco(detail, "Dado" .. i, Vector3.new(length, 0.28, 0.2), Vector3.new(middle, 5.2, fixed), Make.tone(Make.TIMBER, 3), Enum.Material.WoodPlanks)
			deco(detail, "Skirting" .. i, Vector3.new(length, 0.34, 0.16), Vector3.new(middle, 4.17, fixed), Make.tone(Make.TIMBER, 1), Enum.Material.WoodPlanks)
		else
			deco(detail, "Dado" .. i, Vector3.new(0.2, 0.28, length), Vector3.new(fixed, 5.2, middle), Make.tone(Make.TIMBER, 3), Enum.Material.WoodPlanks)
			deco(detail, "Skirting" .. i, Vector3.new(0.16, 0.34, length), Vector3.new(fixed, 4.17, middle), Make.tone(Make.TIMBER, 1), Enum.Material.WoodPlanks)
		end
	end

	-- Coat rail on the west wall, with three hooks and their back plates.
	local coatRailA = Vector3.new(-5.38, 8.2, -13.2)
	local coatRailB = Vector3.new(-5.38, 8.2, -19.0)
	local railBar = Make.pipe(detail, "CoatRail", coatRailA, coatRailB, 0.09, Make.tone(Make.TIMBER, 4), Enum.Material.WoodPlanks)
	if railBar then
		railBar.CanCollide = false
	end
	for i = 0, 2 do
		local z = -14.2 - i * 2.0
		deco(detail, "CoatHookPlate" .. i, Vector3.new(0.18, 0.3, 0.3), Vector3.new(-5.36, 8.2, z), IRON, Enum.Material.Metal)
		Make.pipe(detail, "CoatHook" .. i, Vector3.new(-5.36, 8.2, z), Vector3.new(-5.0, 8.05, z), 0.06, IRON, Enum.Material.Metal)
	end

	-- Blank notice board on the rear wall, framed, no letters.
	Make.framePanel(detail, "HallNoticeBoard", Vector3.new(14, 8.9, -29.32), Vector3.new(0, 0, 1), 4.0, 2.6, 0.3, Color3.fromRGB(68, 60, 48), Make.tone(Make.TIMBER, 2), Enum.Material.WoodPlanks)
	Make.rivets(detail, "HallNoticeScrew", Vector3.new(12.2, 9.8, -29.24), Vector3.new(15.8, 9.8, -29.24), 2, 0.08, Color3.fromRGB(126, 120, 108))

	-- Two wall lamps in the hall. They are off: they are not on any circuit.
	for i, spot in ipairs({ { Vector3.new(-5.1, 9.6, -16), 1 }, { Vector3.new(33.1, 9.6, -24), -1 } }) do
		local p = spot[1]
		local out = spot[2]
		deco(detail, "HallLampBack" .. i, Vector3.new(0.16, 0.7, 0.7), p, IRON, Enum.Material.Metal)
		Make.pipe(detail, "HallLampArm" .. i, p, p + Vector3.new(out * 0.95, 0, 0), 0.07, IRON, Enum.Material.Metal)
		for s, spec in ipairs({ { 0.36, 0.06 }, { 0.54, -0.06 }, { 0.72, -0.18 } }) do
			disc(detail, "HallLampShade" .. i .. "_" .. s, spec[1], 0.09, p + Vector3.new(out * 0.95, spec[2], 0), ENAMEL, Enum.Material.SmoothPlastic)
		end
		local lampBulb = Make.box(detail, "HallLampBulb" .. i, Vector3.new(0.26, 0.26, 0.26), p + Vector3.new(out * 0.95, -0.32, 0), Color3.fromRGB(198, 190, 168), Enum.Material.SmoothPlastic)
		lampBulb.Shape = Enum.PartType.Ball
		lampBulb.CanCollide = false
		local lampLight = Make.light(lampBulb, "HallLampLight" .. i, lampBulb.Position, Color3.fromRGB(255, 196, 132), 26, 1.6)
		lampLight.Enabled = false
	end

	-- ------------------------------------------------------------------- mast
	-- Lattice foot, four stays with turnbuckles, insulators, rungs and a band.
	local mastFoot = Vector3.new(30, 4, -52)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
								Make.span(detail, string.format("MastLeg%d%d", sx, sz), Vector3.new(30 + sx * 1.35, 4.0, -52 + sz * 1.35), Vector3.new(30 + sx * 0.36, 8.2, -52 + sz * 0.36), 0.22, 0.22, IRON, Enum.Material.CorrodedMetal).CanCollide = false
			deco(detail, "MastFootPlate", Vector3.new(0.7, 0.2, 0.7), Vector3.new(30 + sx * 1.35, 4.12, -52 + sz * 1.35), Make.tone(Make.RUST_TONES, 2), Enum.Material.CorrodedMetal)
		end
	end
	for _, y in ipairs({ 5.4, 7.2 }) do
		Make.span(detail, "MastBraceA" .. math.floor(y), Vector3.new(30 - 1.1, y, -52 + 1.1), Vector3.new(30 + 1.1, y, -52 - 1.1), 0.14, 0.14, IRON, Enum.Material.CorrodedMetal).CanCollide = false
		Make.span(detail, "MastBraceB" .. math.floor(y), Vector3.new(30 - 1.1, y, -52 - 1.1), Vector3.new(30 + 1.1, y, -52 + 1.1), 0.14, 0.14, IRON, Enum.Material.CorrodedMetal).CanCollide = false
	end
	for i, sx in ipairs({ -1, 1 }) do
		for j, sz in ipairs({ -1, 1 }) do
			local anchor = Vector3.new(30 + sx * 1.5, 4.35, -52 + sz * 1.5)
			local head = Vector3.new(30, 26, -52)
			Make.pipe(detail, string.format("MastStay%d%d", sx, sz), anchor, head, 0.06, Color3.fromRGB(116, 120, 118), Enum.Material.Metal)
			Make.pipe(detail, string.format("MastTurnbuckle%d%d", sx, sz), anchor:Lerp(head, 0.18), anchor:Lerp(head, 0.28), 0.12, IRON, Enum.Material.Metal)
			deco(detail, string.format("MastAnchor%d%d", sx, sz), Vector3.new(0.55, 0.45, 0.55), anchor, Color3.fromRGB(84, 88, 90), Enum.Material.Concrete)
		end
	end
	for _, y in ipairs({ 8, 12, 16 }) do
		disc(detail, "MastInsulator", 0.44, 0.14, Vector3.new(30, y, -52), Color3.fromRGB(176, 172, 162), Enum.Material.SmoothPlastic)
	end
	Make.pipe(detail, "MastLadderRailA", Vector3.new(30.42, 8, -52.3), Vector3.new(30.42, 21, -52.3), 0.07, RUST, Enum.Material.CorrodedMetal)
	Make.pipe(detail, "MastLadderRailB", Vector3.new(30.42, 8, -51.7), Vector3.new(30.42, 21, -51.7), 0.07, RUST, Enum.Material.CorrodedMetal)
	for i = 0, 9 do
		local y = 8.4 + i * 1.38
		Make.pipe(detail, "MastRung" .. i, Vector3.new(30.42, y, -52.3), Vector3.new(30.42, y, -51.7), 0.055, RUST, Enum.Material.CorrodedMetal)
	end
	disc(detail, "MastBandRed", 0.4, 0.9, Vector3.new(30, 29.0, -52), Color3.fromRGB(122, 62, 48), Enum.Material.Metal)
	disc(detail, "MastBandPale", 0.4, 0.9, Vector3.new(30, 29.9, -52), Color3.fromRGB(168, 164, 150), Enum.Material.Metal)
	for i = 1, 4 do
		deco(detail, "MastRustStreak" .. i, Vector3.new(0.14, 1.8 + i * 0.4, 0.08), Vector3.new(30 + 0.3, 20.5 - i * 1.6, -52 + 0.3), Make.tone(Make.RUST_TONES, i), Enum.Material.CorrodedMetal)
	end

	-- ------------------------------------------------------------- weathering
	-- Scuffed paint and dust, so nothing looks new.
	deco(detail, "LockerScuff", Vector3.new(0.05, 1.4, 2.6), Vector3.new(33.44, 6.2, -12), Color3.fromRGB(78, 80, 74), Enum.Material.SmoothPlastic)
	deco(detail, "CounterScuff", Vector3.new(0.05, 1.1, 3.2), Vector3.new(27.72, 7.0, -20), Color3.fromRGB(64, 66, 60), Enum.Material.SmoothPlastic)
	for i, spot in ipairs({ Vector3.new(-4.15, 9.42, -16), Vector3.new(32.15, 9.42, -24), Vector3.new(2, 12.66, -40), Vector3.new(18, 12.66, -40) }) do
		deco(detail, "ShadeDust" .. i, Vector3.new(1.3, 0.05, 1.3), spot, Color3.fromRGB(70, 70, 64), Enum.Material.SmoothPlastic)
	end
	deco(detail, "SootAboveLamp", Vector3.new(1.0, 0.05, 1.0), Vector3.new(2, 13.94, -40), SOOT, Enum.Material.SmoothPlastic)

	refs.HallLights = hallLights
	refs.MachineLight = machineLight
	refs.RadioLight = radioLight
	refs.HallLantern = lanternBody
	refs.HallLanternLight = lanternLight
	refs.HallLanternPrompt = lanternBody:FindFirstChildOfClass("ProximityPrompt")

	refs.Generator = generator
	refs.CrankPrompt = crankHandle:FindFirstChildOfClass("ProximityPrompt")
	refs.CrankHandle = crankHandle
	refs.BreakerPrompt = panel:FindFirstChildOfClass("ProximityPrompt")
	refs.FusePrompt = fusePrompt
	refs.ValvePrompt = valvePrompt
	refs.Valve = valve

	refs.RadioPowerPrompt = powerPrompt
	refs.RadioDialPrompt = dialPrompt
	refs.RadioReadout = readout
	refs.RadioDial = dial
	refs.RadioSpeaker = speaker

	refs.HallCounter = counter
	refs.LockerDoor = lockerDoor
	refs.LockerDoorClosed = lockerDoorClosed
	refs.LockerDoorOpen = lockerDoorOpen
	refs.LockerLeaf = lockerLeaf
	refs.CrewDoor = crewDoor
	refs.HideSpots = {
		locker = {
			Label = "Hall Locker",
			Position = Vector3.new(32.8, FLOOR + 3, -12),
			Exit = Vector3.new(29.5, FLOOR + 2, -12),
		},
	}

	-- Where a player wakes up after the Keeper catches them.
	refs.HallCheckpoint = CFrame.new(7, FLOOR + 3.5, -11)
	refs.StationHallFolder = station

	-- The Keeper's walk through the hall, in order.
	refs.KeeperPath = {
		Vector3.new(4.5, FLOOR, -33),
		Vector3.new(8, FLOOR, -28),
		Vector3.new(14, FLOOR, -24),
		Vector3.new(20, FLOOR, -20),
		Vector3.new(24, FLOOR, -15),
		Vector3.new(16, FLOOR, -11),
		Vector3.new(7, FLOOR, -10),
		Vector3.new(4.5, FLOOR, -20),
		Vector3.new(4.5, FLOOR, -33),
	}
	refs.KeeperSpawn = CFrame.new(4.5, FLOOR, -33)
end

return Station
