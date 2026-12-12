--[[
	RadioService.luau

	The radio room, and radio bursts 2 and 3.

	The set needs the generator. Switching it on plays burst 2. After that the
	tuning dial works: it steps 0.5 MHz per turn from 87.0 up and wraps at 96.0.
	On 91.5 it plays burst 3, which ends the chapter.

	Two players can split this: one on the dial, one reading the log page.
	One player just takes longer, and hears the whole room alone.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)
local JournalService = require(script.Parent.JournalService)

local Radio = {}

local frequency = Config.Radio.StartFrequency
local powered = false

local function readoutText()
	if not powered then
		return "SET  -  OFF\n" .. string.format("%.1f MHz", frequency)
	end
	return "RECEIVE\n" .. string.format("%.1f MHz", frequency)
end

local function updateReadout()
	World.setRadioReadout(readoutText())
end

--- Step 1: switch the set on. Plays burst 2.
function Radio.power(player)
	if not GameState.get("GeneratorRunning") then
		SoundServer.playTo(player, "PromptDenied")
		SoundServer.notify(player, "The set is dead. It needs the generator.")
		return
	end
	if powered then
		SoundServer.notify(player, "The set is already warm.")
		return
	end

	powered = true
	GameState.set("RadioPowered", true)
	World.setPromptEnabled(World.Refs.RadioDialPrompt, true)
	updateReadout()

	SoundServer.playAll("RadioSwitch", World.Refs.RadioSpeaker.Position)
	JournalService.playBurst(nil, "burst_radio_power")
end

--- Step 2: tune the dial. 91.5 plays burst 3.
function Radio.tune(player)
	if not powered then
		SoundServer.playTo(player, "PromptDenied")
		SoundServer.notify(player, "The set is off.")
		return
	end
	if GameState.get("Chapter1Complete") then
		SoundServer.notify(player, "There is nothing else on this band.")
		return
	end

	frequency += Config.Radio.Step
	if frequency > 96.0 + 0.001 then
		frequency = Config.Radio.StartFrequency
	end
	frequency = math.floor(frequency * 10 + 0.5) / 10 -- keep it tidy: 91.5, not 91.5000001

	GameState.set("RadioFrequency", frequency)
	updateReadout()
	SoundServer.playAll("RadioTune", World.Refs.RadioDial.Position)

	if math.abs(frequency - Config.Radio.TargetFrequency) < 0.01 then
		World.setPromptEnabled(World.Refs.RadioDialPrompt, false)
		JournalService.playBurst(nil, "burst_radio_tuned")
	end
end

--- Restore the readout if the server script restarts.
function Radio.refresh()
	powered = GameState.get("RadioPowered") == true
	frequency = GameState.get("RadioFrequency") or Config.Radio.StartFrequency
	World.setPromptEnabled(World.Refs.RadioDialPrompt, powered and GameState.get("Chapter1Complete") ~= true)
	updateReadout()
end

function Radio.getFrequency()
	return frequency
end

return Radio
