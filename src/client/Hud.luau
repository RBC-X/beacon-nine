--[[
	Hud.luau

	Small, quiet interface. Everything is built from code, with no images.

	  bottom left  - stamina bar, only when it matters
	  bottom centre- subtitles for radio bursts and machine voices
	  top centre   - the chapter objective, clear of Roblox's chat
	  top right    - the control hints, then they fade
	  full screen  - hidden overlay, caught flash, Keeper vignette
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer
local Hud = {}

local gui
local staminaFill
local staminaHolder
local torchFill
local torchHolder
local subtitleLabel
local subtitleHolder
local objectiveLabel
local toastLabel
local hiddenOverlay
local caughtOverlay
local keeperOverlay
local fadeFrame
local hintsLabel

local subtitleToken = 0
local toastToken = 0

-- The torch bar turns amber below the warning share of the charge.
local TORCH_FULL = Color3.fromRGB(196, 176, 128)
local TORCH_LOW = Color3.fromRGB(168, 96, 62)

-- ---------------------------------------------------------------- objectives
local OBJECTIVES = {
	[1] = "Find the station log. Start with the boathouse.",
	[2] = "The fuse is in hand. Cross the gully to the station.",
	[3] = "Restore the generator in the machine room.",
	[4] = "The radio set is live. Switch it on and tune it.",
	[5] = "Tune the radio to 91.5 and listen.",
	[6] = "Chapter 1 complete.",
}

local function makeLabel(parent, name, size, position, textSize, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.SourceSans
	label.TextSize = textSize
	label.TextColor3 = color or Color3.fromRGB(220, 224, 220)
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextWrapped = true
	label.Text = ""
	label.Parent = parent
	return label
end

local function updateObjective()
	local stage = (ReplicatedStorage:FindFirstChild("State") and ReplicatedStorage.State:GetAttribute("Stage")) or 1
	objectiveLabel.Text = OBJECTIVES[stage] or OBJECTIVES[1]
end

--------------------------------------------------------------------- build

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "BeaconHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Objective. Top centre, so the chat window at the top left cannot cover
	-- it. The GUI ignores the inset, so the screen top is y = 0 and Roblox's
	-- top bar is about 36 pixels deep: 44 leaves a small gap under it, and the
	-- toast starts at 96, below the line's bottom edge at 88.
	objectiveLabel = makeLabel(
		gui,
		"Objective",
		UDim2.new(0, 420, 0, 44),
		UDim2.new(0.5, -210, 0, 44),
		16,
		Color3.fromRGB(196, 208, 210),
		Enum.TextXAlignment.Center
	)
	objectiveLabel.Text = ""

	-- Control hints, top right, faded after a while.
	hintsLabel = makeLabel(
		gui,
		"Hints",
		UDim2.new(0, 260, 0, 80),
		UDim2.new(1, -286, 0, 22),
		14,
		Color3.fromRGB(140, 152, 152),
		Enum.TextXAlignment.Right
	)
	hintsLabel.Text = "SHIFT  sprint\nC  crouch\nF  torch\nJ  journal"
	task.delay(20, function()
		TweenService:Create(hintsLabel, TweenInfo.new(2), { TextTransparency = 1 }):Play()
	end)

	-- Stamina bar.
	staminaHolder = Instance.new("Frame")
	staminaHolder.Name = "Stamina"
	staminaHolder.Size = UDim2.new(0, 200, 0, 5)
	staminaHolder.Position = UDim2.new(0, 26, 1, -40)
	staminaHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 22)
	staminaHolder.BackgroundTransparency = 0.4
	staminaHolder.BorderSizePixel = 0
	staminaHolder.Parent = gui

	staminaFill = Instance.new("Frame")
	staminaFill.Name = "Fill"
	staminaFill.Size = UDim2.fromScale(1, 1)
	staminaFill.BackgroundColor3 = Color3.fromRGB(168, 182, 176)
	staminaFill.BorderSizePixel = 0
	staminaFill.Parent = staminaHolder

	-- Torch charge. A thin bar under the stamina bar and always in sight: the
	-- torch is what makes a room readable, so its charge is never a surprise.
	torchHolder = Instance.new("Frame")
	torchHolder.Name = "Torch"
	torchHolder.Size = UDim2.new(0, 200, 0, 3)
	torchHolder.Position = UDim2.new(0, 26, 1, -31)
	torchHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 22)
	torchHolder.BackgroundTransparency = 0.55
	torchHolder.BorderSizePixel = 0
	torchHolder.Parent = gui

	torchFill = Instance.new("Frame")
	torchFill.Name = "Fill"
	torchFill.Size = UDim2.fromScale(1, 1)
	torchFill.BackgroundColor3 = TORCH_FULL
	torchFill.BorderSizePixel = 0
	torchFill.Parent = torchHolder

	-- Subtitles.
	subtitleHolder = Instance.new("Frame")
	subtitleHolder.Name = "Subtitles"
	subtitleHolder.Size = UDim2.new(0, 720, 0, 70)
	subtitleHolder.Position = UDim2.new(0.5, -360, 1, -140)
	subtitleHolder.BackgroundTransparency = 1
	subtitleHolder.Parent = gui

	subtitleLabel = makeLabel(subtitleHolder, "Line", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), 18, Color3.fromRGB(230, 228, 214), Enum.TextXAlignment.Center)
	subtitleLabel.Text = ""

	-- Toast.
	toastLabel = makeLabel(gui, "Toast", UDim2.new(0, 520, 0, 26), UDim2.new(0.5, -260, 0, 96), 16, Color3.fromRGB(214, 198, 160), Enum.TextXAlignment.Center)
	toastLabel.TextTransparency = 1

	-- Keeper vignette: a dark red edge while it is hunting.
	keeperOverlay = Instance.new("Frame")
	keeperOverlay.Name = "Keeper"
	keeperOverlay.Size = UDim2.fromScale(1, 1)
	keeperOverlay.BackgroundColor3 = Color3.fromRGB(46, 10, 10)
	keeperOverlay.BackgroundTransparency = 1
	keeperOverlay.BorderSizePixel = 0
	keeperOverlay.Visible = false
	keeperOverlay.ZIndex = 2
	keeperOverlay.Parent = gui

	-- Hidden overlay: you are inside the locker.
	hiddenOverlay = Instance.new("Frame")
	hiddenOverlay.Name = "Hidden"
	hiddenOverlay.Size = UDim2.fromScale(1, 1)
	hiddenOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	hiddenOverlay.BackgroundTransparency = 0.25
	hiddenOverlay.BorderSizePixel = 0
	hiddenOverlay.Visible = false
	hiddenOverlay.ZIndex = 3
	hiddenOverlay.Parent = gui

	local hiddenText = makeLabel(hiddenOverlay, "Text", UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0.5, -14), 18, Color3.fromRGB(150, 158, 150), Enum.TextXAlignment.Center)
	hiddenText.Text = "HIDDEN  -  cut your light. stay still."
	hiddenText.ZIndex = 4

	-- Caught flash.
	caughtOverlay = Instance.new("Frame")
	caughtOverlay.Name = "Caught"
	caughtOverlay.Size = UDim2.fromScale(1, 1)
	caughtOverlay.BackgroundColor3 = Color3.fromRGB(255, 250, 240)
	caughtOverlay.BackgroundTransparency = 1
	caughtOverlay.BorderSizePixel = 0
	caughtOverlay.ZIndex = 5
	caughtOverlay.Parent = gui

	-- Fall net fade. Black, on top of everything, clear at rest. The server
	-- turns it on and off, so the client cannot fade at the wrong moment.
	fadeFrame = Instance.new("Frame")
	fadeFrame.Name = "Fade"
	fadeFrame.Size = UDim2.fromScale(1, 1)
	fadeFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	fadeFrame.BackgroundTransparency = 1
	fadeFrame.BorderSizePixel = 0
	fadeFrame.Visible = true
	fadeFrame.ZIndex = 10
	fadeFrame.Parent = gui
