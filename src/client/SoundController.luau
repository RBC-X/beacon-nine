--[[
	SoundController.luau

	The client owns all audio. This module:

	  - starts the two ambient beds (wind, sea)
	  - plays the foghorn every 40 to 70 seconds
	  - plays footsteps, chosen by the surface under the player
	  - plays world sounds the server asks for, at a position in the world

	Every slot comes from Shared.SoundConfig. A slot with an empty SoundId has
	no recording yet, so this module creates no Sound object for it. Fill the id
	in and the same code starts working, with no other change.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundConfig = require(ReplicatedStorage.Shared.SoundConfig)
local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer
local SoundController = {}

local looping = {} -- slotKey -> Sound, for sounds that must not stack

local function slotFor(key)
	return SoundConfig.ByKey[key]
end

--- Build and play a sound. Returns the Sound, or nil when the slot is empty.
local function emit(slot, position)
	if not slot or slot.SoundId == "" then
		return nil
	end

	local sound = Instance.new("Sound")
	sound.Name = slot.Key
	sound.SoundId = slot.SoundId
	sound.Volume = slot.Volume or 0.5
	sound.Looped = slot.Looped == true
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 6
	sound.RollOffMaxDistance = 150

	local emitter
	if position then
		emitter = Instance.new("Part")
		emitter.Name = "SoundEmitter"
		emitter.Anchored = true
		emitter.CanCollide = false
		emitter.CanTouch = false
		emitter.CanQuery = false
		emitter.Transparency = 1
		emitter.Size = Vector3.new(1, 1, 1)
		emitter.Position = position
		emitter.Parent = workspace
		sound.Parent = emitter
	else
		sound.Parent = SoundService
	end

	sound:Play()

	if not sound.Looped then
		task.delay(12, function()
			if emitter then
				emitter:Destroy()
			else
				sound:Destroy()
			end
		end)
	end

	return sound
end

--------------------------------------------------------------------- public

--- Play a slot by key. position is optional; without it the sound is 2D.
function SoundController.play(key, position)
	local slot = slotFor(key)
	if not slot then
		return
	end

	-- Looping world sounds are created once and reused.
	if slot.Looped and position then
		local existing = looping[slot.Key]
		if existing and existing.IsPlaying then
			return
		end
		looping[slot.Key] = emit(slot, position)
		return
	end

	emit(slot, position)
end

--- Play the right footstep slot for a surface.
function SoundController.playFootstep(surface)
	if not surface then
		return
	end
	local variants = SoundConfig.FootstepsBySurface[surface]
	if not variants or #variants == 0 then
		return
	end

	local slot = variants[math.random(1, #variants)]
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	emit(slot, root.Position - Vector3.new(0, 2.6, 0))
end

--- Start the constant beds and the foghorn clock.
local function startAmbient()
	local wind = slotFor("AmbientWind")
	local sea = slotFor("AmbientSea")

	looping.AmbientWind = emit(wind, nil)
	looping.AmbientSea = emit(sea, nil)

	task.spawn(function()
		-- The foghorn is the chapter's clock. It also marks the Keeper's mood.
		while true do
			task.wait(math.random(40, 70))
			SoundController.play("Foghorn")
		end
	end)
end

function SoundController.init()
	startAmbient()

	Net.client("PlaySound").OnClientEvent:Connect(function(payload)
		if type(payload) ~= "table" or type(payload.Key) ~= "string" then
			return
		end
		SoundController.play(payload.Key, payload.Position)
	end)
end

return SoundController
