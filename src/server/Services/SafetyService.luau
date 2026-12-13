--[[
	SafetyService.luau

	Two jobs, both about the floor being where it should be.

	  1. Remember the last safe ground under every player, about once a second,
	     while their body is standing on a part that is a real walk surface.

	  2. If a player drops below the kill height, put them back on that ground
	     with a short black fade. No death, no lost progress, no respawn.

	Every player is tracked on their own, so co-op works: one player falling
	never moves another one. The state is dropped when a player leaves.

	The old fall check in PlayerService (a jump back to the checkpoint at
	y = -20) is gone: it put a player on the dock even when they fell three
	studs from the ledge. This one returns them to the last place they stood.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local GameState = require(script.Parent.Parent.GameState)

local SafetyService = {}

-- player -> CFrame of the last ground they stood on
local lastSafe = {}
-- player -> true while a restore is running, so a fall cannot queue twice
local restoring = {}

local function rootOf(player)
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart")
end

local function humanoidOf(player)
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

--- The safe ground a player last stood on, or the group checkpoint if they
--- have not stood anywhere yet.
function SafetyService.getSafeCframe(player)
	local saved = lastSafe[player]
	if saved then
		return saved
	end
	return GameState.getCheckpoint()
end

--- Record where a player is standing, if they are standing on a walk surface.
local function remember(player, root, humanoid)
	if humanoid.FloorMaterial == Enum.Material.Air then
		return
	end
	if root.Position.Y < -4 then
		return
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	params.IgnoreWater = true

	local hit = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)
	if hit and hit.Instance and hit.Instance:GetAttribute("Surface") ~= nil then
		lastSafe[player] = root.CFrame
	end
end

--- Put a player back on their last safe ground, behind a short fade.
local function restore(player)
	if restoring[player] then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not root then
		return
	end

	restoring[player] = true
	local fade = math.max(Config.Safety.FadeSeconds, 0.1)

	Net.server("Fade"):FireClient(player, 1)
	task.wait(fade * 0.5)

	local humanoid = humanoidOf(player)
	if humanoid then
		-- Nothing is thrown away: the same body is moved, so the torch, the
		-- journal and every shared stage are untouched.
		character:PivotTo(SafetyService.getSafeCframe(player))
		humanoid:ChangeState(Enum.HumanoidStateType.Landed)
	end

	task.wait(0.08)
	Net.server("Fade"):FireClient(player, 0)
	restoring[player] = false
end

function SafetyService.init()
	-- One check a second is enough for both jobs, and it costs nothing on a
	-- server with two players on it.
	local clock = 0
	RunService.Heartbeat:Connect(function(dt)
		clock += dt
		if clock < Config.Safety.SafeGroundInterval then
			return
		end
		clock = 0

		for _, player in ipairs(Players:GetPlayers()) do
			local root = rootOf(player)
			local humanoid = humanoidOf(player)
			if root and humanoid then
				local y = root.Position.Y
				if y < Config.Safety.HardKillHeight then
					-- Below the world: the last safe ground may be stale, so
					-- this one lands on the group checkpoint.
					lastSafe[player] = nil
					task.spawn(restore, player)
				elseif y < Config.Safety.KillHeight then
					task.spawn(restore, player)
				elseif humanoid.Health > 0 then
					remember(player, root, humanoid)
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastSafe[player] = nil
		restoring[player] = nil
	end)

	Players.PlayerAdded:Connect(function(player)
		-- A new player has no history yet: the checkpoint is their ground.
		player.CharacterAdded:Connect(function()
			lastSafe[player] = nil
		end)
	end)
end

return SafetyService
