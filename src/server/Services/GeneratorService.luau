--[[
	GeneratorService.luau

	The one puzzle chain of Chapter 1. Four real steps on real machinery:

	  1. Inspect the breaker panel. Learn the main fuse is missing.
	  2. Fit the fuse (found in the boathouse toolbox).
	  3. Open the fuel valve.
	  4. Crank the engine for four seconds. It catches.

	Then the hall lights, the machine room light and the radio set all come
	up, the checkpoint moves to the hall, and the Keeper encounter begins
	after a short delay.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)
local KeeperService = require(script.Parent.KeeperService)

local Generator = {}

local cranking = false

local function deny(player, message)
	SoundServer.playTo(player, "PromptDenied")
	if message then
		SoundServer.notify(player, message)
	end
end

--- Step 1: read the panel.
function Generator.inspect(player)
	local refs = World.Refs
	SoundServer.playTo(player, "RelayClick", refs.BreakerPrompt.Parent.Position)

	if GameState.get("FuseInstalled") then
		SoundServer.subtitle(player, "Breaker Panel", "The fuse is in. The line is dry. Open the fuel valve.", 4)
		World.setPromptEnabled(refs.ValvePrompt, true)
		return
	end

	SoundServer.subtitle(player, "Breaker Panel", "Main fuse socket is empty. Ceramic, thirty amp. There is no spare in the box.", 5)

	if GameState.get("FuseFound") then
		SoundServer.subtitle(player, "Breaker Panel", "You have the spare. Fit it.", 3.5)
		World.setPromptEnabled(refs.FusePrompt, true)
	else
		SoundServer.notify(player, "A thirty amp fuse. The engineer's card says the toolbox.")
	end
end

--- Step 2: fit the fuse.
function Generator.installFuse(player)
	if GameState.get("FuseInstalled") then
		return
	end
	if not GameState.get("FuseFound") then
		deny(player, "You have no fuse to fit.")
		return
	end

	local refs = World.Refs
	GameState.set("FuseInstalled", true)
	World.setPromptEnabled(refs.FusePrompt, false)
	World.setPromptEnabled(refs.ValvePrompt, true)
	SoundServer.playAll("FuseInstall", refs.FusePrompt.Parent.Position)
	SoundServer.subtitleAll("A. Ry (card)", "It seats with a quarter turn. If it does not seat, the contacts are green.", 4.5)
	SoundServer.notifyAll("The panel is live. The engine is still dry.")
end

--- Step 3: open the fuel valve.
function Generator.primeFuel(player)
	if GameState.get("FuelPrimed") then
		return
	end
	if not GameState.get("FuseInstalled") then
		deny(player, "No power at the panel yet.")
		return
	end

	local refs = World.Refs
	GameState.set("FuelPrimed", true)
	World.setPromptEnabled(refs.ValvePrompt, false)
	World.setPromptEnabled(refs.CrankPrompt, true)
	SoundServer.playAll("ValveTurn", refs.Valve.Position)
	SoundServer.notifyAll("Fuel is running to the line. Crank it over.")
end

--- Step 4: crank, catch, run.
function Generator.crank(player)
	if GameState.get("GeneratorRunning") or cranking then
		return
	end
	if not GameState.get("FuelPrimed") then
		deny(player, "It is dry. No fuel in the line.")
		return
	end

	cranking = true
	local refs = World.Refs
	SoundServer.playAll("GeneratorCrank", refs.Generator.Position)

	task.spawn(function()
		task.wait(Config.Generator.StartDelay)

		GameState.set("GeneratorRunning", true)
		GameState.setCheckpoint(refs.HallCheckpoint, Config.Checkpoints.StationHall)
		World.setHallPower(true)
		World.setPromptEnabled(refs.RadioPowerPrompt, true)
		GameState.reachStage(GameState.Stage.Power)

		SoundServer.playAll("GeneratorCatch", refs.Generator.Position)
		SoundServer.playAll("GeneratorHum", refs.Generator.Position)
		SoundServer.playAll("RelayClick", refs.Generator.Position)
		SoundServer.notifyAll("The generator is running. The hall and the radio set are live.")

		print("[BEACON NINE] Generator running. Stage", GameState.get("Stage"))

		-- The lights coming on is the loudest thing on the island.
		KeeperService.begin()
		cranking = false
	end)
end

--- Re-enable the right prompts after a server restart mid-chapter.
function Generator.refreshPrompts()
	local refs = World.Refs
	World.setPromptEnabled(refs.FusePrompt, GameState.get("FuseFound") == true and GameState.get("FuseInstalled") ~= true)
	World.setPromptEnabled(refs.ValvePrompt, GameState.get("FuseInstalled") == true and GameState.get("FuelPrimed") ~= true)
	World.setPromptEnabled(refs.CrankPrompt, GameState.get("FuelPrimed") == true)
	World.setPromptEnabled(refs.RadioPowerPrompt, GameState.get("GeneratorRunning") == true)
end

return Generator
