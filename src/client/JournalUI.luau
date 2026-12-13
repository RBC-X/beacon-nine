--[[
	JournalUI.luau

	The shared journal. J or Tab opens it.

	Left: every document and every radio burst in the chapter, in order.
	Right: the text of the one you picked, and a picture above it when the entry
	has one. A document shows its page; a radio burst shows the set's faceplate.
	The panel carries the journal cover as a faint backdrop. Every id comes from
	Shared.Pictures, never from a number in this file.

	The list is the same for the whole group, because the server keeps the
	found ids in one place. Locked entries stay as dashes until somebody
	finds them.

	Closing:
	  J, Tab or Escape          - the original keys
	  the X button              - as before
	  a click anywhere          - a full screen catcher under the panel

	While the panel is open the cursor is free and the mouse lock is refused
	every frame, because the camera module turns the lock back on in first
	person. Closing returns the cursor to the locked first person position.
	The camera itself is never touched.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Net = require(ReplicatedStorage.Shared.Net)
local Pictures = require(ReplicatedStorage.Shared.Pictures)
local Documents = require(ReplicatedStorage.Shared.Documents)
local RadioBursts = require(ReplicatedStorage.Shared.RadioBursts)
local SoundConfig = require(ReplicatedStorage.Shared.SoundConfig)

local JournalUI = {}

local player = Players.LocalPlayer

local gui
local panel
local clickCatcher
local list
local countLabel
local titleLabel
local authorLabel
local bodyLabel
local bodyScroll
local pictureFrame
local pictureImage

local isOpen = false
local selectedKind
local selectedId

local ACCENT = Color3.fromRGB(150, 104, 70)
local PAPER = Color3.fromRGB(214, 208, 190)

local function isFound(kind, id)
	local stateFolder = ReplicatedStorage:FindFirstChild("State")
	if not stateFolder then
		return false
	end
	local raw = stateFolder:GetAttribute(kind == "doc" and "DocsCollected" or "BurstsHeard")
	if type(raw) ~= "string" or raw == "" then
		return false
	end
	for piece in string.gmatch(raw, "[^,]+") do
		if piece == id then
			return true
		end
	end
	return false
end

local function countFound(kind)
	local total = 0
	local listSource = kind == "doc" and Documents.List or RadioBursts.List
	for _, entry in ipairs(listSource) do
		if isFound(kind, entry.Id) then
			total += 1
		end
	end
	return total, #listSource
end

local function burstBody(burst)
	local lines = {}
	for _, line in ipairs(burst.Lines) do
		table.insert(lines, ("%s:  %s"):format(line.Who, line.Text))
	end
	return table.concat(lines, "\n\n")
end

------------------------------------------------------------------ picture

--- Show a picture above the text, or hide the frame and give the text the room.
local function setPicture(entry)
	if not pictureFrame then
		return
	end

	local show = Pictures.has(entry)
	pictureFrame.Visible = show
	pictureImage.Image = show and entry.Id or ""

	if show then
		-- Picture from y 78 down 36 % of the panel, text below it.
		pictureFrame.Size = UDim2.new(1, -32, 0.36, 0)
		bodyScroll.Position = UDim2.new(0, 16, 0.36, 88)
		bodyScroll.Size = UDim2.new(1, -32, 0.64, -98)
	else
		bodyScroll.Position = UDim2.new(0, 16, 0, 78)
		bodyScroll.Size = UDim2.new(1, -32, 1, -82)
	end
end

------------------------------------------------------------------ selection

local function showEntry(kind, id)
	selectedKind = kind
	selectedId = id

	if kind == "doc" then
		local doc = Documents.ById[id]
		if not doc then
			return
		end
		local found = isFound(kind, id)
		titleLabel.Text = found and doc.Title or "Not found"
		authorLabel.Text = found and doc.Author or ""
		bodyLabel.Text = found and doc.Body or "You have not found this page yet."
		-- A document may name its own picture. Picture = false means none at
		-- all (the crew photograph is blocked), so the text takes the height.
		-- The rest show the plain page. A blocked or empty entry never draws,
		-- because Pictures.has is false for it.
		local picture
		if doc.Picture == false then
			picture = nil
		elseif doc.Picture and Pictures[doc.Picture] then
			picture = Pictures[doc.Picture]
		else
			picture = Pictures.DocumentPage
		end
		setPicture(found and picture or nil)
	else
		local burst = RadioBursts.ById[id]
		if not burst then
			return
		end
		local found = isFound(kind, id)
		titleLabel.Text = found and burst.Title or "Not found"
		authorLabel.Text = found and (burst.FoundAt or "") or ""
		bodyLabel.Text = found and burstBody(burst) or "You have not heard this burst yet."
		setPicture(found and Pictures.RadioFaceplate or nil)
	end

	bodyScroll.CanvasPosition = Vector2.zero
end

--------------------------------------------------------------------- drawing

local function refreshList()
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("Frame") then
			child:Destroy()
		end
	end

	local docsFound, docsTotal = countFound("doc")
	local burstsFound, burstsTotal = countFound("burst")
	countLabel.Text = ("DOCUMENTS %d/%d    BURSTS %d/%d"):format(docsFound, docsTotal, burstsFound, burstsTotal)

	local y = 0
	local function addRow(kind, id, title)
		local found = isFound(kind, id)
		local row = Instance.new("TextButton")
		row.Name = kind .. "_" .. id
		row.Size = UDim2.new(1, -8, 0, 30)
		row.Position = UDim2.new(0, 4, 0, y)
		row.BackgroundColor3 = (kind == selectedKind and id == selectedId) and Color3.fromRGB(38, 40, 40) or Color3.fromRGB(20, 22, 22)
		row.BackgroundTransparency = 0.15
		row.BorderSizePixel = 0
		row.AutoButtonColor = true
		row.Font = Enum.Font.SourceSans
		row.TextSize = 14
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextColor3 = found and PAPER or Color3.fromRGB(92, 96, 94)
		row.Text = found and ("  " .. title) or "  - - -"
		row.Parent = list
		row.MouseButton1Click:Connect(function()
			showEntry(kind, id)
			refreshList()
		end)
		y += 32
	end

	for _, doc in ipairs(Documents.List) do
		addRow("doc", doc.Id, doc.Title)
	end
	for _, burst in ipairs(RadioBursts.List) do
		addRow("burst", burst.Id, burst.Title)
	end

	-- A thin rule between the two groups, for readability.
	local rule = Instance.new("Frame")
	rule.Name = "Rule"
	rule.Size = UDim2.new(1, -16, 0, 1)
	rule.Position = UDim2.new(0, 8, 0, #Documents.List * 32 + 4)
	rule.BackgroundColor3 = ACCENT
	rule.BackgroundTransparency = 0.55
	rule.BorderSizePixel = 0
	rule.Parent = list

	list.CanvasSize = UDim2.new(0, 0, 0, y + 10)
end

------------------------------------------------------------------ open/close

local function setOpen(open)
	isOpen = open
	panel.Visible = open
	if clickCatcher then
		clickCatcher.Visible = open
	end

	-- Free cursor while reading. LockCenter on close puts the pointer back at
	-- the centre of the screen for first person.
	UserInputService.MouseIconEnabled = true
	UserInputService.MouseBehavior = open and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter

	if open then
		refreshList()
		if selectedKind and selectedId then
			showEntry(selectedKind, selectedId)
		elseif Documents.List[1] then
			showEntry("doc", Documents.List[1].Id)
		end
		local slot = SoundConfig.ByKey.JournalOpen
		if slot then
			-- The journal sound is optional. Empty SoundId means silence.
			local sound = Instance.new("Sound")
			sound.SoundId = slot.SoundId
			sound.Volume = slot.Volume or 0.4
			if slot.SoundId ~= "" then
				sound.Parent = player:WaitForChild("PlayerGui")
				sound:Play()
				task.delay(2, function()
					sound:Destroy()
				end)
			end
		end
	end
end

---------------------------------------------------------------------- build

local function makeLabel(parent, name, size, position, textSize, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.SourceSans
	label.TextSize = textSize
	label.TextColor3 = color or PAPER
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextWrapped = true
	label.Text = ""
	label.Parent = parent
	return label
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "BeaconJournal"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Size = UDim2.new(0.78, 0, 0.8, 0)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.BackgroundColor3 = Color3.fromRGB(13, 16, 17)
	panel.BackgroundTransparency = 0.04
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.ZIndex = 1
	panel.Parent = gui

	-- Full screen catcher, one level under the panel. A click on the empty
	-- part of the screen closes the panel; the journal rows and the X button
	-- sit above it and keep their own clicks. One click can only do one thing.
	clickCatcher = Instance.new("TextButton")
	clickCatcher.Name = "ClickCatcher"
	clickCatcher.Size = UDim2.fromScale(1, 1)
	clickCatcher.Position = UDim2.fromScale(0, 0)
	clickCatcher.BackgroundTransparency = 1
	clickCatcher.BorderSizePixel = 0
	clickCatcher.Text = ""
	clickCatcher.AutoButtonColor = false
	clickCatcher.ZIndex = 0
	clickCatcher.Visible = false
	clickCatcher.Parent = gui
	clickCatcher.MouseButton1Click:Connect(function()
		setOpen(false)
	end)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(60, 64, 62)
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = panel

	-- The closed journal's cover, as a faint backdrop of the panel. It sits at
	-- ZIndex 0, under every label and row, so it never hides the text.
	local cover = Instance.new("ImageLabel")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.Position = UDim2.fromScale(0, 0)
	cover.BackgroundTransparency = 1
	cover.BorderSizePixel = 0
	cover.Image = Pictures.JournalCover.Id
	cover.ImageColor3 = Color3.fromRGB(132, 128, 120)
	cover.ImageTransparency = 0.78
	cover.ScaleType = Enum.ScaleType.Crop
	cover.ZIndex = 0
	cover.Parent = panel

	local coverCorner = Instance.new("UICorner")
	coverCorner.CornerRadius = UDim.new(0, 3)
	coverCorner.Parent = cover

	titleLabel = makeLabel(panel, "EntryTitle", UDim2.new(0.6, 0, 0, 26), UDim2.new(0.36, 16, 0, 20), 20, PAPER)
	countLabel = makeLabel(panel, "Counts", UDim2.new(0.32, 0, 0, 20), UDim2.new(0, 18, 0, 24), 12, Color3.fromRGB(140, 146, 142))

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -40, 0, 14)
	close.BackgroundTransparency = 1
	close.Text = "X"
	close.Font = Enum.Font.SourceSans
	close.TextSize = 20
	close.TextColor3 = Color3.fromRGB(150, 150, 146)
	close.Parent = panel
	close.MouseButton1Click:Connect(function()
		setOpen(false)
	end)

	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.Size = UDim2.new(1, -32, 0, 1)
	divider.Position = UDim2.new(0, 16, 0, 56)
	divider.BackgroundColor3 = ACCENT
	divider.BackgroundTransparency = 0.35
	divider.BorderSizePixel = 0
	divider.Parent = panel

	list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Size = UDim2.new(0.33, -24, 1, -80)
	list.Position = UDim2.new(0, 16, 0, 68)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.ScrollBarImageColor3 = ACCENT
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Parent = panel

	local textPanel = Instance.new("Frame")
	textPanel.Name = "TextPanel"
	textPanel.Size = UDim2.new(0.67, -24, 1, -80)
	textPanel.Position = UDim2.new(0.33, 8, 0, 68)
	textPanel.BackgroundColor3 = Color3.fromRGB(19, 22, 22)
	textPanel.BackgroundTransparency = 0.35
	textPanel.BorderSizePixel = 0
	textPanel.Parent = panel

	authorLabel = makeLabel(textPanel, "Author", UDim2.new(1, -32, 0, 20), UDim2.new(0, 16, 0, 52), 13, Color3.fromRGB(146, 130, 106))

	-- Picture slot. ScaleType Fit keeps the picture's own shape, whatever the
	-- box is: a tall page is letterboxed left and right, a wide photograph
	-- top and bottom. Nothing is stretched. Hidden until an entry has one.
	pictureFrame = Instance.new("Frame")
	pictureFrame.Name = "Picture"
	pictureFrame.Size = UDim2.new(1, -32, 0.36, 0)
	pictureFrame.Position = UDim2.new(0, 16, 0, 78)
	pictureFrame.BackgroundColor3 = Color3.fromRGB(26, 29, 29)
	pictureFrame.BackgroundTransparency = 0.2
	pictureFrame.BorderSizePixel = 0
	pictureFrame.Visible = false
	pictureFrame.Parent = textPanel

	local pictureStroke = Instance.new("UIStroke")
	pictureStroke.Color = ACCENT
	pictureStroke.Thickness = 1
	pictureStroke.Transparency = 0.55
	pictureStroke.Parent = pictureFrame

	pictureImage = Instance.new("ImageLabel")
	pictureImage.Name = "Image"
	pictureImage.Size = UDim2.new(1, -8, 1, -8)
	pictureImage.Position = UDim2.new(0, 4, 0, 4)
	pictureImage.BackgroundTransparency = 1
	pictureImage.BorderSizePixel = 0
	pictureImage.ScaleType = Enum.ScaleType.Fit
	pictureImage.Image = ""
	pictureImage.Parent = pictureFrame

	bodyScroll = Instance.new("ScrollingFrame")
	bodyScroll.Name = "BodyScroll"
	bodyScroll.Size = UDim2.new(1, -32, 1, -82)
	bodyScroll.Position = UDim2.new(0, 16, 0, 78)
	bodyScroll.BackgroundTransparency = 1
	bodyScroll.BorderSizePixel = 0
	bodyScroll.ScrollBarThickness = 4
	bodyScroll.ScrollBarImageColor3 = ACCENT
	bodyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	bodyScroll.Parent = textPanel

	bodyLabel = Instance.new("TextLabel")
	bodyLabel.Name = "Body"
	bodyLabel.Size = UDim2.new(1, -8, 0, 0)
	bodyLabel.BackgroundTransparency = 1
	bodyLabel.Font = Enum.Font.SourceSans
	bodyLabel.TextSize = 16
	bodyLabel.TextColor3 = Color3.fromRGB(206, 202, 188)
	bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
	bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
	bodyLabel.TextWrapped = true
	bodyLabel.AutomaticSize = Enum.AutomaticSize.Y
	bodyLabel.Text = ""
	bodyLabel.Parent = bodyScroll

	bodyLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		bodyScroll.CanvasSize = UDim2.new(0, 0, 0, bodyLabel.AbsoluteSize.Y + 12)
	end)

	-- A scrolling frame can take the click before the catcher sees it, so the
	-- two scroll areas close the panel themselves. Wheel scrolling is not a
	-- mouse button press, so reading a long page still works.
	bodyScroll.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			setOpen(false)
		end
	end)

	-- The list has buttons in it. A click on a row must pick that row and not
	-- close the panel, so check the pointer against the row boxes first.
	list.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local point = input.Position
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then
				local corner = child.AbsolutePosition
				local size = child.AbsoluteSize
				if point.X >= corner.X and point.X <= corner.X + size.X and point.Y >= corner.Y and point.Y <= corner.Y + size.Y then
					return
				end
			end
		end
		setOpen(false)
	end)

	-- Title label sits above the text panel, so keep it on top.
	titleLabel.ZIndex = 2
end

--------------------------------------------------------------------- start

function JournalUI.init()
	build()

	-- The camera module re-locks the mouse every frame in first person. Run
	-- just after it and hand the cursor back while the panel is open.
	RunService:BindToRenderStep("BeaconJournalCursor", Enum.RenderPriority.Camera.Value + 1, function()
		if isOpen then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.J or input.KeyCode == Enum.KeyCode.Tab then
			setOpen(not isOpen)
		elseif input.KeyCode == Enum.KeyCode.Escape and isOpen then
			setOpen(false)
		end
	end)

	Net.client("OpenEntry").OnClientEvent:Connect(function(kind, id)
		selectedKind = kind
		selectedId = id
		setOpen(true)
		refreshList()
		showEntry(kind, id)
	end)

	-- Keep the counters live while the journal is open.
	local stateFolder = ReplicatedStorage:WaitForChild("State")
	stateFolder:GetAttributeChangedSignal("DocsCollected"):Connect(function()
		if isOpen then
			refreshList()
		end
	end)
	stateFolder:GetAttributeChangedSignal("BurstsHeard"):Connect(function()
		if isOpen then
			refreshList()
		end
	end)
end

function JournalUI.isOpen()
	return isOpen
end

return JournalUI
