--[[
	Main.client.luau

	The only LocalScript. It starts the four client modules:

	  Hud            - stamina, subtitles, toasts, hidden and caught screens
	  JournalUI      - the shared journal (J or Tab)
	  SoundController- ambient beds, footsteps, world sounds
	  Movement       - first person, sprint, stamina, crouch, flashlight

	The client never decides anything the group shares. It reads state
	attributes from the server and sends requests.
]]

local Players = game:GetService("Players")

local Hud = require(script.Parent.Hud)
local JournalUI = require(script.Parent.JournalUI)
local SoundController = require(script.Parent.SoundController)
local Movement = require(script.Parent.Movement)

local player = Players.LocalPlayer

-- First person, always. The Rojo project already sets this in StarterPlayer;
-- this line is a second lock in case the place was edited by hand.
player.CameraMode = Enum.CameraMode.LockFirstPerson

Hud.init()
SoundController.init()
JournalUI.init()
Movement.init()

print("[BEACON NINE] Client ready. Shift sprint / C crouch / F torch / J journal.")