end

------------------------------------------------------------------- public

function Hud.setStamina(ratio)
	if not staminaFill then
		return
	end
	ratio = math.clamp(ratio, 0, 1)
	staminaFill.Size = UDim2.fromScale(ratio, 1)
	staminaFill.BackgroundColor3 = ratio < 0.25 and Color3.fromRGB(150, 92, 74) or Color3.fromRGB(168, 182, 176)
	staminaHolder.BackgroundTransparency = ratio >= 0.99 and 0.8 or 0.4
end

--- Show how much charge the torch has left, 0 to 1.
function Hud.setTorchCharge(ratio)
	if not torchFill then
		return
	end
	ratio = math.clamp(ratio, 0, 1)
	torchFill.Size = UDim2.fromScale(ratio, 1)
	torchFill.BackgroundColor3 = ratio < Config.Flashlight.LowWarning and TORCH_LOW or TORCH_FULL
	torchHolder.BackgroundTransparency = ratio >= 0.99 and 0.8 or 0.55
end

function Hud.setCrouched(isCrouched)
	if not objectiveLabel then
		return
	end
	-- The only persistent hint that crouch is on.
	objectiveLabel.TextColor3 = isCrouched and Color3.fromRGB(150, 160, 152) or Color3.fromRGB(196, 208, 210)
