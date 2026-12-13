--[[
	StudioTools.luau

	A test hook, for Studio only. It moves a player to a named point of the
	chain, so the next play test can check the chain without steering a
	character by hand. It can also print every player's position and the
	current stage once every two seconds.

	Nothing here runs in a live game. RunService:IsStudio() is checked when
	the module loads, again in init(), and again in every public function, so
	a live server loads the module and gets nothing back.

	Call it from the Studio command bar. The player's name is a string:

	  require(game.ServerScriptService.Server.Services.StudioTools).goto("Player1", "pump")

	The points are, in the order of the chain:

	  dock, boathouse door, pump, gully, station door, machine room, radio room

	  require(game.ServerScriptService.Server.Services.StudioTools).goto("Player1", "dock")
	  require(game.ServerScriptService.Server.Services.StudioTools).list()

	To watch a player move, turn the position print on and off:

	  game.ReplicatedStorage.State:SetAttribute("DebugPosition", true)
	  game.ReplicatedStorage.State:SetAttribute("DebugPosition", false)

	Every point puts the feet on the floor, one small step above it, so the
	character settles down onto the boards and never starts inside a wall. A
	teleport changes nothing else: no stage, no checkpoint, no item.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(script.Parent.Parent.GameState)

local StudioTools = {}

-- True only in Studio. Everything in this file is behind it.
local studio = RunService:IsStudio()

-- The named points. Each one is a position with the feet about three studs
-- above the walk surface, and the yaw that faces the interesting thing.
-- Coordinates are taken from the geometry in World/Dock, Boathouse, Path and
-- Station, not from memory.
StudioTools.POINTS = {
	["dock"] = { position = Vector3.new(0, 7, 86), yaw = 0 },
	["boathouse door"] = { position = Vector3.new(2, 7, 45), yaw = 90 },
	["pump"] = { position = Vector3.new(-22.5, 7, 45), yaw = 90 },
	["gully"] = { position = Vector3.new(6, 7.4, 34), yaw = 0 },
	["station door"] = { position = Vector3.new(7, 7.4, -3), yaw = 0 },
	["machine room"] = { position = Vector3.new(8, 7.3, -35), yaw = 90 },
	["radio room"] = { position = Vector3.new(20, 7.3, -36), yaw = -90 },
}

--- A platform-independent way to print one decimal place.
local function round1(value)
	return string.format("%.1f", value)
end

--- The stage as a number and as the text the player sees.
local function stageText()
	local stage = GameState.get("Stage") or 1
	return stage, (GameState.StageText and GameState.StageText[stage]) or ""
end

--- "x, y, z" to one decimal place.
local function positionText(position)
	return ("%s, %s, %s"):format(round1(position.X), round1(position.Y), round1(position.Z))
end

--- Accept "machine room", "Machine Room" or "machine_room".
local function normalisePoint(name)
	if type(name) ~= "string" then
		return nil
	end
	local key = string.lower(name)
	key = key:gsub("_", " ")
	key = key:gsub("%s+", " ")
	key = key:match("^%s*(.-)%s*$") or key
	if StudioTools.POINTS[key] then
		return key
	end
	return nil
end

--- Find a player by name, ignoring case.
local function findPlayer(playerName)
	if type(playerName) ~= "string" then
		return nil
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if string.lower(player.Name) == string.lower(playerName) then
			return player
		end
	end
	return nil
end

--- Move one player to a named point. Returns true when the player moved.
function StudioTools.teleport(playerName, pointName)
	if not studio then
		return false
	end

	local key = normalisePoint(pointName)
	if not key then
		print(("[BEACON NINE TEST] No point called %q. Try: %s"):format(tostring(pointName), StudioTools.pointList()))
		return false
	end

	local player = findPlayer(playerName)
	if not player then
		print(("[BEACON NINE TEST] No player called %q in this server."):format(tostring(playerName)))
		return false
	end

	local character = player.Character
	if not character or not character.PrimaryPart then
		print(("[BEACON NINE TEST] %s has no character yet. Try again in a moment."):format(player.Name))
		return false
	end

	local point = StudioTools.POINTS[key]
	local target = CFrame.new(point.position) * CFrame.Angles(0, math.rad(point.yaw), 0)
	character:PivotTo(target)

	-- Stop any fall the move started, so the character does not arrive mid air.
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Landed)
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	local stage, text = stageText()
	print(("[BEACON NINE TEST] %s -> %s at %s. Stage %d%s"):format(
		player.Name,
		key,
		root and positionText(root.Position) or "an unreadable point",
		stage,
		text ~= "" and (" (" .. text .. ")") or ""
	))
	return true
end

-- The command bar call is `.goto(...)`. It is the same function as teleport.
-- The brackets keep the name safe in any parser.
StudioTools["goto"] = StudioTools.teleport

--- Every point name on one line, for a printout or an error message.
function StudioTools.pointList()
	local names = {}
	for name in pairs(StudioTools.POINTS) do
		names[#names + 1] = name
	end
	table.sort(names)
	return table.concat(names, ", ")
end

--- Print every point and the current stage.
function StudioTools.list()
	if not studio then
		return false
	end
	local stage, text = stageText()
	print(("[BEACON NINE TEST] Stage %d%s"):format(stage, text ~= "" and (" (" .. text .. ")") or ""))
	local names = {}
	for name in pairs(StudioTools.POINTS) do
		names[#names + 1] = name
	end
	table.sort(names)
	for _, name in ipairs(names) do
		local point = StudioTools.POINTS[name]
		print(("[BEACON NINE TEST]   %-15s %s"):format(name, positionText(point.position)))
	end
	return true
end

--- True while the tester has asked for the position print.
local function debugOn()
	local state = ReplicatedStorage:FindFirstChild("State")
	return state ~= nil and state:GetAttribute("DebugPosition") == true
end

--- Print every player's position and the stage. One line per player.
function StudioTools.printPositions()
	if not studio then
		return
	end
	local stage = stageText()
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			print(("[BEACON NINE TEST] %s at %s. Stage %d"):format(player.Name, positionText(root.Position), stage))
		end
	end
end

--- Start the hook. Call once, from Bootstrap, after the systems start.
function StudioTools.init()
	if not studio then
		return
	end

	-- The attribute the print watches, created once in Studio so the tester
	-- can just set it to true.
	local state = ReplicatedStorage:FindFirstChild("State")
	if state and state:GetAttribute("DebugPosition") == nil then
		state:SetAttribute("DebugPosition", false)
	end

	print("[BEACON NINE TEST] Studio test hook ready. Points: " .. StudioTools.pointList())

	-- One cheap loop, two seconds apart. It only prints when asked, and it
	-- never touches game state.
	task.spawn(function()
		while true do
			task.wait(2)
			if debugOn() then
				StudioTools.printPositions()
			end
		end
	end)
end

return StudioTools
