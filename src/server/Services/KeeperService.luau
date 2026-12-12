--[[
	KeeperService.luau

	The one scripted Keeper encounter of Chapter 1, in the lower hall.

	How it works:
	  - It starts a few seconds after the generator runs. The lights die.
	  - The Keeper walks in from the machine room door.
	  - It reads light and noise. A lit flashlight on it pulls it in. A sprint
	    is loud. A walk in the dark is not.
	  - Escape: cut the light, keep something solid between you and it, or get
	    inside the hall locker. Crouch behind the counter, or hide, and stay
	    quiet until it loses interest.
	  - It never dies. If it reaches you, the screen goes white and you wake up
	    at the hall door. Nothing is lost except your nerve.
	  - A careful player always survives. A careless one always gets caught.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local GameState = require(script.Parent.Parent.GameState)
local SoundServer = require(script.Parent.Parent.SoundServer)
local World = require(script.Parent.Parent.World.Index)
local PlayerService = require(script.Parent.PlayerService)

local Keeper = {}

local state = "Idle"
local model

local encounterTimer = 0
local noSenseTimer = 0
local hiddenTimer = 0
local listenTimer = 0
local lastKnown = Vector3.new(20, 4, -20)

local COPIED_LINE = "Nine. Nine. You are standing in my hall."
local COPIED_WHO = "a voice in the fog"

local function keeperPosition()
	if not model then
		return Vector3.new(4.5, 4, -33)
	end
	return model:GetPivot().Position
end

local function setState(newState)
	state = newState
	GameState.set("EncounterState", newState)
	Net.server("Encounter"):FireAllClients({ State = newState })
end

------------------------------------------------------------------- helpers

local function characterParts(player)
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil
	end
	return character, humanoid, root
end

local function isHidden(player)
	return player:GetAttribute("Hidden") == true
end

--- True when nothing solid stands between the Keeper's head and the player.
local function hasLineOfSight(character, root)
	if not model then
		return false
	end
	local origin = keeperPosition() + Vector3.new(0, 8, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, model }
	local result = workspace:Raycast(origin, root.Position - origin, params)
	return result == nil
end

local function movementNoise(player, root)
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if speed < 0.6 then
		return Config.Noise.Idle
	end
	local posture = player:GetAttribute("Posture")
	if posture == "Sprint" then
		return Config.Noise.Sprint
	elseif posture == "Crouch" then
		return Config.Noise.Crouch
	end
	return Config.Noise.Walk
end

--- Find the player the Keeper wants most.
--- Score 3 = lit and visible, 2 = very close, 1 = heard.
local function evaluatePlayers()
	local best, bestScore, bestDistance, bestVisible = nil, 0, math.huge, false
	local allHidden = true
	local anyActive = false

	for _, player in ipairs(Players:GetPlayers()) do
		local character, _, root = characterParts(player)
		if character then
			anyActive = true
			if not isHidden(player) then
				allHidden = false
				local distance = (root.Position - keeperPosition()).Magnitude
				local visible = hasLineOfSight(character, root)
				local lightOn = player:GetAttribute("LightOn") == true
				local noise = movementNoise(player, root)

				local score = 0
				if visible and lightOn then
					score = 3
				end
				-- The hall lantern is a light. Standing under it is like carrying one.
				local lantern = World.Refs.HallLantern
				if lantern and World.isLanternOn() and (root.Position - lantern.Position).Magnitude < 14 then
					score = 3
				end
				if distance < Config.Keeper.NearSense then
					score = math.max(score, 2)
				end
				if noise >= Config.Noise.HearThreshold and distance < Config.Keeper.HearRange then
					score = math.max(score, 1)
				end

				if score > bestScore or (score == bestScore and score > 0 and distance < bestDistance) then
					best, bestScore, bestDistance, bestVisible = player, score, distance, visible
				end
			end
		end
	end

	return best, bestScore, bestDistance, bestVisible, allHidden and anyActive
end

-------------------------------------------------------------------- movement

local function moveTowards(dt, target, speed)
	if not model then
		return false
	end
	local position = keeperPosition()
	local flatTarget = Vector3.new(target.X, position.Y, target.Z)
	local delta = flatTarget - position
	local distance = delta.Magnitude
	if distance < 0.4 then
		return true
	end

	local step = math.min(distance, speed * dt)
	local nextPosition = position + delta.Unit * step
	-- The model's face is on its -Z side, and CFrame.lookAt points -Z at
	-- the target, so no extra turn is needed.
	model:PivotTo(CFrame.lookAt(nextPosition, flatTarget))
	return distance - step <= 0.45
end

local function spawnKeeper()
	local holder = ServerStorage:FindFirstChild("KeeperHolder")
	local template = holder and holder:FindFirstChild("Keeper")
	if not template then
		warn("[BEACON NINE] Keeper model missing")
		return false
	end
	model = template:Clone()
	model:PivotTo(World.Refs.KeeperSpawn)
	model.Parent = workspace
	return true
end

local function despawnKeeper()
	if model then
		model:Destroy()
		model = nil
	end
end

------------------------------------------------------------------ encounter

local function goListen()
	if not model then
		return
	end
	setState("Listen")
	listenTimer = 0
	SoundServer.playAll("VoiceBurst3Copy", keeperPosition())
	SoundServer.subtitleAll(COPIED_WHO, COPIED_LINE, 4.5)
	SoundServer.playAll("KeeperBreath", keeperPosition())
end

local function startRetreat()
	if not model then
		return
	end
	setState("Retreat")
	SoundServer.playAll("KeeperLeave", keeperPosition())
end

local function finishEncounter()
	despawnKeeper()
	setState("Done")
	GameState.set("KeeperSurvived", true)
	GameState.reachStage(GameState.Stage.Keeper)
	World.setHallPower(true)
	SoundServer.notifyAll("The fog is quiet again. The hall lights hold.")
	print("[BEACON NINE] Keeper encounter finished. Stage", GameState.get("Stage"))
end

local function catchPlayer(player)
	if state == "Caught" then
		return
	end
	setState("Caught")
	SoundServer.playAll("KeeperCatch", keeperPosition())

	local name = player.Name
	task.wait(1.8)

	PlayerService.unhide(player)
	PlayerService.setLight(player, false)
	if player.Character then
		player.Character:PivotTo(World.Refs.HallCheckpoint)
	end
	SoundServer.notifyAll(name .. " was found in the hall. You wake at the door.")

	task.wait(2.6)
	if state ~= "Caught" then
		return
	end

	-- Put it back at the machine room door and start again.
	if model then
		model:PivotTo(World.Refs.KeeperSpawn)
	end
	encounterTimer = 0
	noSenseTimer = 0
	hiddenTimer = 0
	setState("Hunt")
end

local function startHunt()
	World.setHallPower(false)
	SoundServer.playAll("LightsFlicker", World.Refs.HallLantern.Position)
	SoundServer.playAll("Foghorn")
	setState("Rise")

	task.wait(2.5)
	if state ~= "Rise" then
		return
	end

	if not spawnKeeper() then
		return
	end
	encounterTimer = 0
	noSenseTimer = 0
	hiddenTimer = 0
	setState("Hunt")
	SoundServer.playAll("KeeperNotice", keeperPosition())
	SoundServer.notifyAll("Something came in through the machine room.")
end

--- Called by GeneratorService when the engine catches.
function Keeper.begin()
	if state ~= "Idle" then
		return
	end
	setState("Dormant")
	task.wait(Config.Encounter.Delay)
	if state ~= "Dormant" then
		return
	end
	startHunt()
end

--------------------------------------------------------------------- update

local function update(dt)
	if not model then
		return
	end

	if state == "Listen" then
		listenTimer += dt
		if listenTimer >= Config.Keeper.ListenSeconds then
			startRetreat()
		end
		return
	end

	if state == "Retreat" then
		local spawnPosition = World.Refs.KeeperSpawn.Position
		if moveTowards(dt, spawnPosition, Config.Keeper.WalkSpeed) then
			finishEncounter()
		end
		return
	end

	if state ~= "Hunt" then
		return
	end

	encounterTimer += dt

	local target, score, distance, visible, allHidden = evaluatePlayers()

	if target then
		lastKnown = target.Character.HumanoidRootPart.Position
		noSenseTimer = 0
		hiddenTimer = 0

		moveTowards(dt, lastKnown, Config.Keeper.HuntSpeed)

		-- A step sound, roughly every step it takes.
		if math.random() < dt * 1.6 then
			SoundServer.playAll("KeeperStep", keeperPosition())
		end

		-- Catch: only if it can reach you and it knows exactly where you are.
		local canReach = distance < Config.Keeper.CatchDistance
		local knows = visible or score >= 2
		if canReach and knows then
			catchPlayer(target)
			return
		end
	else
		-- Nothing seen, nothing heard. Walk to where you were last.
		noSenseTimer += dt
		if allHidden then
			hiddenTimer += dt
		else
			hiddenTimer = 0
		end

		moveTowards(dt, lastKnown, Config.Keeper.WalkSpeed)

		-- A lit hall lantern is a place to go. If nobody is visible, the
		-- Keeper drifts toward the light and waits under it.
		local lantern = World.Refs.HallLantern
		if lantern and World.isLanternOn() then
			lastKnown = lantern.Position
		end

		local gaveUp = noSenseTimer >= Config.Keeper.LoseInterestSeconds
		local hidingWorked = allHidden and hiddenTimer >= Config.Keeper.SafeSeconds
		if gaveUp or hidingWorked then
			goListen()
			return
		end
	end

	-- Safety net: the encounter can never run forever.
	if encounterTimer >= Config.Keeper.MaxEncounterSeconds then
		goListen()
	end
end

function Keeper.init()
	RunService.Heartbeat:Connect(update)
end

function Keeper.getState()
	return state
end

return Keeper
