--[[
	Movement.luau

	First person. Slow walk. Short sprint with stamina. Crouch.

	The server owns walk speed, so the client only reports a posture:
	"Walk", "Sprint" or "Crouch". The client predicts stamina so the bar feels
	snappy, but the server decides everything that matters (light, hiding).

	Footsteps are client side. Every step raycasts down, reads the part's
	"Surface" attribute, and plays the matching sound slot. If the slot has no
	SoundId, nothing happens.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)

local Hud = require(script.Parent.Hud)
local SoundController = require(script.Parent.SoundController)

local player = Players.LocalPlayer
local Movement = {}

local stamina = Config.Movement.StaminaMax
local sprintHeld = false
local crouched = false
local posture = "Walk"
local lastSprintAt = 0

local function getHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function reportPosture()
	local remote = Net.client("SetPosture")
	if remote then
		remote:FireServer(posture)
	end
end

local function toggleCrouch()
	crouched = not crouched
	Hud.setCrouched(crouched)
end

local function toggleFlashlight()
	local remote = Net.client("SetFlashlight")
	if not remote then
		return
	end
	remote:FireServer(player:GetAttribute("LightOn") ~= true)
end

----------------------------------------------------------------- footsteps

local function surfaceUnderFeet()
	local character = player.Character
	local root = getRoot()
	if not character or not root then
		return nil
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(root.Position, Vector3.new(0, -7, 0), params)
	if result and result.Instance then
		return result.Instance:GetAttribute("Surface")
	end
	return nil
end

local function footstepLoop()
	while true do
		local humanoid = getHumanoid()
		local root = getRoot()
		if humanoid and root then
			local moving = root.AssemblyLinearVelocity.Magnitude > 1.5
			local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
			if moving and grounded then
				SoundController.playFootstep(surfaceUnderFeet())
			end
		end

		-- Heavier feet: slow steps when walking, slower when crouching.
		if crouched then
			task.wait(0.62)
		elseif posture == "Sprint" then
			task.wait(0.32)
		else
			task.wait(0.46)
		end
	end
end

--------------------------------------------------------------------- update

local function update(dt)
	local humanoid = getHumanoid()
	local root = getRoot()
	if not humanoid or not root then
		return
	end

	local moving = root.AssemblyLinearVelocity.Magnitude > 1.0
	local wantsSprint = sprintHeld and not crouched and moving and stamina > 0

	if wantsSprint then
		stamina = math.max(0, stamina - Config.Movement.SprintCostPerSecond * dt)
		lastSprintAt = tick()
	elseif tick() - lastSprintAt > Config.Movement.StaminaRegenDelay then
		stamina = math.min(Config.Movement.StaminaMax, stamina + Config.Movement.StaminaRegenPerSecond * dt)
	end

	local newPosture = "Walk"
	if crouched then
		newPosture = "Crouch"
	elseif wantsSprint and stamina > 0 then
		newPosture = "Sprint"
	end

	if newPosture ~= posture then
		posture = newPosture
		reportPosture()
	end

	-- Crouch lowers the camera, not the body, so the eye line drops smoothly.
	local wantedOffset = crouched and Config.Movement.CrouchCameraOffset or Vector3.zero
	humanoid.CameraOffset = humanoid.CameraOffset:Lerp(wantedOffset, math.min(1, dt * 10))

	Hud.setStamina(stamina / Config.Movement.StaminaMax)
end

function Movement.init()
	-- Camera: first person, and no zoom.
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 0.5

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			sprintHeld = true
		elseif input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
			toggleCrouch()
		elseif input.KeyCode == Enum.KeyCode.F then
			toggleFlashlight()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			sprintHeld = false
		end
	end)

	-- If the server hides the player, stand up: you cannot crouch in a locker.
	player:GetAttributeChangedSignal("Hidden"):Connect(function()
		if player:GetAttribute("Hidden") == true then
			crouched = false
			Hud.setCrouched(false)
		end
	end)

	-- Make sure the server knows the starting posture.
	task.delay(1, reportPosture)

	RunService.RenderStepped:Connect(update)
	task.spawn(footstepLoop)
end

return Movement
