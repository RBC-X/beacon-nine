--[[
	GameState.luau

	The one shared truth for the group. Anything here is server-authoritative
	and is copied to every client as an attribute on ReplicatedStorage.State.

	The client reads these attributes. It never writes them.

	Why attributes: a client can read them with almost no code, and the server
	stays the only thing that can change them.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = {}

GameState.Stage = {
	Landing = 1, -- on the dock
	Boathouse = 2, -- bilge pumped, fuse in hand
	Station = 3, -- inside the lower hall
	Power = 4, -- generator running
	Keeper = 5, -- survived the encounter
	Complete = 6, -- radio tuned, chapter over
}

GameState.StageText = {
	[1] = "Find the station log. Start at the boathouse.",
	[2] = "The fuse is in hand. Cross the gully to the station.",
	[3] = "Get the generator running.",
	[4] = "The radio set has power. Use it.",
	[5] = "Tune the radio and listen.",
	[6] = "Chapter 1 complete.",
}

-- Values written to ReplicatedStorage.State when the server starts.
local defaults = {
	Stage = 1,
	DocsCollected = "", -- comma separated document ids
	BurstsHeard = "", -- comma separated burst ids
	WaterDrained = false,
	FuseFound = false,
	FuseInstalled = false,
	FuelPrimed = false,
	GeneratorRunning = false,
	RadioPowered = false,
	RadioFrequency = 87,
	BridgeLatched = false,
	BeamMoved = false,
	KeeperSurvived = false,
	EncounterState = "Idle",
	Chapter1Complete = false,
}

local folder

-- Server only. Where a player wakes up after a catch or a respawn.
-- A co-op group shares this, so a late joiner lands where the group is.
GameState.checkpoint = CFrame.new(0, 8, 88)
GameState.checkpointName = "Dock"

local function stateFolder()
	if folder and folder.Parent then
		return folder
	end
	folder = ReplicatedStorage:FindFirstChild("State")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "State"
		folder.Parent = ReplicatedStorage
	end
	return folder
end

--- Write the starting values. Call once, before anything else reads state.
function GameState.init()
	local target = stateFolder()
	for key, value in pairs(defaults) do
		target:SetAttribute(key, value)
	end
end

function GameState.get(key)
	return stateFolder():GetAttribute(key)
end

function GameState.set(key, value)
	stateFolder():SetAttribute(key, value)
end

--- True when the value in a comma separated list contains id.
function GameState.hasId(listKey, id)
	local raw = stateFolder():GetAttribute(listKey)
	if type(raw) ~= "string" or raw == "" then
		return false
	end
	for piece in string.gmatch(raw, "[^,]+") do
		if piece == id then
			return true
		end
	end
	return false
end

--- Add an id to a comma separated list, keeping it sorted and unique.
function GameState.addId(listKey, id)
	if GameState.hasId(listKey, id) then
		return false
	end
	local raw = stateFolder():GetAttribute(listKey) or ""
	local list = {}
	for piece in string.gmatch(raw, "[^,]+") do
		table.insert(list, piece)
	end
	table.insert(list, id)
	table.sort(list)
	stateFolder():SetAttribute(listKey, table.concat(list, ","))
	return true
end

function GameState.countIds(listKey)
	local raw = stateFolder():GetAttribute(listKey)
	if type(raw) ~= "string" or raw == "" then
		return 0
	end
	local count = 0
	for _ in string.gmatch(raw, "[^,]+") do
		count += 1
	end
	return count
end

--- Raise the stage, but never lower it. Later chapters can call this too.
function GameState.reachStage(stage)
	if (GameState.get("Stage") or 1) < stage then
		GameState.set("Stage", stage)
	end
end

function GameState.setCheckpoint(cframe, name)
	GameState.checkpoint = cframe
	GameState.checkpointName = name or "Checkpoint"
end

function GameState.getCheckpoint()
	return GameState.checkpoint
end

return GameState