end

function Hud.subtitle(who, text, duration)
	if not subtitleLabel then
		return
	end
	subtitleToken += 1
	local token = subtitleToken
	subtitleLabel.Text = who and (who .. ":  " .. text) or text
	subtitleLabel.TextTransparency = 0

	task.delay(duration or 3.5, function()
		if token ~= subtitleToken then
			return
		end
		TweenService:Create(subtitleLabel, TweenInfo.new(0.6), { TextTransparency = 1 }):Play()
	end)
end

function Hud.notify(text)
	if not toastLabel then
		return
	end
	toastToken += 1
	local token = toastToken
	toastLabel.Text = text
	toastLabel.TextTransparency = 0
	task.delay(4, function()
		if token ~= toastToken then
			return
		end
		TweenService:Create(toastLabel, TweenInfo.new(1.2), { TextTransparency = 1 }):Play()
	end)
end

--- Fade the screen to black (alpha 1) or back to the world (alpha 0).
function Hud.setFade(alpha)
	if not fadeFrame then
		return
	end
	alpha = math.clamp(alpha or 0, 0, 1)
	local seconds = math.max(Config.Safety.FadeSeconds, 0.1) * 0.5
	TweenService:Create(fadeFrame, TweenInfo.new(seconds), { BackgroundTransparency = 1 - alpha }):Play()
end

function Hud.setHidden(isHidden)
	if not hiddenOverlay then
		return
	end
	hiddenOverlay.Visible = isHidden == true
end

function Hud.setEncounter(state)
	if not caughtOverlay then
		return
	end

	if state == "Hunt" then
		keeperOverlay.Visible = true
		keeperOverlay.BackgroundTransparency = 0.72
	elseif state == "Done" or state == "Idle" then
		keeperOverlay.Visible = false
	elseif state == "Caught" then
		keeperOverlay.Visible = false
		caughtOverlay.BackgroundTransparency = 0
		TweenService:Create(caughtOverlay, TweenInfo.new(1.6), { BackgroundTransparency = 1 }):Play()
	end
end

--------------------------------------------------------------------- start

function Hud.init()
	build()

	-- State attributes drive the objective line.
	local state = ReplicatedStorage:WaitForChild("State")
	updateObjective()
	state:GetAttributeChangedSignal("Stage"):Connect(updateObjective)

	-- Subtitle and toast events from the server.
	Net.client("Subtitle").OnClientEvent:Connect(function(payload)
		Hud.subtitle(payload.Who, payload.Text, payload.Wait)
	end)
	Net.client("Notify").OnClientEvent:Connect(Hud.notify)
	Net.client("Encounter").OnClientEvent:Connect(function(payload)
		Hud.setEncounter(payload.State)
	end)
	Net.client("Fade").OnClientEvent:Connect(Hud.setFade)

	player:GetAttributeChangedSignal("Hidden"):Connect(function()
		Hud.setHidden(player:GetAttribute("Hidden") == true)
	end)
	Hud.setHidden(false)
	Hud.setStamina(1)

	-- The charge lives on the player, so the bar follows the server's number.
	local function refreshTorch()
		local full = Config.Flashlight.BatterySeconds
		local battery = player:GetAttribute("Battery")
		if battery == nil or full <= 0 then
			Hud.setTorchCharge(1)
			return
		end
		Hud.setTorchCharge(battery / full)
	end
	player:GetAttributeChangedSignal("Battery"):Connect(refreshTorch)
	refreshTorch()
end

return Hud
