--[[
	InteractionService.luau

	One place that listens to every ProximityPrompt in the world.

	The level builder gives each prompt an "Action" attribute, for example
	"Pump" or "ReadDoc". This file maps those names to the systems that own
	them. That keeps geometry and game rules apart: the builder never calls a
	service, and a service never searches the world for a part.
]]

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)
local JournalService = require(script.Parent.JournalService)
local MachinesService = require(script.Parent.MachinesService)
local GeneratorService = require(script.Parent.GeneratorService)
local RadioService = require(script.Parent.RadioService)
local PlayerService = require(script.Parent.PlayerService)

local Interaction = {}

local handlers = {}

--------------------------------------------------------------------- prompts

handlers.ReadDoc = function(player, prompt)
	JournalService.collectDoc(player, prompt:GetAttribute("DocId"))
end

handlers.PlayTape = function(player, prompt)
	SoundServer.playTo(player, "TapePlayer", prompt.Parent.Position)
	JournalService.playBurst(player, prompt:GetAttribute("BurstId"))
end

handlers.Pump = function(player, prompt)
	MachinesService.pump(player, prompt)
end

handlers.TakeFuse = function(player)
	MachinesService.takeFuse(player)
end

handlers.Winch = function(player, prompt)
	MachinesService.winch(player, prompt)
end

handlers.LatchBridge = function(player)
	MachinesService.latchBridge(player)
end

handlers.LiftBeam = function(player, prompt)
	MachinesService.liftBeam(player, prompt)
end

handlers.InspectBreaker = function(player)
	GeneratorService.inspect(player)
end

handlers.InstallFuse = function(player)
	GeneratorService.installFuse(player)
end

handlers.PrimeFuel = function(player)
	GeneratorService.primeFuel(player)
end

handlers.CrankGenerator = function(player)
	GeneratorService.crank(player)
end

handlers.RadioPower = function(player)
	RadioService.power(player)
end

handlers.RadioTune = function(player)
	RadioService.tune(player)
end

handlers.ToggleHallLantern = function(player, prompt)
	local on = not World.isLanternOn()
	World.setLanternOn(on)
	SoundServer.playAll("HallLanternSwitch", prompt.Parent.Position)
	if on then
		SoundServer.notify(player, "The lantern is lit. It reaches a long way into the fog.")
	else
		SoundServer.notify(player, "The lantern is out. The hall is dark now.")
	end
end

handlers.Hide = function(player, prompt)
	if player:GetAttribute("Hidden") == true then
		PlayerService.unhide(player)
	else
		PlayerService.hide(player, prompt:GetAttribute("HideSpot") or "locker")
	end
end

handlers.LockedDoor = function(player, prompt)
	SoundServer.playTo(player, "PromptDenied")
	local message = prompt:GetAttribute("Message") or "It does not move."
	SoundServer.notify(player, message)
end

----------------------------------------------------------------- connection

function Interaction.init()
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		local action = prompt:GetAttribute("Action")
		if not action then
			return
		end
		local handler = handlers[action]
		if handler then
			handler(player, prompt)
		else
			warn("[BEACON NINE] No handler for prompt action: " .. tostring(action))
		end
	end)
end

return Interaction
