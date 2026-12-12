--[[
	JournalService.luau

	The journal is shared. If one player reads a document, everyone in the
	group has it. The server stores only the ids; the text lives in
	ReplicatedStorage.Shared.Documents and RadioBursts.

	Radio bursts play as subtitles for everyone at once, because the group is
	standing in the same room.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Documents = require(ReplicatedStorage.Shared.Documents)
local RadioBursts = require(ReplicatedStorage.Shared.RadioBursts)
local SoundConfig = require(ReplicatedStorage.Shared.SoundConfig)

local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)

local Journal = {}

local DOC_TOTAL = #Documents.List

--- Read a document. Adds it to the shared journal the first time.
function Journal.collectDoc(player, docId)
	local doc = Documents.ById[docId]
	if not doc then
		return
	end

	local first = not GameState.hasId("DocsCollected", docId)
	if first then
		GameState.addId("DocsCollected", docId)
		SoundServer.playAll("PickupPaper")
		SoundServer.notifyAll("Journal: " .. doc.Title)

		if GameState.countIds("DocsCollected") >= DOC_TOTAL then
			SoundServer.notifyAll("Every document on the island is in the journal.")
		end
	end

	-- Always open it for the player who pressed E, even if it was found before.
	Net.server("OpenEntry"):FireClient(player, "doc", docId)
end

local function playLines(burst)
	-- A voice sound for the whole burst, then one subtitle at a time.
	if SoundConfig.ByKey[burst.VoiceSlot or ""] then
		SoundServer.playAll(burst.VoiceSlot)
	else
		SoundServer.playAll("RadioStatic")
	end

	for _, line in ipairs(burst.Lines) do
		SoundServer.subtitleAll(line.Who, line.Text, line.Wait)
		task.wait(line.Wait)
	end
end

--- Play a radio burst. Adds it to the shared journal the first time.
--- player may be nil (a machine triggered it).
function Journal.playBurst(player, burstId)
	local burst = RadioBursts.ById[burstId]
	if not burst then
		return
	end

	local first = not GameState.hasId("BurstsHeard", burstId)
	if first then
		GameState.addId("BurstsHeard", burstId)
		SoundServer.notifyAll("Journal: " .. burst.Title)
	end

	-- Replaying a burst just opens the entry, so nobody sits through it twice.
	if player then
		Net.server("OpenEntry"):FireClient(player, "burst", burstId)
	end
	if not first then
		return
	end

	task.spawn(playLines, burst)

	-- The third burst ends Chapter 1.
	if burstId == "burst_radio_tuned" then
		GameState.set("Chapter1Complete", true)
		GameState.reachStage(GameState.Stage.Complete)
		SoundServer.notifyAll("Chapter 1 complete.")
	end
end

function Journal.isFound(kind, id)
	if kind == "doc" then
		return GameState.hasId("DocsCollected", id)
	end
	return GameState.hasId("BurstsHeard", id)
end

return Journal
