--[[
	SoundServer.luau

	The server never plays audio itself. It tells the clients which slot to
	play, and where. The clients own the actual Sound objects, so a player
	who joins late still hears the room correctly.

	Every slot name comes from SoundConfig. A slot with an empty SoundId is
	silent, which is the normal case in this build.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)

local SoundServer = {}

--- Play a sound slot for everyone. position is optional.
function SoundServer.playAll(key, position)
	Net.server("PlaySound"):FireAllClients({ Key = key, Position = position })
end

--- Play a sound slot for one player only.
function SoundServer.playTo(player, key, position)
	Net.server("PlaySound"):FireClient(player, { Key = key, Position = position })
end

--- Show a subtitle line for one player.
function SoundServer.subtitle(player, who, text, duration)
	Net.server("Subtitle"):FireClient(player, { Who = who, Text = text, Wait = duration or 3.5 })
end

--- Show a subtitle line for the whole group.
function SoundServer.subtitleAll(who, text, duration)
	Net.server("Subtitle"):FireAllClients({ Who = who, Text = text, Wait = duration or 3.5 })
end

--- Small toast in the corner of the screen.
function SoundServer.notify(player, text)
	Net.server("Notify"):FireClient(player, text)
end

function SoundServer.notifyAll(text)
	Net.server("Notify"):FireAllClients(text)
end

return SoundServer
