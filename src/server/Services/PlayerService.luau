--[[
	PlayerService.luau

	Everything about one player's body:

	  - slow, heavy movement speeds (walk / sprint / crouch)
	  - a small jump, so a wet step is never a trap
	  - the flashlight, with a battery that only the server can spend
	  - hiding in the hall locker
	  - checkpoints

	The client asks. The server decides.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)

local PlayerService = {}

local SPEEDS = {
	Walk = Config.Movement.WalkSpeed,
	Sprint = Config.Movement.SprintSpeed,
	Crouch = Config.Movement.CrouchSpeed,
}

local STATION_MIN = Vector3.new(-7, 3, -49)
local STATION_MAX = Vector3.new(35, 20, -7)

local function getHumanoid(player)
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

local function flashLightOf(player)
	local character = player.Character
	if not character then
		return nil
	end
	local head = character:FindFirstChild("Head")
	return head and head:FindFirstChild("Flashlight")
end

------------------------------------------------------------------ flashlight

--- Turn a player's flashlight on or off. Respects the battery.
function PlayerService.setLight(player, on)
	local light = flashLightOf(player)
	local battery = player:GetAttribute("Battery") or 0

	if on and battery <= 0 then
		on = false
		SoundServer.notify(player, "The battery is dead.")
	end

	player:SetAttribute("LightOn", on == true)

	if light then
		if battery <= 0 then
			-- A dead lamp still gives a little. Nobody is ever left blind.
			light.Enabled = true
			light.Brightness = Config.Flashlight.DeadBrightness
		else
			light.Enabled = on == true
			light.Brightness = Config.Flashlight.Brightness
		end
	end
end

--------------------------------------------------------------------- posture

function PlayerService.setPosture(player, posture)
	local speed = SPEEDS[posture]
	if not speed then
		return
	end
	player:SetAttribute("Posture", posture)

	local humanoid = getHumanoid(player)
	if humanoid and player:GetAttribute("Hidden") ~= true then
		humanoid.WalkSpeed = speed
	end
end

------------------------------------------------------------------------ hide

function PlayerService.hide(player, spotId)
	if player:GetAttribute("Hidden") == true then
		return
	end
	local spots = World.Refs.HideSpots
	local spot = spots and spots[spotId]
	if not spot then
		return
	end

	local character = player.Character
	local humanoid = getHumanoid(player)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end

	player:SetAttribute("Hidden", true)
	player:SetAttribute("HideSpot", spotId)
	humanoid.WalkSpeed = 0
	root.CFrame = CFrame.new(spot.Position)

	if World.Refs.LockerDoor and World.Refs.LockerDoorClosed then
		World.Refs.LockerDoor.CFrame = World.Refs.LockerDoorClosed
	end
	SoundServer.playAll("LockerDoor", spot.Position)
	SoundServer.notify(player, "Hidden. Cut your light. Do not move.")
end

function PlayerService.unhide(player)
	if player:GetAttribute("Hidden") ~= true then
		return
	end
	local spots = World.Refs.HideSpots
	local spot = spots and spots[player:GetAttribute("HideSpot") or ""]

	player:SetAttribute("Hidden", false)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and spot then
		root.CFrame = CFrame.new(spot.Exit)
	end

	if World.Refs.LockerDoor and World.Refs.LockerDoorOpen then
		World.Refs.LockerDoor.CFrame = World.Refs.LockerDoorOpen
	end

	local humanoid = getHumanoid(player)
	if humanoid then
		local posture = player:GetAttribute("Posture") or "Walk"
		humanoid.WalkSpeed = SPEEDS[posture] or Config.Movement.WalkSpeed
	end
	SoundServer.playAll("LockerDoor", spot and spot.Position or Vector3.zero)
end

----------------------------------------------------------------- checkpoints

--- Move a player without killing them. Used by the Keeper catch.
function PlayerService.teleport(player, cframe)
	local character = player.Character
	if character and character.PrimaryPart then
		character:PivotTo(cframe)
	end
end

------------------------------------------------------------------- lifecycle

local function setupCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.WalkSpeed = Config.Movement.WalkSpeed
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = Config.Movement.JumpHeight
	humanoid.AutoJumpEnabled = true

	player:SetAttribute("Posture", "Walk")
	player:SetAttribute("Hidden", false)
	player:SetAttribute("LightOn", false)
	if player:GetAttribute("Battery") == nil then
		player:SetAttribute("Battery", Config.Flashlight.BatterySeconds)
	end

	-- The flashlight is a real light on the server, so the Keeper can read it.
	local head = character:WaitForChild("Head")
	local old = head:FindFirstChild("Flashlight")
	if old then
		old:Destroy()
	end
	local light = Instance.new("SpotLight")
	light.Name = "Flashlight"
	light.Face = Enum.NormalId.Front
	light.Angle = Config.Flashlight.Angle
	light.Range = Config.Flashlight.Range
	light.Brightness = Config.Flashlight.Brightness
	light.Color = Config.Flashlight.Color
	light.Shadows = true
	light.Enabled = false
	light.Parent = head

	-- Spawn at the group checkpoint, so a late joiner lands with the group.
	task.wait(0.25)
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = GameState.getCheckpoint()
	end
end

local function onPlayerAdded(player)
	player:SetAttribute("Battery", Config.Flashlight.BatterySeconds)
	player:SetAttribute("Posture", "Walk")
	player:SetAttribute("Hidden", false)
	player:SetAttribute("LightOn", false)

	player.CharacterAdded:Connect(function(character)
		task.spawn(setupCharacter, player, character)
	end)
	if player.Character then
		task.spawn(setupCharacter, player, player.Character)
	end
end

function PlayerService.init()
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayerAdded(player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player)
		-- Nothing is stored per player in Chapter 1. The group owns progress.
	end)

	-- Client asks for the flashlight to be switched.
	Net.server("SetFlashlight").OnServerEvent:Connect(function(player, want)
		if type(want) ~= "boolean" then
			return
		end
		PlayerService.setLight(player, want)
	end)

	-- Client reports its posture (walk, sprint, crouch).
	Net.server("SetPosture").OnServerEvent:Connect(function(player, posture)
		if type(posture) ~= "string" then
			return
		end
		PlayerService.setPosture(player, posture)
	end)

	-- Hide / unhide from the locker prompt.
	Net.server("RequestHide").OnServerEvent:Connect(function(player, spotId)
		if type(spotId) == "string" then
			PlayerService.hide(player, spotId)
		end
	end)
	Net.server("RequestUnhide").OnServerEvent:Connect(function(player)
		PlayerService.unhide(player)
	end)

	-- Battery drain: one unit of battery per second of light.
	local clock = 0
	RunService.Heartbeat:Connect(function(dt)
		clock += dt
		if clock < 1 then
			return
		end
		clock = 0

		for _, player in ipairs(Players:GetPlayers()) do
			-- Nobody falls forever. Off the ledge means back to the checkpoint.
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and root.Position.Y < -20 then
				player.Character:PivotTo(GameState.getCheckpoint())
			end

			if player:GetAttribute("LightOn") == true then
				local battery = (player:GetAttribute("Battery") or 0) - 1
				player:SetAttribute("Battery", math.max(0, battery))
				if battery <= 0 then
					PlayerService.setLight(player, false)
					SoundServer.notify(player, "The flashlight is dead.")
				end
			end
		end
	end)

	-- Slow region check: stepping into the hall is Chapter 1 stage 3.
	local regionClock = 0
	RunService.Heartbeat:Connect(function(dt)
		regionClock += dt
		if regionClock < 1 then
			return
		end
		regionClock = 0

		if (GameState.get("Stage") or 1) >= GameState.Stage.Station then
			return
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				local p = root.Position
				local inside = p.X > STATION_MIN.X and p.X < STATION_MAX.X and p.Z > STATION_MIN.Z and p.Z < STATION_MAX.Z and p.Y > STATION_MIN.Y and p.Y < STATION_MAX.Y
				if inside then
					GameState.reachStage(GameState.Stage.Station)
					GameState.setCheckpoint(World.Refs.HallCheckpoint, Config.Checkpoints.StationHall)
					SoundServer.notifyAll("You are inside the station. The door will not keep the cold out.")
					break
				end
			end
		end
	end)
end

return PlayerService
