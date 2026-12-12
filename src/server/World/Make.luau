--[[
	Make.luau

	Small helpers that build Roblox parts. Every piece of the island is made
	with these, so there are no imported models or images anywhere.

	A part is always Anchored. Anything the player stands on gets a
	"Surface" attribute so the client knows which footstep sound to use.
]]

local Make = {}

Make.OAK = Color3.fromRGB(78, 62, 48)
Make.WET_OAK = Color3.fromRGB(58, 46, 36)
Make.RUST = Color3.fromRGB(104, 63, 41)
Make.IRON = Color3.fromRGB(62, 66, 70)
Make.ROCK = Color3.fromRGB(57, 63, 68)
Make.PAINT = Color3.fromRGB(116, 124, 118)
Make.COLD_PAINT = Color3.fromRGB(93, 104, 108)
Make.CEILING = Color3.fromRGB(70, 75, 78)
Make.BRASS = Color3.fromRGB(140, 112, 58)

--- Create a plain anchored part.
function Make.part(parent, name, size, cframe, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color or Make.ROCK
	part.Material = material or Enum.Material.Concrete
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

--- Create an anchored part from a position (no rotation).
function Make.box(parent, name, size, position, color, material)
	return Make.part(parent, name, size, CFrame.new(position), color, material)
end

--- Create a wedge. Used for ramps and roof edges.
function Make.wedge(parent, name, size, cframe, color, material)
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.CFrame = cframe
	wedge.Color = color or Make.ROCK
	wedge.Material = material or Enum.Material.Concrete
	wedge.Anchored = true
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.Parent = parent
	return wedge
end

--- Mark a walkable part with the surface type used for footstep sounds.
--- surface: "WetWood", "Gravel", "Metal" or "Water"
function Make.surface(part, surface)
	part:SetAttribute("Surface", surface)
	return part
end

--- Add a fixed light to a part.
--- kind: "Point" or "Spot". Spot lights point down unless you rotate them.
function Make.light(parent, name, position, color, range, brightness, kind)
	local light = Instance.new("PointLight")
	light.Name = name or "Light"
	light.Color = color or Color3.fromRGB(255, 214, 160)
	light.Range = range or 24
	light.Brightness = brightness or 1.2
	light.Shadows = true
	light.Parent = parent
	return light
end

--- Add a ProximityPrompt. The "Action" attribute is what the server reads.
function Make.prompt(part, opts)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = opts.action or "Use"
	prompt.ObjectText = opts.object or part.Name
	prompt.HoldDuration = opts.hold or 0
	prompt.MaxActivationDistance = opts.distance or 9
	prompt.RequiresLineOfSight = opts.lineOfSight == true
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Style = Enum.ProximityPromptStyle.Default
	prompt:SetAttribute("Action", opts.tag)
	if opts.data then
		for key, value in pairs(opts.data) do
			prompt:SetAttribute(key, value)
		end
	end
	prompt.Parent = part
	return prompt
end

--- Add a flat text display to a part face. Used for the radio dial readout.
function Make.display(part, text, face, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Display"
	gui.Face = face or Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(400, 200)
	gui.LightInfluence = 0

	local label = Instance.new("TextLabel")
	label.Name = "Readout"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Code
	label.Text = text or ""
	label.TextColor3 = textColor or Color3.fromRGB(255, 120, 70)
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = gui

	gui.Parent = part
	return label
end

--- Add a simple text sign to a part.
function Make.sign(parent, position, size, text, face)
	local board = Make.box(parent, "Sign", size, position, Make.PAINT, Enum.Material.WoodPlanks)
	Make.display(board, text, face, Color3.fromRGB(30, 30, 30))
	return board
end

return Make
