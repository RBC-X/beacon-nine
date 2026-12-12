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
local function workLight(parent, name, position, color, range, brightness)
	local holder = Make.box(parent, name, Vector3.new(1.4, 0.3, 1.4), position, Color3.fromRGB(58, 52, 44), Enum.Material.Metal)
	Make.box(parent, name .. "Stem", Vector3.new(0.12, 1.4, 0.12), Vector3.new(position.X, position.Y + 0.8, position.Z), Make.IRON, Enum.Material.Metal)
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
		roomLight(station, "HallLightA", Vector3.new(6, CEIL - 0.6, -14), Color3.fromRGB(255, 214, 168), 26, 1.1),
		roomLight(station, "HallLightB", Vector3.new(20, CEIL - 0.6, -24), Color3.fromRGB(255, 214, 168), 26, 1.0),
	}
	local machineLight = roomLight(station, "MachineLight", Vector3.new(2, CEIL - 0.6, -34), Color3.fromRGB(210, 226, 210), 24, 1.0)
	local radioLight = roomLight(station, "RadioLight", Vector3.new(24, CEIL - 0.6, -39), Color3.fromRGB(255, 206, 150), 22, 1.1)

	-- Two lamps that do not need the generator. The machine room puzzle and
	-- the radio room documents must be readable before the power is on.
	workLight(station, "ShedWorkLight", Vector3.new(2, CEIL - 1.4, -40), Color3.fromRGB(255, 216, 172), 22, 1.5)
	workLight(station, "RadioWorkLight", Vector3.new(18, CEIL - 1.4, -40), Color3.fromRGB(255, 208, 158), 20, 1.4)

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
	local lanternLight = Make.light(lanternBody, "HallLanternLight", lanternBody.Position, Color3.fromRGB(255, 178, 96), 30, 1.6)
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

	Make.box(locker, "LockerBack", Vector3.new(0.3, 8.5, 4.4), Vector3.new(33.6, FLOOR + 4.25, -12), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerSideA", Vector3.new(3.2, 8.5, 0.3), Vector3.new(32, FLOOR + 4.25, -14.2), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerSideB", Vector3.new(3.2, 8.5, 0.3), Vector3.new(32, FLOOR + 4.25, -9.8), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)
	Make.box(locker, "LockerTop", Vector3.new(3.4, 0.3, 4.6), Vector3.new(32, FLOOR + 8.65, -12), Color3.fromRGB(62, 72, 66), Enum.Material.CorrodedMetal)

	local lockerDoor = Make.box(locker, "LockerDoor", Vector3.new(0.25, 8.2, 4.2), Vector3.new(30.6, FLOOR + 4.1, -12), Color3.fromRGB(70, 78, 70), Enum.Material.CorrodedMetal)
	local lockerDoorClosed = CFrame.new(30.6, FLOOR + 4.1, -12)
	local lockerDoorOpen = CFrame.new(30.6, FLOOR + 4.1, -14.1) * CFrame.Angles(0, math.rad(-95), 0)
	lockerDoor.CFrame = lockerDoorOpen
	lockerDoor.CanCollide = false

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

	-- Sealed door: crew quarters. Chapter 2 opens it.
	local crewDoor = Make.box(station, "CrewQuartersDoor", Vector3.new(0.3, 7, 4), Vector3.new(33.6, FLOOR + 3.5, -18), Make.IRON, Enum.Material.CorrodedMetal)
	local crewDoorSign = Make.box(station, "CrewDoorSign", Vector3.new(0.2, 1.6, 4.4), Vector3.new(33.4, FLOOR + 7.6, -18), Make.PAINT, Enum.Material.WoodPlanks)
	Make.display(crewDoorSign, "CREW QUARTERS - SEALED 1981", Enum.NormalId.Left, Color3.fromRGB(30, 30, 30))
	Make.prompt(crewDoor, {
		tag = "LockedDoor",
		action = "Try",
		object = "Crew Quarters",
		data = { Message = "Sealed from the inside. The frame is screwed shut. (Chapter 2)" },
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
		data = { Message = "Padlocked, and the hasp is welded. The lantern room is Chapter 3." },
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
