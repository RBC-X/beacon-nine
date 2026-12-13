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

-- The station's inside volume, taken from the geometry in World/Station.luau:
-- floor top y = 4.0, ceiling y = 14, inner walls x -6 .. 34, z -48 .. -8.
-- The test is the room itself, set one stud inside the walls, so the forecourt
-- in front of the door (z > -8), the roof and the ground outside are not in it.
-- The spawn on the dock is at (0, 4.5, 88), about 95 studs south of this box.
local STATION_MIN = Vector3.new(-5, 4.5, -47)
local STATION_MAX = Vector3.new(33, 13, -9)

-- One-second checks a player must stay inside the station to reach stage 3.
local STATION_SECONDS = 2

-- Seconds each player has stood inside the station, for the stage gate.
local stationSeconds = {}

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
	-- The light lives on the torch lens, which is a child of the Head.
	return character:FindFirstChild("Flashlight", true)
end

------------------------------------------------------------------ flashlight

--- One short warning blink of the beam, when the charge falls near empty.
--- It only blinks: the torch stays on, so the player is warned, not blinded.
local function flickerTorch(player)
	local light = flashLightOf(player)
	if not light then
		return
	end
	task.spawn(function()
		for _ = 1, 3 do
			if player:GetAttribute("LightOn") ~= true then
				break
			end
			light.Enabled = false
			task.wait(0.07)
			-- The player may have switched the torch off mid blink.
			light.Enabled = player:GetAttribute("LightOn") == true
			task.wait(0.15)
		end
		light.Enabled = player:GetAttribute("LightOn") == true
	end)
end

--- True when a player's body is inside the station's rooms.
function PlayerService.isInsideStation(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local p = root.Position
	return p.X > STATION_MIN.X
		and p.X < STATION_MAX.X
		and p.Y > STATION_MIN.Y
		and p.Y < STATION_MAX.Y
		and p.Z > STATION_MIN.Z
		and p.Z < STATION_MAX.Z
end

--- Turn a player's flashlight on or off. Respects the battery.
function PlayerService.setLight(player, on)
	local light = flashLightOf(player)
	local battery = player:GetAttribute("Battery") or 0

	if on and battery <= 0 then
		on = false
		SoundServer.notify(player, "The battery is dead.")
	end

	player:SetAttribute("LightOn", on == true)

	-- A charge back above the warning line clears the warning, so the next
	-- drain blinks once more.
	local full = Config.Flashlight.BatterySeconds
	if full > 0 and battery > full * Config.Flashlight.LowWarning then
		player:SetAttribute("BatteryWarned", false)
	end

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
	--
	-- It sits on a small invisible lens part in front of the face, not on the
	-- Head itself. A spot light parented to a body part can be shadowed by that
	-- same part, which is why the old torch lit almost nothing. The lens cannot
	-- be touched, hit or seen, and it casts no shadow of its own.
	local head = character:WaitForChild("Head")
	local oldLens = head:FindFirstChild("TorchLens")
	if oldLens then
		oldLens:Destroy()
	end

	local lens = Instance.new("Part")
	lens.Name = "TorchLens"
	lens.Size = Vector3.new(0.3, 0.3, 0.3)
	lens.Transparency = 1
	lens.Anchored = false
	lens.CanCollide = false
	lens.CanTouch = false
	lens.CanQuery = false
	lens.CastShadow = false
	lens.Massless = true
	lens.CFrame = head.CFrame * CFrame.new(0, 0, -1.2)
	lens.Parent = head

	local weld = Instance.new("Weld")
	weld.Name = "TorchWeld"
	weld.Part0 = head
	weld.Part1 = lens
	weld.C0 = CFrame.new(0, 0, -1.2)
	weld.Parent = lens

	local light = Instance.new("SpotLight")
	light.Name = "Flashlight"
	light.Face = Enum.NormalId.Front
	light.Angle = Config.Flashlight.Angle
	light.Range = Config.Flashlight.Range
	light.Brightness = Config.Flashlight.Brightness
	light.Color = Config.Flashlight.Color
	light.Shadows = true
	light.Enabled = false
	light.Parent = lens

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
	player:SetAttribute("BatteryWarned", false)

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
		stationSeconds[player] = nil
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

			local full = Config.Flashlight.BatterySeconds

			if player:GetAttribute("LightOn") == true then
				-- The torch is on: the charge only goes down.
				local battery = (player:GetAttribute("Battery") or 0) - 1
				player:SetAttribute("Battery", math.max(0, battery))
				if battery <= 0 then
					PlayerService.setLight(player, false)
					SoundServer.notify(player, "The flashlight is dead.")
				elseif battery <= full * Config.Flashlight.LowWarning
					and player:GetAttribute("BatteryWarned") ~= true then
					-- Near empty: blink the beam once and say so.
					player:SetAttribute("BatteryWarned", true)
					flickerTorch(player)
					SoundServer.notify(player, "The torch is getting weak.")
				end
			else
				-- The torch is off: the cell charges slowly, and never past full.
				local battery = player:GetAttribute("Battery") or 0
				if battery < full then
					battery = math.min(full, battery + 1 / Config.Flashlight.RechargeSeconds)
					player:SetAttribute("Battery", battery)
				end
				if battery > full * Config.Flashlight.LowWarning then
					player:SetAttribute("BatteryWarned", false)
				end
				-- Charging means dark: no beam and no weak glow either.
				local light = flashLightOf(player)
				if light and battery > 0 and light.Enabled then
					light.Enabled = false
				end
			end
		end
	end)

	-- Slow region check: being inside the station is Chapter 1 stage 3.
	-- Stage 3 belongs to those rooms, so the player's own body has to be in
	-- them, and stay in them for STATION_SECONDS one-second checks. The old
	-- box was the outside footprint of the building plus a stud of margin,
	-- which also covered the ground in front of the front door.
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
			if PlayerService.isInsideStation(player) then
				stationSeconds[player] = (stationSeconds[player] or 0) + 1
			else
				stationSeconds[player] = 0
			end

			if stationSeconds[player] >= STATION_SECONDS then
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local p = root and root.Position
				GameState.reachStage(GameState.Stage.Station)
				GameState.setCheckpoint(World.Refs.HallCheckpoint, Config.Checkpoints.StationHall)
				SoundServer.notifyAll("You are inside the station. The door will not keep the cold out.")
				print(("[BEACON NINE] Stage 3: %s stood inside the station at %s"):format(
					player.Name,
					p and string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z) or "an unreadable point"
				))
				break
			end
		end
	end)
end

return PlayerService
