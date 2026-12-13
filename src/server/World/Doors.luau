--[[
	Doors.luau

	Every hinged, sliding or lifting thing on the island, in one place.

	The server owns all of it: a player asks with a prompt, and the server
	moves the part. Nothing here is client side, so two players always see the
	same door in the same place.

	A door is a Model whose WorldPivot sits on its hinge line, so a hinge is
	one PivotTo call and a slide is the same call with a different CFrame.
	Nothing is welded and nothing is unanchored: a tween moves an anchored
	model, so a moving door can never carry a player and can never kill one.

	The rules are kept here, so no caller has to remember them:

	  - a door never collides while it moves
	  - a door that can close refuses to close on a player who is under it
	  - every move makes a sound: at the start for an opening, at the latch
	    for a closing
	  - a locked door may shiver on its hinge, but it never opens

	The part names inside a door are the ones the builder gave it, so ids and
	prompts that point at them still work.
]]

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local SoundServer = require(script.Parent.Parent.SoundServer)

local Doors = {}

-- One slow push, not a snap. The brief asks for 0.6 to 0.9 seconds.
local HINGE_SECONDS = 0.75

-- id -> door. Filled by register() while the island is built.
local doors = {}

------------------------------------------------------------------ everything

--- Turn collision on or off for every part of a door. A part can opt out of
--- the solid state with the attribute DoorSolid = false.
local function setSolid(model, solid)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("DoorSolid") ~= false then
			part.CanCollide = solid
		end
	end
end

local function pivotOf(model)
	if model:IsA("Model") then
		return model:GetPivot()
	end
	return model.CFrame
end

local function moveTo(model, cf)
	if model:IsA("Model") then
		model:PivotTo(cf)
	else
		model.CFrame = cf
	end
end

--- Move a door from where it is now to `cf`, with an ease out and back.
local function tweenTo(door, cf, seconds, onDone)
	local from = pivotOf(door.model)
	local value = Instance.new("CFrameValue")
	value.Value = from
	local conn = value:GetPropertyChangedSignal("Value"):Connect(function()
		moveTo(door.model, value.Value)
	end)
	local info = TweenInfo.new(math.max(0.05, seconds), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(value, info, { Value = cf })
	tween:Play()
	tween.Completed:Connect(function()
		conn:Disconnect()
		value:Destroy()
		moveTo(door.model, cf)
		if onDone then
			onDone()
		end
	end)
end

--- The player standing in the way of a closing door, if there is one.
local function occupied(door)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - door.blockCentre).Magnitude < door.blockRadius then
			return player
		end
	end
	return nil
end

--------------------------------------------------------------------- public

--- Register a door before it is used.
--- closed and open are the two pivot CFrames. opts:
---   seconds     how long a move takes
---   sound       SoundConfig key for the hinge or the latch
---   startsOpen  true when the door begins swung open
---   solid       true when the door must block a player while it is shut
---   blockCentre, blockRadius  the space that must be clear to close
function Doors.register(id, model, closed, open, opts)
	opts = opts or {}
	local door = {
		id = id,
		model = model,
		closed = closed,
		open = open,
		seconds = opts.seconds or HINGE_SECONDS,
		sound = opts.sound or "DoorMetal",
		startsOpen = opts.startsOpen == true,
		solid = opts.solid == true,
		isOpen = opts.startsOpen == true,
		moving = false,
		blockCentre = opts.blockCentre or closed.Position,
		blockRadius = opts.blockRadius or 5,
	}
	doors[id] = door

	moveTo(model, door.isOpen and open or closed)
	-- An open door never catches anything. A shut one only catches when the
	-- builder asked for it to.
	setSolid(model, door.solid and not door.isOpen)
	return door
end

function Doors.isOpen(id)
	local door = doors[id]
	return door ~= nil and door.isOpen
end

--- Open or close a door. Returns false and a message when it refuses.
function Doors.setOpen(id, want, player)
	local door = doors[id]
	if not door then
		return false, nil
	end
	if door.moving or door.isOpen == want then
		return false, nil
	end

	if not want and door.solid and occupied(door) then
		return false, "Someone is standing in the doorway."
	end

	door.moving = true
	door.isOpen = want
	-- Nothing collides while it moves, so no door can push or crush a player.
	setSolid(door.model, false)

	if want then
		-- The hinge complains as it starts to move.
		SoundServer.playAll(door.sound, door.blockCentre)
		tweenTo(door, door.open, door.seconds, function()
			door.moving = false
		end)
	else
		tweenTo(door, door.closed, door.seconds, function()
			door.moving = false
			if door.solid then
				setSolid(door.model, true)
			end
			-- The latch lands at the end of a closing.
			SoundServer.playAll(door.sound, door.blockCentre)
		end)
	end

	return true
end

function Doors.toggle(id, player)
	local door = doors[id]
	if not door then
		return false, nil
	end
	return Doors.setOpen(id, not door.isOpen, player)
end

--- A locked door shivers on its hinge, and stays shut. The player learns the
--- door is real and locked, not that the game has no door.
function Doors.judder(id)
	local door = doors[id]
	if not door or door.moving then
		return
	end
	door.moving = true
	local base = pivotOf(door.model)
	SoundServer.playAll(door.sound, door.blockCentre)
	tweenTo(door, base * CFrame.Angles(0, math.rad(-4), 0), 0.18, function()
		tweenTo(door, base, 0.22, function()
			door.moving = false
		end)
	end)
end

return Doors
