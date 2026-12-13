--[[
	Net.luau

	One place for every RemoteEvent, so the client and the server never
	disagree about names.

	The server calls Net.initServer() once, which creates a folder called
	"Remotes" in ReplicatedStorage and one RemoteEvent for each name below.
	The client calls Net.client(name) and waits for the event to exist.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

Net.FOLDER_NAME = "Remotes"

-- Server -> client
-- Client -> server
Net.Events = {
	-- client tells the server what the player is doing
	"SetPosture", -- ("Walk" | "Sprint" | "Crouch")
	"SetFlashlight", -- (true/false) toggle request
	"RequestHide", -- (hideSpotId) player wants to hide
	"RequestUnhide", -- ()
	"RequestJournal", -- () opens nothing on the server; kept for future use

	-- server tells the client what happened
	"Subtitle", -- ({ Who = string, Text = string, Wait = number })
	"OpenEntry", -- (kind, id) show this document or burst in the journal
	"Notify", -- (text) small toast, e.g. "Added to journal"
	"PlaySound", -- ({ Key = string, Position = Vector3? })
	"Encounter", -- ({ State = string }) hud reaction to the Keeper
	"Fade", -- (alpha) 1 fades to black, 0 fades back in. The fall net uses it.
}

local function getFolder()
	local folder = ReplicatedStorage:FindFirstChild(Net.FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = Net.FOLDER_NAME
		folder.Parent = ReplicatedStorage
	end
	return folder
end

--- Call on the server only, before any system starts.
function Net.initServer()
	local folder = getFolder()
	for _, name in ipairs(Net.Events) do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
end

--- Server only: get an event that is already created.
function Net.server(name)
	return getFolder():WaitForChild(name)
end

--- Client only: wait for the server to create the event.
function Net.client(name)
	if RunService:IsServer() then
		return Net.server(name)
	end
	return ReplicatedStorage:WaitForChild(Net.FOLDER_NAME):WaitForChild(name)
end

return Net
