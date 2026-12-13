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

-- ---------------------------------------------------------------------------
-- Detail helpers
--
-- These keep the island out of the "one plain box" look without repeating the
-- same code in every area file. Decoration built with them is non-collidable
-- unless the helper says otherwise, so nothing here changes a route.
-- ---------------------------------------------------------------------------

Make.TIMBER = {
	Color3.fromRGB(78, 62, 48),
	Color3.fromRGB(92, 76, 58),
	Color3.fromRGB(64, 54, 44),
	Color3.fromRGB(101, 88, 70),
	Color3.fromRGB(70, 66, 60),
}
Make.STONE = {
	Color3.fromRGB(70, 76, 80),
	Color3.fromRGB(84, 90, 92),
	Color3.fromRGB(60, 66, 70),
	Color3.fromRGB(93, 96, 94),
}
Make.RUST_TONES = {
	Color3.fromRGB(104, 63, 41),
	Color3.fromRGB(126, 82, 48),
	Color3.fromRGB(86, 50, 33),
}

--- Pick a colour from a list, wrapping round.
function Make.tone(list, index)
	return list[((index - 1) % #list) + 1]
end

--- A part that spans two points. Length runs along a to b.
function Make.span(parent, name, a, b, width, height, color, material)
	local length = (b - a).Magnitude
	if length < 0.02 then
		return nil
	end
	return Make.part(parent, name, Vector3.new(width, height, length), CFrame.lookAt((a + b) / 2, b), color, material)
end

--- A cylinder that spans two points. Not collidable.
function Make.pipe(parent, name, a, b, radius, color, material)
	local length = (b - a).Magnitude
	if length < 0.02 then
		return nil
	end
	local part = Make.part(
		parent,
		name,
		Vector3.new(length, radius * 2, radius * 2),
		CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0),
		color,
		material or Enum.Material.Metal
	)
	part.Shape = Enum.PartType.Cylinder
	part.CanCollide = false
	return part
end

--- A run of pipe through several points, with a collar at every joint.
function Make.pipeRun(parent, name, points, radius, color, material)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local collar = 0
	for i = 1, #points - 1 do
		Make.pipe(folder, name .. "Run" .. i, points[i], points[i + 1], radius, color, material)
	end
	for i = 2, #points - 1 do
		collar += 1
		Make.pipe(folder, "Collar" .. collar, points[i] - Vector3.new(0, radius * 0.9, 0), points[i] + Vector3.new(0, radius * 0.9, 0), radius * 1.28, Color3.fromRGB(74, 72, 68), Enum.Material.Metal)
	end
	return folder
end

--- A row of rivet or bolt heads along a line. Non-collidable.
function Make.rivets(parent, name, a, b, count, radius, color)
	local list = {}
	for i = 1, count do
		local t = count == 1 and 0 or (i - 1) / (count - 1)
		local head = Make.box(parent, name .. i, Vector3.new(radius * 2, radius * 2, radius * 2), a:Lerp(b, t), color or Color3.fromRGB(126, 124, 116), Enum.Material.Metal)
		head.Shape = Enum.PartType.Ball
		head.CanCollide = false
		list[#list + 1] = head
	end
	return list
end

--- A hanging chain from a to b, sagging by `sag` studs in the middle.
function Make.chain(parent, name, a, b, sag, links, radius, color)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local points = {}
	for i = 0, links do
		local t = i / links
		local point = a:Lerp(b, t)
		point = point - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		points[#points + 1] = point
	end
	for i = 1, #points - 1 do
		Make.pipe(folder, name .. i, points[i], points[i + 1], radius, color or Color3.fromRGB(74, 70, 64), Enum.Material.Metal)
	end
	return folder
end

--- A deck of separate boards with gaps, flush with the surface height.
--- `centre` is the deck centre, `size` its footprint, `along` is "X" or "Z".
--- The top of every board is the top of `size`, so walk heights do not change.
--- Nail heads go on both ends of each board unless `nails` is false.
function Make.planks(parent, name, centre, size, count, along, colors, opts)
	opts = opts or {}
	local gap = opts.gap or 0.14
	local thickness = opts.thickness or math.min(size.Y, 0.22)
	local length = (along == "X") and size.X or size.Z
	local across = (along == "X") and size.Z or size.X
	local boardWidth = (across - gap * (count - 1)) / count
	-- 0.012 proud of the slab: the boards are decoration on top of the walk
	-- surface, and a face exactly level with the slab would flicker.
	local topY = centre.Y + size.Y / 2 + 0.012
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	for i = 1, count do
		local offset = -across / 2 + boardWidth / 2 + (i - 1) * (boardWidth + gap)
		local position, boardSize
		if along == "X" then
			position = Vector3.new(centre.X, topY - thickness / 2, centre.Z + offset)
			boardSize = Vector3.new(length, thickness, boardWidth)
		else
			position = Vector3.new(centre.X + offset, topY - thickness / 2, centre.Z)
			boardSize = Vector3.new(boardWidth, thickness, length)
		end
		local board = Make.part(folder, name .. i, boardSize, CFrame.new(position), Make.tone(colors or Make.TIMBER, i), opts.material or Enum.Material.WoodPlanks)
		board.CanCollide = false
		if opts.nails ~= false then
			local nail = opts.nailColor or Color3.fromRGB(52, 50, 48)
			local inset = math.max(length / 2 - 0.55, 0.6)
			if along == "X" then
				Make.rivets(folder, name .. "NailA" .. i, Vector3.new(position.X - inset, topY, position.Z), Vector3.new(position.X + inset, topY, position.Z), 2, 0.09, nail)
			else
				Make.rivets(folder, name .. "NailA" .. i, Vector3.new(position.X, topY, position.Z - inset), Vector3.new(position.X, topY, position.Z + inset), 2, 0.09, nail)
			end
		end
	end
	return folder
end

--- A framed panel: outer frame bars around a recessed face.
--- `normal` is the direction the panel faces. Returns the face part.
function Make.framePanel(parent, name, position, normal, width, height, depth, face, frameColor, material)
	local cf = CFrame.lookAt(position, position + normal)
	local group = Instance.new("Folder")
	group.Name = name
	group.Parent = parent
	local facePart = Make.part(group, name .. "Face", Vector3.new(width - 0.3, height - 0.3, depth * 0.5), cf, face, material)
	facePart.CanCollide = false
	local bar = 0.16
	Make.part(group, name .. "Top", Vector3.new(width, bar, depth), cf * CFrame.new(0, height / 2 - bar / 2, 0), frameColor, Enum.Material.Metal)
	Make.part(group, name .. "Bottom", Vector3.new(width, bar, depth), cf * CFrame.new(0, -height / 2 + bar / 2, 0), frameColor, Enum.Material.Metal)
	Make.part(group, name .. "Left", Vector3.new(bar, height - bar * 2, depth), cf * CFrame.new(-width / 2 + bar / 2, 0, 0), frameColor, Enum.Material.Metal)
	Make.part(group, name .. "Right", Vector3.new(bar, height - bar * 2, depth), cf * CFrame.new(width / 2 - bar / 2, 0, 0), frameColor, Enum.Material.Metal)
	for _, child in ipairs(group:GetChildren()) do
		if child:IsA("BasePart") then
			child.CanCollide = false
		end
	end
	return facePart
end

return Make
